use std::any::Any;
use std::collections::{BTreeSet, VecDeque};
use std::panic::{catch_unwind, AssertUnwindSafe};
use std::sync::{Arc, Condvar, Mutex, MutexGuard};
use std::thread::{self, JoinHandle};

use crate::error::{N200Error, N200Result};
use crate::execution_scheduler::{
    N200Operation, N200OperationResult, N200ScheduledTaskResult, N200TaskId,
};
use crate::instance_manager::{N200InstanceId, N200InstanceManager, N200SharedInstance};
use crate::processor::N200Processor;

#[derive(Debug)]
struct ConcurrentTask {
    task_id: N200TaskId,
    instance_id: N200InstanceId,
    operation: N200Operation,
    instance: N200SharedInstance,
}

#[derive(Debug)]
struct SchedulerState {
    queue: VecDeque<ConcurrentTask>,
    active_instances: BTreeSet<N200InstanceId>,
    results: VecDeque<N200ScheduledTaskResult>,
    max_pending_tasks: usize,
    next_task_id: Option<N200TaskId>,
    shutdown_requested: bool,
    workers_alive: usize,
}

#[derive(Debug)]
struct SharedScheduler {
    state: Mutex<SchedulerState>,
    changed: Condvar,
}

/// Multi-worker scheduler. Different instances can execute in parallel;
/// tasks for one instance are dispatched in submission order and serialized.
pub struct N200ConcurrentExecutionScheduler {
    shared: Arc<SharedScheduler>,
    workers: Vec<JoinHandle<()>>,
    worker_count: usize,
    shutdown_complete: bool,
}

impl std::fmt::Debug for N200ConcurrentExecutionScheduler {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("N200ConcurrentExecutionScheduler")
            .field("worker_count", &self.worker_count)
            .field("shutdown_complete", &self.shutdown_complete)
            .finish()
    }
}

impl N200ConcurrentExecutionScheduler {
    /// Creates a worker pool and a bounded pending-task queue.
    pub fn new(worker_count: usize, max_pending_tasks: usize) -> N200Result<Self> {
        if worker_count == 0 || max_pending_tasks == 0 {
            return Err(N200Error::InvalidConfiguration(
                "Worker count and maximum pending task count must be greater than zero".into(),
            ));
        }

        let shared = Arc::new(SharedScheduler {
            state: Mutex::new(SchedulerState {
                queue: VecDeque::new(),
                active_instances: BTreeSet::new(),
                results: VecDeque::new(),
                max_pending_tasks,
                next_task_id: Some(1),
                shutdown_requested: false,
                workers_alive: 0,
            }),
            changed: Condvar::new(),
        });

        let mut scheduler = Self {
            shared: Arc::clone(&shared),
            workers: Vec::with_capacity(worker_count),
            worker_count,
            shutdown_complete: false,
        };

        for index in 0..worker_count {
            let worker_shared = Arc::clone(&shared);
            match thread::Builder::new()
                .name(format!("n200-worker-{index}"))
                .spawn(move || worker_loop(worker_shared))
            {
                Ok(handle) => {
                    lock_state(&shared).workers_alive += 1;
                    scheduler.workers.push(handle);
                }
                Err(error) => {
                    {
                        let mut state = lock_state(&shared);
                        state.shutdown_requested = true;
                        shared.changed.notify_all();
                    }
                    for handle in scheduler.workers.drain(..) {
                        let _ = handle.join();
                    }
                    return Err(N200Error::ExecutionFailure(format!(
                        "Unable to start N200 worker thread: {error}"
                    )));
                }
            }
        }

        Ok(scheduler)
    }

    pub fn worker_count(&self) -> usize {
        self.worker_count
    }

    pub fn max_pending_tasks(&self) -> usize {
        lock_state(&self.shared).max_pending_tasks
    }

    pub fn pending_task_count(&self) -> usize {
        lock_state(&self.shared).queue.len()
    }

    pub fn is_queue_empty(&self) -> bool {
        lock_state(&self.shared).queue.is_empty()
    }

    /// Returns whether an instance has queued or currently executing work.
    ///
    /// The scheduler checks both the pending queue and the active-instance
    /// registry while holding the same synchronization lock. This prevents
    /// an instance from appearing idle while one of its tasks is executing.
    ///
    /// Completed task results do not count as pending or active work.
    pub fn has_tasks_for_instance(&self, instance_id: N200InstanceId) -> bool {
        let state = lock_state(&self.shared);

        state.active_instances.contains(&instance_id)
            || state
                .queue
                .iter()
                .any(|task| task.instance_id == instance_id)
    }

    /// Enqueues a task for an existing instance.
    pub fn enqueue(
        &self,
        manager: &N200InstanceManager,
        instance_id: N200InstanceId,
        operation: N200Operation,
    ) -> N200Result<N200TaskId> {
        let instance = manager.instance_handle(instance_id)?;
        let mut state = lock_state(&self.shared);

        if state.shutdown_requested {
            return Err(N200Error::InvalidExecutionState);
        }
        if state.queue.len() >= state.max_pending_tasks {
            return Err(N200Error::ResourceLimitExceeded);
        }

        let task_id = state.next_task_id.ok_or(N200Error::ResourceLimitExceeded)?;
        state.next_task_id = task_id.checked_add(1);
        state.queue.push_back(ConcurrentTask {
            task_id,
            instance_id,
            operation,
            instance,
        });
        self.shared.changed.notify_all();
        Ok(task_id)
    }

    /// Retrieves a completed task result without blocking.
    pub fn try_next_result(&self) -> Option<N200ScheduledTaskResult> {
        lock_state(&self.shared).results.pop_front()
    }

    /// Waits for a completed result. Returns None after all workers stop.
    pub fn wait_next_result(&self) -> Option<N200ScheduledTaskResult> {
        let mut state = lock_state(&self.shared);
        loop {
            if let Some(result) = state.results.pop_front() {
                return Some(result);
            }
            if state.workers_alive == 0 {
                return None;
            }
            state = wait_state(&self.shared, state);
        }
    }

    /// Stops accepting tasks, drains accepted work, and joins every worker.
    pub fn shutdown(&mut self) {
        if self.shutdown_complete {
            return;
        }
        {
            let mut state = lock_state(&self.shared);
            state.shutdown_requested = true;
            self.shared.changed.notify_all();
        }
        for worker in self.workers.drain(..) {
            let _ = worker.join();
        }
        self.shutdown_complete = true;
    }
}

impl Drop for N200ConcurrentExecutionScheduler {
    fn drop(&mut self) {
        self.shutdown();
    }
}

fn lock_state(shared: &SharedScheduler) -> MutexGuard<'_, SchedulerState> {
    shared
        .state
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner())
}

fn wait_state<'a>(
    shared: &'a SharedScheduler,
    state: MutexGuard<'a, SchedulerState>,
) -> MutexGuard<'a, SchedulerState> {
    shared
        .changed
        .wait(state)
        .unwrap_or_else(|poisoned| poisoned.into_inner())
}

fn worker_loop(shared: Arc<SharedScheduler>) {
    loop {
        let task = {
            let mut state = lock_state(&shared);
            loop {
                // Find the oldest task whose instance is not currently active.
                let position = state
                    .queue
                    .iter()
                    .position(|task| !state.active_instances.contains(&task.instance_id));

                if let Some(position) = position {
                    let task = state
                        .queue
                        .remove(position)
                        .expect("task position is valid");
                    state.active_instances.insert(task.instance_id);
                    break Some(task);
                }

                if state.shutdown_requested && state.queue.is_empty() {
                    state.workers_alive = state.workers_alive.saturating_sub(1);
                    shared.changed.notify_all();
                    break None;
                }

                state = wait_state(&shared, state);
            }
        };

        let Some(task) = task else {
            return;
        };

        // A task panic is converted into an ordinary execution error.
        // The worker then continues processing subsequent tasks.
        let outcome = catch_task_panic(|| execute_task(&task.instance, task.operation));

        // Always release the instance slot and publish one task result.
        let mut state = lock_state(&shared);
        state.active_instances.remove(&task.instance_id);
        state.results.push_back(N200ScheduledTaskResult {
            task_id: task.task_id,
            instance_id: task.instance_id,
            outcome,
        });
        shared.changed.notify_all();
    }
}

fn catch_task_panic<F>(execute: F) -> N200Result<N200OperationResult>
where
    F: FnOnce() -> N200Result<N200OperationResult>,
{
    match catch_unwind(AssertUnwindSafe(execute)) {
        Ok(outcome) => outcome,
        Err(payload) => Err(N200Error::ExecutionFailure(format!(
            "N200 task panicked: {}",
            panic_payload_message(payload.as_ref())
        ))),
    }
}

fn panic_payload_message(payload: &(dyn Any + Send)) -> String {
    if let Some(message) = payload.downcast_ref::<String>() {
        message.clone()
    } else if let Some(message) = payload.downcast_ref::<&'static str>() {
        (*message).to_string()
    } else {
        "unknown panic payload".to_string()
    }
}

fn execute_task(
    instance: &N200SharedInstance,
    operation: N200Operation,
) -> N200Result<N200OperationResult> {
    let mut processor = instance.lock().map_err(|_| {
        N200Error::ExecutionFailure("N200 instance synchronization lock is poisoned".into())
    })?;
    execute_operation(&mut processor, operation)
}

fn execute_operation(
    processor: &mut N200Processor,
    operation: N200Operation,
) -> N200Result<N200OperationResult> {
    match operation {
        N200Operation::AddI16 { lhs, rhs } => processor
            .execute_add_i16(lhs, rhs)
            .map(N200OperationResult::ScalarI16),
        N200Operation::SubI16 { lhs, rhs } => processor
            .execute_sub_i16(lhs, rhs)
            .map(N200OperationResult::ScalarI16),
        N200Operation::MulI16 { lhs, rhs } => processor
            .execute_mul_i16(lhs, rhs)
            .map(N200OperationResult::ScalarI16),
        N200Operation::MacI16 {
            accumulator,
            lhs,
            rhs,
        } => processor
            .execute_mac_i16(accumulator, lhs, rhs)
            .map(N200OperationResult::ScalarI32),
        N200Operation::VectorAddI16 { lhs, rhs } => processor
            .execute_vector_add_i16(lhs, rhs)
            .map(N200OperationResult::VectorI16),
        N200Operation::VectorSubI16 { lhs, rhs } => processor
            .execute_vector_sub_i16(lhs, rhs)
            .map(N200OperationResult::VectorI16),
        N200Operation::VectorMulI16 { lhs, rhs } => processor
            .execute_vector_mul_i16(lhs, rhs)
            .map(N200OperationResult::VectorI16),
        N200Operation::VectorMacI16 {
            accumulator,
            lhs,
            rhs,
        } => processor
            .execute_vector_mac_i16(accumulator, lhs, rhs)
            .map(N200OperationResult::VectorI32),
    }
}

#[cfg(test)]
mod scheduler_instance_activity_tests {
    use super::*;
    use crate::config::ProcessorConfig;

    #[test]
    fn reports_no_tasks_for_idle_instance() {
        let manager = N200InstanceManager::default();
        let mut scheduler = N200ConcurrentExecutionScheduler::new(1, 8).unwrap();
        let mut manager = manager;

        let instance_id = manager
            .create_instance(ProcessorConfig::default())
            .unwrap();

        assert!(!scheduler.has_tasks_for_instance(instance_id));

        scheduler.shutdown();
    }

    #[test]
    fn reports_queued_tasks_for_their_instance() {
        let mut manager = N200InstanceManager::default();
        let scheduler = N200ConcurrentExecutionScheduler::new(1, 8).unwrap();

        let first_instance = manager
            .create_instance(ProcessorConfig::default())
            .unwrap();
        let second_instance = manager
            .create_instance(ProcessorConfig::default())
            .unwrap();

        // Hold the first instance lock so its worker cannot complete the task.
        // The scheduler marks the instance active before attempting execution.
        let instance_handle = manager.instance_handle(first_instance).unwrap();
        let instance_guard = instance_handle.lock().unwrap();

        scheduler
            .enqueue(
                &manager,
                first_instance,
                N200Operation::AddI16 { lhs: 10, rhs: 20 },
            )
            .unwrap();

        // The first task may be active or queued, but it must be reported busy.
        assert!(scheduler.has_tasks_for_instance(first_instance));
        assert!(!scheduler.has_tasks_for_instance(second_instance));

        drop(instance_guard);
        drop(instance_handle);

        let result = scheduler.wait_next_result().unwrap();
        assert_eq!(result.instance_id, first_instance);
        assert_eq!(
            result.outcome,
            Ok(N200OperationResult::ScalarI16(30))
        );
        assert!(!scheduler.has_tasks_for_instance(first_instance));
    }
}

#[cfg(test)]
mod panic_recovery_tests {
    use super::*;

    #[test]
    fn task_panic_is_converted_to_execution_failure() {
        let outcome = catch_task_panic(|| {
            panic!("intentional task panic for recovery test");
        });

        assert!(matches!(
            outcome,
            Err(N200Error::ExecutionFailure(message))
                if message.contains("intentional task panic for recovery test")
        ));
    }

    #[test]
    fn task_error_does_not_change_normal_error_results() {
        let outcome = catch_task_panic(|| Err(N200Error::ResourceLimitExceeded));

        assert_eq!(outcome, Err(N200Error::ResourceLimitExceeded));
    }
}
    

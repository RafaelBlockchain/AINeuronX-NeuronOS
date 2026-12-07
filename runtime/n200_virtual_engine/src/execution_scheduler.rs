use std::collections::VecDeque;

use crate::error::{N200Error, N200Result};
use crate::instance_manager::{N200InstanceId, N200InstanceManager};
use crate::processor::N200Processor;

/// Unique identifier for one scheduled N200 operation.
pub type N200TaskId = u64;

/// Arithmetic operation submitted to the scheduler.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum N200Operation {
    AddI16 { lhs: i16, rhs: i16 },
    SubI16 { lhs: i16, rhs: i16 },
    MulI16 { lhs: i16, rhs: i16 },
    MacI16 {
        accumulator: i32,
        lhs: i16,
        rhs: i16,
    },
    VectorAddI16 {
        lhs: [i16; 4],
        rhs: [i16; 4],
    },
    VectorSubI16 {
        lhs: [i16; 4],
        rhs: [i16; 4],
    },
    VectorMulI16 {
        lhs: [i16; 4],
        rhs: [i16; 4],
    },
    VectorMacI16 {
        accumulator: [i32; 4],
        lhs: [i16; 4],
        rhs: [i16; 4],
    },
}

/// Result produced by one scheduled arithmetic operation.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum N200OperationResult {
    ScalarI16(i16),
    ScalarI32(i32),
    VectorI16([i16; 4]),
    VectorI32([i32; 4]),
}

/// Completed scheduler task and its execution outcome.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct N200ScheduledTaskResult {
    pub task_id: N200TaskId,
    pub instance_id: N200InstanceId,
    pub outcome: N200Result<N200OperationResult>,
}

/// Internal queued task.
#[derive(Debug, Clone, Copy)]
struct ScheduledTask {
    task_id: N200TaskId,
    instance_id: N200InstanceId,
    operation: N200Operation,
}

/// Default maximum number of pending tasks.
pub const N200_DEFAULT_MAX_PENDING_TASKS: usize = 4096;

/// FIFO execution scheduler for multiple N200 Virtual instances.
///
/// This first implementation executes one task at a time.
/// It does not provide parallel execution or hardware acceleration.
#[derive(Debug)]
pub struct N200ExecutionScheduler {
    queue: VecDeque<ScheduledTask>,
    max_pending_tasks: usize,
    next_task_id: Option<N200TaskId>,
}

impl Default for N200ExecutionScheduler {
    fn default() -> Self {
        Self {
            queue: VecDeque::new(),
            max_pending_tasks: N200_DEFAULT_MAX_PENDING_TASKS,
            next_task_id: Some(1),
        }
    }
}

impl N200ExecutionScheduler {
    /// Creates a scheduler with a configurable pending-task limit.
    pub fn new(max_pending_tasks: usize) -> N200Result<Self> {
        if max_pending_tasks == 0 {
            return Err(N200Error::InvalidConfiguration(
                "Maximum pending task count must be greater than zero".into(),
            ));
        }

        Ok(Self {
            queue: VecDeque::new(),
            max_pending_tasks,
            next_task_id: Some(1),
        })
    }

    /// Returns the maximum number of pending tasks.
    pub fn max_pending_tasks(&self) -> usize {
        self.max_pending_tasks
    }

    /// Returns the number of tasks waiting for execution.
    pub fn pending_task_count(&self) -> usize {
        self.queue.len()
    }

    /// Returns true when no tasks are waiting.
    pub fn is_empty(&self) -> bool {
        self.queue.is_empty()
    }

    /// Removes all pending tasks and returns the number removed.
    ///
    /// Task identifiers are not reset or reused.
    pub fn clear_pending(&mut self) -> usize {
        let removed_count = self.queue.len();
        self.queue.clear();
        removed_count
    }

    /// Adds an operation to the FIFO queue.
    ///
    /// The target instance must exist when the task is submitted.
    pub fn enqueue(
        &mut self,
        manager: &N200InstanceManager,
        instance_id: N200InstanceId,
        operation: N200Operation,
    ) -> N200Result<N200TaskId> {
        manager.instance(instance_id)?;

        if self.queue.len() >= self.max_pending_tasks {
            return Err(N200Error::ResourceLimitExceeded);
        }

        let task_id = self
            .next_task_id
            .ok_or(N200Error::ResourceLimitExceeded)?;

        self.next_task_id = task_id.checked_add(1);

        self.queue.push_back(ScheduledTask {
            task_id,
            instance_id,
            operation,
        });

        Ok(task_id)
    }

    /// Executes the next queued task.
    ///
    /// Returns `Ok(None)` when the queue is empty.
    ///
    /// Execution errors are returned inside the task result.
    /// A failed task is consumed, and the scheduler can continue
    /// processing subsequent tasks.
    pub fn execute_next(
        &mut self,
        manager: &mut N200InstanceManager,
    ) -> Option<N200ScheduledTaskResult> {
        let task = self.queue.pop_front()?;

        let outcome = match manager.instance_mut(task.instance_id) {
            Ok(processor) => execute_operation(processor, task.operation),
            Err(error) => Err(error),
        };

        Some(N200ScheduledTaskResult {
            task_id: task.task_id,
            instance_id: task.instance_id,
            outcome,
        })
    }
}

/// Dispatches one arithmetic operation to its target processor.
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
mod tests {
    use super::*;
    use crate::config::ProcessorConfig;

    fn running_manager(instance_count: usize) -> (N200InstanceManager, Vec<N200InstanceId>) {
        let mut manager = N200InstanceManager::new(instance_count.max(1))
            .expect("manager creation should succeed");

        let mut ids = Vec::new();

        for _ in 0..instance_count {
            let id = manager
                .create_instance(ProcessorConfig::default())
                .expect("instance creation should succeed");

            manager
                .instance_mut(id)
                .expect("instance should exist")
                .start()
                .expect("instance should start");

            ids.push(id);
        }

        (manager, ids)
    }

    #[test]
    fn scheduler_executes_tasks_in_fifo_order() {
        let (mut manager, ids) = running_manager(2);
        let mut scheduler = N200ExecutionScheduler::default();

        let first_id = scheduler
            .enqueue(
                &manager,
                ids[0],
                N200Operation::AddI16 { lhs: 10, rhs: 5 },
            )
            .unwrap();

        let second_id = scheduler
            .enqueue(
                &manager,
                ids[1],
                N200Operation::MulI16 { lhs: 6, rhs: 7 },
            )
            .unwrap();

        let first = scheduler.execute_next(&mut manager).unwrap();
        let second = scheduler.execute_next(&mut manager).unwrap();

        assert_eq!(first.task_id, first_id);
        assert_eq!(second.task_id, second_id);

        assert_eq!(
            first.outcome,
            Ok(N200OperationResult::ScalarI16(15))
        );

        assert_eq!(
            second.outcome,
            Ok(N200OperationResult::ScalarI16(42))
        );

        assert!(scheduler.is_empty());
    }

    #[test]
    fn scheduler_routes_tasks_to_independent_instances() {
        let (mut manager, ids) = running_manager(2);
        let mut scheduler = N200ExecutionScheduler::default();

        scheduler
            .enqueue(
                &manager,
                ids[0],
                N200Operation::AddI16 { lhs: 10, rhs: 5 },
            )
            .unwrap();

        scheduler
            .enqueue(
                &manager,
                ids[1],
                N200Operation::AddI16 { lhs: 100, rhs: 50 },
            )
            .unwrap();

        let first = scheduler.execute_next(&mut manager).unwrap();
        let second = scheduler.execute_next(&mut manager).unwrap();

        assert_eq!(first.instance_id, ids[0]);
        assert_eq!(second.instance_id, ids[1]);

        assert_eq!(
            first.outcome,
            Ok(N200OperationResult::ScalarI16(15))
        );

        assert_eq!(
            second.outcome,
            Ok(N200OperationResult::ScalarI16(150))
        );

        assert_eq!(
            manager.instance(ids[0]).unwrap().execution_state().operation_count(),
            1
        );

        assert_eq!(
            manager.instance(ids[1]).unwrap().execution_state().operation_count(),
            1
        );
    }

    #[test]
    fn scheduler_enforces_pending_task_limit() {
        let (manager, ids) = running_manager(1);
        let mut scheduler = N200ExecutionScheduler::new(1).unwrap();

        scheduler
            .enqueue(
                &manager,
                ids[0],
                N200Operation::AddI16 { lhs: 1, rhs: 2 },
            )
            .unwrap();

        let result = scheduler.enqueue(
            &manager,
            ids[0],
            N200Operation::AddI16 { lhs: 3, rhs: 4 },
        );

        assert_eq!(result, Err(N200Error::ResourceLimitExceeded));
        assert_eq!(scheduler.pending_task_count(), 1);
    }

    #[test]
    fn scheduler_rejects_unknown_instances() {
        let manager = N200InstanceManager::default();
        let mut scheduler = N200ExecutionScheduler::default();

        let result = scheduler.enqueue(
            &manager,
            999,
            N200Operation::AddI16 { lhs: 1, rhs: 2 },
        );

        assert_eq!(result, Err(N200Error::InstanceNotFound(999)));
        assert!(scheduler.is_empty());
    }

    #[test]
    fn scheduler_reports_execution_state_errors_and_continues() {
        let mut manager = N200InstanceManager::new(2).unwrap();

        let stopped_id = manager
            .create_instance(ProcessorConfig::default())
            .unwrap();

        let running_id = manager
            .create_instance(ProcessorConfig::default())
            .unwrap();

        manager.instance_mut(running_id).unwrap().start().unwrap();

        let mut scheduler = N200ExecutionScheduler::default();

        scheduler
            .enqueue(
                &manager,
                stopped_id,
                N200Operation::AddI16 { lhs: 1, rhs: 2 },
            )
            .unwrap();

        scheduler
            .enqueue(
                &manager,
                running_id,
                N200Operation::AddI16 { lhs: 5, rhs: 7 },
            )
            .unwrap();

        let failed = scheduler.execute_next(&mut manager).unwrap();
        let succeeded = scheduler.execute_next(&mut manager).unwrap();

        assert_eq!(
            failed.outcome,
            Err(N200Error::InvalidExecutionState)
        );

        assert_eq!(
            succeeded.outcome,
            Ok(N200OperationResult::ScalarI16(12))
        );
    }

    #[test]
    fn scheduler_reports_instances_removed_before_execution() {
        let (mut manager, ids) = running_manager(1);
        let mut scheduler = N200ExecutionScheduler::default();

        scheduler
            .enqueue(
                &manager,
                ids[0],
                N200Operation::AddI16 { lhs: 2, rhs: 3 },
            )
            .unwrap();

        manager.remove_instance(ids[0]).unwrap();

        let result = scheduler.execute_next(&mut manager).unwrap();

        assert_eq!(
            result.outcome,
            Err(N200Error::InstanceNotFound(ids[0]))
        );
    }

    #[test]
    fn scheduler_executes_vector_and_mac_operations() {
        let (mut manager, ids) = running_manager(1);
        let mut scheduler = N200ExecutionScheduler::default();

        scheduler
            .enqueue(
                &manager,
                ids[0],
                N200Operation::VectorAddI16 {
                    lhs: [10, 20, 30, 40],
                    rhs: [1, 2, 3, 4],
                },
            )
            .unwrap();

        scheduler
            .enqueue(
                &manager,
                ids[0],
                N200Operation::MacI16 {
                    accumulator: 5,
                    lhs: 10,
                    rhs: 20,
                },
            )
            .unwrap();

        let vector = scheduler.execute_next(&mut manager).unwrap();
        let mac = scheduler.execute_next(&mut manager).unwrap();

        assert_eq!(
            vector.outcome,
            Ok(N200OperationResult::VectorI16([11, 22, 33, 44]))
        );

        assert_eq!(
            mac.outcome,
            Ok(N200OperationResult::ScalarI32(205))
        );
    }

    #[test]
    fn scheduler_clear_pending_preserves_task_id_sequence() {
        let (manager, ids) = running_manager(1);
        let mut scheduler = N200ExecutionScheduler::default();

        let first_id = scheduler
            .enqueue(
                &manager,
                ids[0],
                N200Operation::AddI16 { lhs: 1, rhs: 1 },
            )
            .unwrap();

        assert_eq!(scheduler.clear_pending(), 1);

        let second_id = scheduler
            .enqueue(
                &manager,
                ids[0],
                N200Operation::AddI16 { lhs: 2, rhs: 2 },
            )
            .unwrap();

        assert_eq!(first_id, 1);
        assert_eq!(second_id, 2);
    }

    #[test]
    fn scheduler_rejects_zero_capacity() {
        let result = N200ExecutionScheduler::new(0);

        assert!(matches!(
            result,
            Err(N200Error::InvalidConfiguration(_))
        ));
    }
}

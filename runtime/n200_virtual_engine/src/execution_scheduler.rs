use std::collections::VecDeque;

use crate::error::{N200Error, N200Result};
use crate::instance_manager::{N200InstanceId, N200InstanceManager};
use crate::processor::N200Processor;

pub type N200TaskId = u64;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum N200Operation {
    AddI16 {
        lhs: i16,
        rhs: i16,
    },
    SubI16 {
        lhs: i16,
        rhs: i16,
    },
    MulI16 {
        lhs: i16,
        rhs: i16,
    },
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

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum N200OperationResult {
    ScalarI16(i16),
    ScalarI32(i32),
    VectorI16([i16; 4]),
    VectorI32([i32; 4]),
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct N200ScheduledTaskResult {
    pub task_id: N200TaskId,
    pub instance_id: N200InstanceId,
    pub outcome: N200Result<N200OperationResult>,
}

#[derive(Debug, Clone, Copy)]
struct ScheduledTask {
    task_id: N200TaskId,
    instance_id: N200InstanceId,
    operation: N200Operation,
}

pub const N200_DEFAULT_MAX_PENDING_TASKS: usize = 4096;

/// Sequential FIFO scheduler for multiple N200 Virtual instances.
///
/// This implementation executes one task at a time.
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

    pub fn max_pending_tasks(&self) -> usize {
        self.max_pending_tasks
    }

    pub fn pending_task_count(&self) -> usize {
        self.queue.len()
    }

    pub fn is_empty(&self) -> bool {
        self.queue.is_empty()
    }

    /// Removes all pending tasks without resetting task identifiers.
    pub fn clear_pending(&mut self) -> usize {
        let removed_count = self.queue.len();
        self.queue.clear();
        removed_count
    }

    /// Submits a task for an existing instance.
    pub fn enqueue(
        &mut self,
        manager: &N200InstanceManager,
        instance_id: N200InstanceId,
        operation: N200Operation,
    ) -> N200Result<N200TaskId> {
        drop(manager.instance(instance_id)?);

        if self.queue.len() >= self.max_pending_tasks {
            return Err(N200Error::ResourceLimitExceeded);
        }

        let task_id = self.next_task_id.ok_or(N200Error::ResourceLimitExceeded)?;

        self.next_task_id = task_id.checked_add(1);

        self.queue.push_back(ScheduledTask {
            task_id,
            instance_id,
            operation,
        });

        Ok(task_id)
    }

    /// Executes the next task, returning None when the queue is empty.
    ///
    /// Execution errors are stored in the task result. A failed task
    /// is consumed and does not prevent subsequent tasks from running.
    pub fn execute_next(
        &mut self,
        manager: &mut N200InstanceManager,
    ) -> Option<N200ScheduledTaskResult> {
        let task = self.queue.pop_front()?;

        let outcome = match manager.instance_mut(task.instance_id) {
            Ok(mut processor) => execute_operation(&mut processor, task.operation),
            Err(error) => Err(error),
        };

        Some(N200ScheduledTaskResult {
            task_id: task.task_id,
            instance_id: task.instance_id,
            outcome,
        })
    }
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

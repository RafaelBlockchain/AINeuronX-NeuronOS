
use crate::error::{N200Error, N200Result};

/// Current lifecycle status of one N200 Virtual processor instance.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ProcessorStatus {
    Ready,
    Running,
    Completed,
    Faulted,
}

/// Tracks the execution lifecycle and completed operation count.
///
/// This state controller does not execute processor instructions.
/// It provides lifecycle management for the virtual processor.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ExecutionState {
    status: ProcessorStatus,
    completed_operations: u64,
}

impl Default for ExecutionState {
    fn default() -> Self {
        Self {
            status: ProcessorStatus::Ready,
            completed_operations: 0,
        }
    }
}

impl ExecutionState {
    /// Returns the current processor status.
    pub fn status(&self) -> ProcessorStatus {
        self.status
    }

    /// Returns the number of successfully recorded operations.
    pub fn completed_operations(&self) -> u64 {
        self.completed_operations
    }

    /// Starts or restarts an execution session.
    ///
    /// A processor can start from Ready or Completed.
    /// Running and Faulted states cannot be started directly.
    pub fn start(&mut self) -> N200Result<()> {
        match self.status {
            ProcessorStatus::Ready | ProcessorStatus::Completed => {
                self.status = ProcessorStatus::Running;
                Ok(())
            }
            ProcessorStatus::Running | ProcessorStatus::Faulted => {
                Err(N200Error::InvalidExecutionState)
            }
        }
    }

    /// Records one successfully completed operation.
    ///
    /// The operation counter uses checked arithmetic to prevent overflow.
    pub fn complete_operation(&mut self) -> N200Result<()> {
        if self.status != ProcessorStatus::Running {
            return Err(N200Error::InvalidExecutionState);
        }

        let next_count = self
            .completed_operations
            .checked_add(1)
            .ok_or(N200Error::ResourceLimitExceeded)?;

        self.completed_operations = next_count;

        Ok(())
    }

    /// Marks the current execution session as completed.
    pub fn finish(&mut self) -> N200Result<()> {
        if self.status != ProcessorStatus::Running {
            return Err(N200Error::InvalidExecutionState);
        }

        self.status = ProcessorStatus::Completed;

        Ok(())
    }

    /// Marks the processor as faulted.
    ///
    /// Recovery requires an explicit reset.
    pub fn fault(&mut self) {
        self.status = ProcessorStatus::Faulted;
    }

    /// Resets the processor lifecycle and operation counter.
    pub fn reset(&mut self) {
        self.status = ProcessorStatus::Ready;
        self.completed_operations = 0;
    }
}

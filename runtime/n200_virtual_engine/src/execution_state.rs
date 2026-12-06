
use crate::error::{N200Error, N200Result};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ProcessorStatus {
    Ready,
    Running,
    Completed,
    Faulted,
}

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
    pub fn status(&self) -> ProcessorStatus {
        self.status
    }

    pub fn completed_operations(&self) -> u64 {
        self.completed_operations
    }

    pub fn start(&mut self) -> N200Result<()> {
        match self.status {
            ProcessorStatus::Ready | ProcessorStatus::Completed => {
                self.status = ProcessorStatus::Running;
                Ok(())
            }
            _ => Err(N200Error::InvalidExecutionState),
        }
    }

    pub fn complete_operation(&mut self) -> N200Result<()> {
        if self.status != ProcessorStatus::Running {
            return Err(N200Error::InvalidExecutionState);
        }

        self.completed_operations = self
            .completed_operations
            .checked_add(1)
            .ok_or(N200Error::ResourceLimitExceeded)?;

        Ok(())
    }

    pub fn finish(&mut self) -> N200Result<()> {
        if self.status != ProcessorStatus::Running {
            return Err(N200Error::InvalidExecutionState);
        }

        self.status = ProcessorStatus::Completed;
        Ok(())
    }

    pub fn fault(&mut self) {
        self.status = ProcessorStatus::Faulted;
    }

    pub fn reset(&mut self) {
        self.status = ProcessorStatus::Ready;
        self.completed_operations = 0;
    }
}

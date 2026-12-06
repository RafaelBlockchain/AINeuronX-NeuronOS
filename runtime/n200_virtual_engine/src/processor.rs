use crate::config::ProcessorConfig;
use crate::error::N200Result;
use crate::execution_state::ExecutionState;

/// Core processor controller for one N200 Virtual instance.
#[derive(Debug)]
pub struct N200Processor {
    config: ProcessorConfig,
    execution_state: ExecutionState,
}

impl N200Processor {
    /// Creates a new N200 processor using a validated configuration.
    pub fn new(config: ProcessorConfig) -> N200Result<Self> {
        config.validate()?;

        Ok(Self {
            config,
            execution_state: ExecutionState::default(),
        })
    }

    /// Returns the processor configuration.
    pub fn config(&self) -> &ProcessorConfig {
        &self.config
    }

    /// Returns the current execution state.
    pub fn execution_state(&self) -> &ExecutionState {
        &self.execution_state
    }

    /// Starts processor execution.
    pub fn start(&mut self) -> N200Result<()> {
        self.execution_state.start()
    }

    /// Records one completed operation.
    ///
    /// This currently tracks operations; it does not execute
    /// an arithmetic or matrix instruction.
    pub fn complete_operation(&mut self) -> N200Result<()> {
        self.execution_state.complete_operation()
    }

    /// Finishes the current execution session.
    pub fn finish(&mut self) -> N200Result<()> {
        self.execution_state.finish()
    }

    /// Marks the processor as faulted.
    ///
    /// Recovery requires an explicit reset.
    pub fn fault(&mut self) {
        self.execution_state.fault();
    }

    /// Resets processor execution state.
    pub fn reset(&mut self) {
        self.execution_state.reset();
    }

    /// Returns the configured logical mesh tile count.
    pub fn mesh_tile_count(&self) -> N200Result<usize> {
        self.config.mesh_tile_count()
    }
}

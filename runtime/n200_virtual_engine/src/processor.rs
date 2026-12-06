
use crate::config::ProcessorConfig;
use crate::error::N200Result;
use crate::execution_state::ExecutionState;

#[derive(Debug, Clone)]
pub struct N200Processor {
    config: ProcessorConfig,
    execution_state: ExecutionState,
}

impl N200Processor {
    pub fn new(config: ProcessorConfig) -> N200Result<Self> {
        config.validate()?;

        Ok(Self {
            config,
            execution_state: ExecutionState::default(),
        })
    }

    pub fn config(&self) -> &ProcessorConfig {
        &self.config
    }

    pub fn execution_state(&self) -> &ExecutionState {
        &self.execution_state
    }

    pub fn start(&mut self) -> N200Result<()> {
        self.execution_state.start()
    }

    pub fn complete_operation(&mut self) -> N200Result<()> {
        self.execution_state.complete_operation()
    }

    pub fn finish(&mut self) -> N200Result<()> {
        self.execution_state.finish()
    }

    pub fn reset(&mut self) {
        self.execution_state.reset();
    }

    pub fn mesh_tile_count(&self) -> N200Result<usize> {
        self.config.mesh_tile_count()
    }
        }

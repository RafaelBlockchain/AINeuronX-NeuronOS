use crate::compute_engine::N200ComputeEngine;
use crate::config::ProcessorConfig;
use crate::error::{N200Error, N200Result};
use crate::execution_state::{ExecutionState, ProcessorStatus};

/// Core processor controller for one N200 Virtual instance.
#[derive(Debug)]
pub struct N200Processor {
    config: ProcessorConfig,
    execution_state: ExecutionState,
    compute_engine: N200ComputeEngine,
}

impl N200Processor {
    /// Creates a new N200 processor using a validated configuration.
    pub fn new(config: ProcessorConfig) -> N200Result<Self> {
        config.validate()?;

        Ok(Self {
            config,
            execution_state: ExecutionState::default(),
            compute_engine: N200ComputeEngine::new(),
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

    /// Records one completed operation without executing arithmetic.
    ///
    /// This method is retained for explicit operation accounting.
    /// Use the execute methods to perform actual arithmetic.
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

    /// Executes one arithmetic operation while the processor is running.
    ///
    /// The completed-operation counter is updated only after the
    /// arithmetic operation has produced its result successfully.
    fn execute_operation<T>(
        &mut self,
        operation: impl FnOnce(&N200ComputeEngine) -> T,
    ) -> N200Result<T> {
        if self.execution_state.status() != ProcessorStatus::Running {
            return Err(N200Error::InvalidExecutionState);
        }

        let result = operation(&self.compute_engine);

        self.execution_state.complete_operation()?;

        Ok(result)
    }

    /// Executes signed 16-bit scalar addition.
    pub fn execute_add_i16(&mut self, lhs: i16, rhs: i16) -> N200Result<i16> {
        self.execute_operation(|engine| engine.add_i16(lhs, rhs))
    }

    /// Executes signed 16-bit scalar subtraction.
    pub fn execute_sub_i16(&mut self, lhs: i16, rhs: i16) -> N200Result<i16> {
        self.execute_operation(|engine| engine.sub_i16(lhs, rhs))
    }

    /// Executes signed 16-bit scalar multiplication.
    pub fn execute_mul_i16(&mut self, lhs: i16, rhs: i16) -> N200Result<i16> {
        self.execute_operation(|engine| engine.mul_i16(lhs, rhs))
    }

    /// Executes signed 32-bit scalar multiply-accumulate.
    pub fn execute_mac_i16(
        &mut self,
        accumulator: i32,
        lhs: i16,
        rhs: i16,
    ) -> N200Result<i32> {
        self.execute_operation(|engine| engine.mac_i16(accumulator, lhs, rhs))
    }

    /// Executes four-lane signed 16-bit vector addition.
    pub fn execute_vector_add_i16(
        &mut self,
        lhs: [i16; 4],
        rhs: [i16; 4],
    ) -> N200Result<[i16; 4]> {
        self.execute_operation(|engine| engine.vector_add_i16(lhs, rhs))
    }

    /// Executes four-lane signed 16-bit vector subtraction.
    pub fn execute_vector_sub_i16(
        &mut self,
        lhs: [i16; 4],
        rhs: [i16; 4],
    ) -> N200Result<[i16; 4]> {
        self.execute_operation(|engine| engine.vector_sub_i16(lhs, rhs))
    }

    /// Executes four-lane signed 16-bit vector multiplication.
    pub fn execute_vector_mul_i16(
        &mut self,
        lhs: [i16; 4],
        rhs: [i16; 4],
    ) -> N200Result<[i16; 4]> {
        self.execute_operation(|engine| engine.vector_mul_i16(lhs, rhs))
    }

    /// Executes four-lane signed 32-bit vector multiply-accumulate.
    pub fn execute_vector_mac_i16(
        &mut self,
        accumulator: [i32; 4],
        lhs: [i16; 4],
        rhs: [i16; 4],
    ) -> N200Result<[i32; 4]> {
        self.execute_operation(|engine| engine.vector_mac_i16(accumulator, lhs, rhs))
    } 
}

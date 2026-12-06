
use crate::error::{N200Error, N200Result};

pub const N200_DATA_WIDTH: u32 = 16;
pub const N200_ACC_WIDTH: u32 = 32;
pub const N200_VECTOR_LANES: usize = 4;
pub const N200_MAX_MESH_DIMENSION: usize = 1024;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ExecutionMode {
    Functional,
    CycleAware,
    ScalableVirtual,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ProcessorConfig {
    pub data_width: u32,
    pub accumulator_width: u32,
    pub vector_lanes: usize,
    pub mesh_rows: usize,
    pub mesh_cols: usize,
    pub execution_mode: ExecutionMode,
}

impl Default for ProcessorConfig {
    fn default() -> Self {
        Self {
            data_width: N200_DATA_WIDTH,
            accumulator_width: N200_ACC_WIDTH,
            vector_lanes: N200_VECTOR_LANES,
            mesh_rows: 2,
            mesh_cols: 2,
            execution_mode: ExecutionMode::Functional,
        }
    }
}

impl ProcessorConfig {
    pub fn validate(&self) -> N200Result<()> {
        if self.data_width != N200_DATA_WIDTH {
            return Err(N200Error::InvalidConfiguration(
                "N200 DATA_WIDTH must be 16 bits".into(),
            ));
        }

        if self.accumulator_width != N200_ACC_WIDTH {
            return Err(N200Error::InvalidConfiguration(
                "N200 ACC_WIDTH must be 32 bits".into(),
            ));
        }

        if self.vector_lanes != N200_VECTOR_LANES {
            return Err(N200Error::InvalidConfiguration(
                "N200 VECTOR_LANES must be 4".into(),
            ));
        }

        if self.mesh_rows == 0 || self.mesh_cols == 0 {
            return Err(N200Error::InvalidConfiguration(
                "Mesh dimensions must be greater than zero".into(),
            ));
        }

        if self.mesh_rows > N200_MAX_MESH_DIMENSION
            || self.mesh_cols > N200_MAX_MESH_DIMENSION
        {
            return Err(N200Error::InvalidConfiguration(
                "Mesh dimensions exceed the N200 architectural limit".into(),
            ));
        }

        self.mesh_tile_count()?;

        Ok(())
    }

    pub fn mesh_tile_count(&self) -> N200Result<usize> {
        self.mesh_rows
            .checked_mul(self.mesh_cols)
            .ok_or(N200Error::ResourceLimitExceeded)
    }
}

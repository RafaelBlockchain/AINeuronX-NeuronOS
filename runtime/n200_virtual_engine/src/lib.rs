
#![forbid(unsafe_code)]

//! AINeuronX N200 Virtual Runtime.
//!
//! This crate provides the foundational runtime structures for configuring
//! and managing N200 Virtual processor instances.
//!
//! Arithmetic execution, matrix computation, multi-instance orchestration,
//! licensing, and deployment are separate implementation stages.

pub mod config;
pub mod error;
pub mod execution_state;
pub mod processor;

pub use config::{
    ExecutionMode,
    ProcessorConfig,
    N200_ACC_WIDTH,
    N200_DATA_WIDTH,
    N200_MAX_MESH_DIMENSION,
    N200_MAX_MESH_TILES,
    N200_VECTOR_LANES,
};

pub use error::{N200Error, N200Result};

pub use execution_state::{
    ExecutionState,
    ProcessorStatus,
};

pub use processor::N200Processor;

/// Official runtime name.
pub const N200_RUNTIME_NAME: &str = "AINeuronX N200 Virtual Runtime";

/// Runtime version, obtained from Cargo package metadata.
pub const N200_RUNTIME_VERSION: &str = env!("CARGO_PKG_VERSION");

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn runtime_metadata_is_available() {
        assert_eq!(
            N200_RUNTIME_NAME,
            "AINeuronX N200 Virtual Runtime"
        );

        assert!(!N200_RUNTIME_VERSION.is_empty());
    }

    #[test]
    fn architectural_constants_are_available() {
        assert_eq!(N200_DATA_WIDTH, 16);
        assert_eq!(N200_ACC_WIDTH, 32);
        assert_eq!(N200_VECTOR_LANES, 4);
        assert_eq!(N200_MAX_MESH_DIMENSION, 1024);
        assert_eq!(N200_MAX_MESH_TILES, 1_048_576);
    }
}


#![forbid(unsafe_code)]

pub mod config;
pub mod error;
pub mod execution_state;
pub mod processor;

pub use config::{ExecutionMode, ProcessorConfig};
pub use error::{N200Error, N200Result};
pub use execution_state::{ExecutionState, ProcessorStatus};
pub use processor::N200Processor;

pub const N200_RUNTIME_NAME: &str = "AINeuronX N200 Virtual Runtime";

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
}

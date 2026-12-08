#![forbid(unsafe_code)]

//! AINeuronX N200 Virtual Runtime.
//!
//! This crate provides foundational runtime structures, functional
//! arithmetic execution, independent multi-instance management,
//! sequential task scheduling, and concurrent multi-worker execution.
//!
//! Matrix computation, systolic execution, cycle-accurate simulation,
//! licensing, and deployment are separate stages.

pub mod compute_engine;
pub mod concurrent_execution_scheduler;
pub mod config;
pub mod error;
pub mod execution_scheduler;
pub mod execution_state;
pub mod host_environment;
pub mod instance_manager;
pub mod persistent_config;
pub mod processor;
pub mod resource_manager;
pub mod runtime_orchestrator;

pub use compute_engine::N200ComputeEngine;

pub use host_environment::HostProfile;

pub use resource_manager::{N200ResourceManager, ResourceLimits};

pub use concurrent_execution_scheduler::N200ConcurrentExecutionScheduler;

pub use config::{
    ExecutionMode, ProcessorConfig, N200_ACC_WIDTH, N200_DATA_WIDTH, N200_MAX_MESH_DIMENSION,
    N200_MAX_MESH_TILES, N200_VECTOR_LANES,
};

pub use error::{N200Error, N200Result};

pub use execution_scheduler::{
    N200ExecutionScheduler, N200Operation, N200OperationResult, N200ScheduledTaskResult,
    N200TaskId, N200_DEFAULT_MAX_PENDING_TASKS,
};

pub use execution_state::{ExecutionState, ProcessorStatus};

pub use instance_manager::{N200InstanceId, N200InstanceManager, N200_DEFAULT_MAX_INSTANCES};

pub use processor::N200Processor;

pub use persistent_config::PersistentConfig;

pub use runtime_orchestrator::N200RuntimeOrchestrator;

/// Official runtime name.
pub const N200_RUNTIME_NAME: &str = "AINeuronX N200 Virtual Runtime";

/// Runtime version, obtained from Cargo package metadata.
pub const N200_RUNTIME_VERSION: &str = env!("CARGO_PKG_VERSION");

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn runtime_metadata_is_available() {
        assert_eq!(N200_RUNTIME_NAME, "AINeuronX N200 Virtual Runtime");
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

    #[test]
    fn compute_engine_is_available() {
        let engine = N200ComputeEngine::new();

        assert_eq!(engine.add_i16(15, 5), 20);
        assert_eq!(engine.mul_i16(50, -24), -1200);
    }

    #[test]
    fn instance_manager_is_available() {
        let manager = N200InstanceManager::default();

        assert_eq!(manager.instance_count(), 0);
        assert_eq!(manager.max_instances(), N200_DEFAULT_MAX_INSTANCES);
    }

    #[test]
    fn execution_scheduler_is_available() {
        let scheduler = N200ExecutionScheduler::default();

        assert_eq!(
            scheduler.max_pending_tasks(),
            N200_DEFAULT_MAX_PENDING_TASKS
        );

        assert_eq!(scheduler.pending_task_count(), 0);
        assert!(scheduler.is_empty());
    }
}

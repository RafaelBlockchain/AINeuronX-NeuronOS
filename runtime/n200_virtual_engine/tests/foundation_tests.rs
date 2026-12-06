
use n200_virtual_engine::{
    ExecutionMode,
    ExecutionState,
    N200Error,
    N200Processor,
    ProcessorConfig,
    ProcessorStatus,
    N200_ACC_WIDTH,
    N200_DATA_WIDTH,
    N200_MAX_MESH_DIMENSION,
    N200_MAX_MESH_TILES,
    N200_VECTOR_LANES,
};

#[test]
fn default_configuration_is_valid() {
    let config = ProcessorConfig::default();

    assert!(config.validate().is_ok());
    assert_eq!(config.data_width, 16);
    assert_eq!(config.accumulator_width, 32);
    assert_eq!(config.vector_lanes, 4);
    assert_eq!(config.mesh_rows, 2);
    assert_eq!(config.mesh_cols, 2);
}

#[test]
fn architectural_constants_match_n200_specification() {
    assert_eq!(N200_DATA_WIDTH, 16);
    assert_eq!(N200_ACC_WIDTH, 32);
    assert_eq!(N200_VECTOR_LANES, 4);
    assert_eq!(N200_MAX_MESH_DIMENSION, 1024);
    assert_eq!(N200_MAX_MESH_TILES, 1_048_576);
}

#[test]
fn default_execution_mode_is_functional() {
    let config = ProcessorConfig::default();

    assert_eq!(config.execution_mode, ExecutionMode::Functional);
}

#[test]
fn processor_initializes_in_ready_state() {
    let processor = N200Processor::new(ProcessorConfig::default())
        .expect("default configuration should be valid");

    assert_eq!(
        processor.execution_state().status(),
        ProcessorStatus::Ready
    );

    assert_eq!(
        processor.execution_state().completed_operations(),
        0
    );
}

#[test]
fn default_mesh_contains_four_logical_tiles() {
    let processor = N200Processor::new(ProcessorConfig::default())
        .expect("default configuration should be valid");

    assert_eq!(processor.mesh_tile_count().unwrap(), 4);
}

#[test]
fn configuration_accepts_32_by_32_mesh() {
    let config = ProcessorConfig {
        mesh_rows: 32,
        mesh_cols: 32,
        ..ProcessorConfig::default()
    };

    assert!(config.validate().is_ok());
    assert_eq!(config.mesh_tile_count().unwrap(), 1024);
}

#[test]
fn configuration_accepts_maximum_logical_mesh() {
    let config = ProcessorConfig {
        mesh_rows: 1024,
        mesh_cols: 1024,
        ..ProcessorConfig::default()
    };

    assert!(config.validate().is_ok());
    assert_eq!(config.mesh_tile_count().unwrap(), 1_048_576);
}

#[test]
fn configuration_rejects_zero_mesh_rows() {
    let config = ProcessorConfig {
        mesh_rows: 0,
        ..ProcessorConfig::default()
    };

    assert!(matches!(
        config.validate(),
        Err(N200Error::InvalidConfiguration(_))
    ));
}

#[test]
fn configuration_rejects_zero_mesh_columns() {
    let config = ProcessorConfig {
        mesh_cols: 0,
        ..ProcessorConfig::default()
    };

    assert!(matches!(
        config.validate(),
        Err(N200Error::InvalidConfiguration(_))
    ));
}

#[test]
fn configuration_rejects_mesh_dimension_above_limit() {
    let config = ProcessorConfig {
        mesh_rows: 1025,
        mesh_cols: 2,
        ..ProcessorConfig::default()
    };

    assert!(matches!(
        config.validate(),
        Err(N200Error::InvalidConfiguration(_))
    ));
}

#[test]
fn configuration_rejects_invalid_data_width() {
    let config = ProcessorConfig {
        data_width: 32,
        ..ProcessorConfig::default()
    };

    assert!(matches!(
        config.validate(),
        Err(N200Error::InvalidConfiguration(_))
    ));
}

#[test]
fn configuration_rejects_invalid_accumulator_width() {
    let config = ProcessorConfig {
        accumulator_width: 64,
        ..ProcessorConfig::default()
    };

    assert!(matches!(
        config.validate(),
        Err(N200Error::InvalidConfiguration(_))
    ));
}

#[test]
fn configuration_rejects_invalid_vector_lane_count() {
    let config = ProcessorConfig {
        vector_lanes: 8,
        ..ProcessorConfig::default()
    };

    assert!(matches!(
        config.validate(),
        Err(N200Error::InvalidConfiguration(_))
    ));
}

#[test]
fn processor_rejects_invalid_configuration() {
    let config = ProcessorConfig {
        vector_lanes: 8,
        ..ProcessorConfig::default()
    };

    assert!(matches!(
        N200Processor::new(config),
        Err(N200Error::InvalidConfiguration(_))
    ));
}

#[test]
fn execution_state_starts_in_ready_status() {
    let state = ExecutionState::default();

    assert_eq!(state.status(), ProcessorStatus::Ready);
    assert_eq!(state.completed_operations(), 0);
}

#[test]
fn execution_lifecycle_completes_successfully() {
    let mut processor = N200Processor::new(ProcessorConfig::default())
        .expect("default configuration should be valid");

    processor.start().unwrap();

    assert_eq!(
        processor.execution_state().status(),
        ProcessorStatus::Running
    );

    processor.complete_operation().unwrap();
    processor.finish().unwrap();

    assert_eq!(
        processor.execution_state().status(),
        ProcessorStatus::Completed
    );

    assert_eq!(
        processor.execution_state().completed_operations(),
        1
    );
}

#[test]
fn execution_state_records_multiple_operations() {
    let mut state = ExecutionState::default();

    state.start().unwrap();

    state.complete_operation().unwrap();
    state.complete_operation().unwrap();
    state.complete_operation().unwrap();

    assert_eq!(state.completed_operations(), 3);
}

#[test]
fn operation_is_rejected_before_execution_starts() {
    let mut state = ExecutionState::default();

    assert_eq!(
        state.complete_operation(),
        Err(N200Error::InvalidExecutionState)
    );
}

#[test]
fn operation_is_rejected_after_execution_finishes() {
    let mut state = ExecutionState::default();

    state.start().unwrap();
    state.finish().unwrap();

    assert_eq!(
        state.complete_operation(),
        Err(N200Error::InvalidExecutionState)
    );
}

#[test]
fn processor_cannot_start_twice_without_finishing() {
    let mut processor = N200Processor::new(ProcessorConfig::default())
        .expect("default configuration should be valid");

    processor.start().unwrap();

    assert_eq!(
        processor.start(),
        Err(N200Error::InvalidExecutionState)
    );
}

#[test]
fn execution_cannot_finish_before_starting() {
    let mut state = ExecutionState::default();

    assert_eq!(
        state.finish(),
        Err(N200Error::InvalidExecutionState)
    );
}

#[test]
fn completed_execution_can_be_restarted() {
    let mut state = ExecutionState::default();

    state.start().unwrap();
    state.complete_operation().unwrap();
    state.finish().unwrap();

    state.start().unwrap();

    assert_eq!(state.status(), ProcessorStatus::Running);
    assert_eq!(state.completed_operations(), 1);
}

#[test]
fn faulted_execution_cannot_restart_without_reset() {
    let mut state = ExecutionState::default();

    state.start().unwrap();
    state.fault();

    assert_eq!(state.status(), ProcessorStatus::Faulted);

    assert_eq!(
        state.start(),
        Err(N200Error::InvalidExecutionState)
    );
}

#[test]
fn reset_restores_processor_to_ready_state() {
    let mut processor = N200Processor::new(ProcessorConfig::default())
        .expect("default configuration should be valid");

    processor.start().unwrap();
    processor.complete_operation().unwrap();
    processor.fault();

    processor.reset();

    assert_eq!(
        processor.execution_state().status(),
        ProcessorStatus::Ready
    );

    assert_eq!(
        processor.execution_state().completed_operations(),
        0
    );
}

#[test]
fn reset_recovers_faulted_execution_state() {
    let mut state = ExecutionState::default();

    state.start().unwrap();
    state.fault();
    state.reset();

    assert_eq!(state.status(), ProcessorStatus::Ready);
    assert_eq!(state.completed_operations(), 0);

    assert!(state.start().is_ok());
        }

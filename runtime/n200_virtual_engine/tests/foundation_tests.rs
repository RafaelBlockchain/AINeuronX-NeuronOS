
use n200_virtual_engine::{
    ExecutionMode,
    N200Error,
    N200Processor,
    ProcessorConfig,
    ProcessorStatus,
};

#[test]
fn default_processor_configuration_is_valid() {
    let config = ProcessorConfig::default();

    assert!(config.validate().is_ok());
    assert_eq!(config.vector_lanes, 4);
    assert_eq!(config.mesh_rows, 2);
    assert_eq!(config.mesh_cols, 2);
}

#[test]
fn processor_initializes_successfully() {
    let processor =
        N200Processor::new(ProcessorConfig::default()).unwrap();

    assert_eq!(
        processor.execution_state().status(),
        ProcessorStatus::Ready
    );
}

#[test]
fn processor_reports_mesh_tile_count() {
    let processor =
        N200Processor::new(ProcessorConfig::default()).unwrap();

    assert_eq!(processor.mesh_tile_count().unwrap(), 4);
}

#[test]
fn processor_accepts_32_by_32_configuration() {
    let config = ProcessorConfig {
        mesh_rows: 32,
        mesh_cols: 32,
        ..ProcessorConfig::default()
    };

    let processor = N200Processor::new(config).unwrap();

    assert_eq!(processor.mesh_tile_count().unwrap(), 1024);
}

#[test]
fn processor_accepts_logical_1024_by_1024_configuration() {
    let config = ProcessorConfig {
        mesh_rows: 1024,
        mesh_cols: 1024,
        ..ProcessorConfig::default()
    };

    let processor = N200Processor::new(config).unwrap();

    assert_eq!(
        processor.mesh_tile_count().unwrap(),
        1_048_576
    );
}

#[test]
fn processor_rejects_invalid_vector_lane_count() {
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
fn processor_rejects_zero_mesh_dimension() {
    let config = ProcessorConfig {
        mesh_rows: 0,
        ..ProcessorConfig::default()
    };

    assert!(matches!(
        N200Processor::new(config),
        Err(N200Error::InvalidConfiguration(_))
    ));
}

#[test]
fn execution_lifecycle_works() {
    let mut processor =
        N200Processor::new(ProcessorConfig::default()).unwrap();

    processor.start().unwrap();

    assert_eq!(
        processor.execution_state().status(),
        ProcessorStatus::Running
    );

    processor.finish().unwrap();

    assert_eq!(
        processor.execution_state().status(),
        ProcessorStatus::Completed
    );
}

#[test]
fn processor_can_be_reset() {
    let mut processor =
        N200Processor::new(ProcessorConfig::default()).unwrap();

    processor.start().unwrap();
    processor.finish().unwrap();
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
fn default_execution_mode_is_functional() {
    assert_eq!(
        ProcessorConfig::default().execution_mode,
        ExecutionMode::Functional
    );
}

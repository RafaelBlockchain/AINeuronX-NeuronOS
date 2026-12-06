use n200_virtual_engine::{
    N200Error, N200Processor, ProcessorConfig, ProcessorStatus,
};

fn processor() -> N200Processor {
    N200Processor::new(ProcessorConfig::default())
        .expect("default configuration should be valid")
}

#[test]
fn processor_executes_scalar_addition() {
    let mut processor = processor();
    processor.start().unwrap();

    let result = processor.execute_add_i16(15, 5).unwrap();

    assert_eq!(result, 20);
    assert_eq!(processor.execution_state().completed_operations(), 1);
}

#[test]
fn processor_executes_scalar_subtraction() {
    let mut processor = processor();
    processor.start().unwrap();

    let result = processor.execute_sub_i16(15, 5).unwrap();

    assert_eq!(result, 10);
    assert_eq!(processor.execution_state().completed_operations(), 1);
}

#[test]
fn processor_executes_scalar_multiplication() {
    let mut processor = processor();
    processor.start().unwrap();

    let result = processor.execute_mul_i16(50, -24).unwrap();

    assert_eq!(result, -1200);
    assert_eq!(processor.execution_state().completed_operations(), 1);
}

#[test]
fn processor_executes_scalar_mac() {
    let mut processor = processor();
    processor.start().unwrap();

    let result = processor.execute_mac_i16(100, 50, -24).unwrap();

    assert_eq!(result, -1100);
    assert_eq!(processor.execution_state().completed_operations(), 1);
}

#[test]
fn processor_executes_vector_addition() {
    let mut processor = processor();
    processor.start().unwrap();

    let result = processor
        .execute_vector_add_i16([10, 20, 30, 40], [5, 10, 15, 20])
        .unwrap();

    assert_eq!(result, [15, 30, 45, 60]);
    assert_eq!(processor.execution_state().completed_operations(), 1);
}

#[test]
fn processor_executes_vector_subtraction() {
    let mut processor = processor();
    processor.start().unwrap();

    let result = processor
        .execute_vector_sub_i16([10, 20, 30, 40], [5, 10, 15, 20])
        .unwrap();

    assert_eq!(result, [5, 10, 15, 20]);
    assert_eq!(processor.execution_state().completed_operations(), 1);
}

#[test]
fn processor_executes_vector_multiplication() {
    let mut processor = processor();
    processor.start().unwrap();

    let result = processor
        .execute_vector_mul_i16([2, 3, 4, 5], [10, 20, 30, 40])
        .unwrap();

    assert_eq!(result, [20, 60, 120, 200]);
    assert_eq!(processor.execution_state().completed_operations(), 1);
}

#[test]
fn processor_executes_vector_mac() {
    let mut processor = processor();
    processor.start().unwrap();

    let result = processor
        .execute_vector_mac_i16(
            [10, 20, 30, 40],
            [2, 3, 4, 5],
            [10, 20, 30, 40],
        )
        .unwrap();

    assert_eq!(result, [30, 80, 150, 240]);
    assert_eq!(processor.execution_state().completed_operations(), 1);
}

#[test]
fn processor_counts_multiple_executed_operations() {
    let mut processor = processor();
    processor.start().unwrap();

    processor.execute_add_i16(10, 5).unwrap();
    processor.execute_mul_i16(4, 5).unwrap();
    processor.execute_mac_i16(100, 2, 3).unwrap();

    assert_eq!(processor.execution_state().completed_operations(), 3);
}

#[test]
fn arithmetic_is_rejected_before_starting() {
    let mut processor = processor();

    assert_eq!(
        processor.execute_add_i16(10, 5),
        Err(N200Error::InvalidExecutionState)
    );

    assert_eq!(processor.execution_state().completed_operations(), 0);
}

#[test]
fn arithmetic_is_rejected_after_finishing() {
    let mut processor = processor();
    processor.start().unwrap();
    processor.finish().unwrap();

    assert_eq!(
        processor.execute_add_i16(10, 5),
        Err(N200Error::InvalidExecutionState)
    );

    assert_eq!(processor.execution_state().completed_operations(), 0);
}

#[test]
fn arithmetic_is_rejected_after_fault() {
    let mut processor = processor();
    processor.start().unwrap();
    processor.fault();

    assert_eq!(
        processor.execute_mul_i16(10, 5),
        Err(N200Error::InvalidExecutionState)
    );

    assert_eq!(processor.execution_state().status(), ProcessorStatus::Faulted);
    assert_eq!(processor.execution_state().completed_operations(), 0);
}

#[test]
fn reset_allows_arithmetic_execution_again() {
    let mut processor = processor();
    processor.start().unwrap();
    processor.fault();
    processor.reset();

    assert_eq!(processor.execution_state().status(), ProcessorStatus::Ready);

    processor.start().unwrap();

    let result = processor.execute_add_i16(7, 8).unwrap();

    assert_eq!(result, 15);
    assert_eq!(processor.execution_state().completed_operations(), 1);
}

#[test]
fn arithmetic_overflow_is_preserved_through_processor() {
    let mut processor = processor();
    processor.start().unwrap();

    let result = processor.execute_add_i16(i16::MAX, 1).unwrap();

    assert_eq!(result, i16::MIN);
    assert_eq!(processor.execution_state().completed_operations(), 1);
}

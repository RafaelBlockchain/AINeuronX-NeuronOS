use n200_virtual_engine::{
    N200Error, N200InstanceManager, N200Processor, ProcessorConfig, ProcessorStatus,
};

fn manager(max_instances: usize) -> N200InstanceManager {
    N200InstanceManager::new(max_instances).expect("instance manager configuration should be valid")
}

fn default_config() -> ProcessorConfig {
    ProcessorConfig::default()
}

#[test]
fn manager_creates_independent_instances() {
    let mut manager = manager(10);

    let first = manager.create_instance(default_config()).unwrap();
    let second = manager.create_instance(default_config()).unwrap();

    assert_ne!(first, second);
    assert_eq!(manager.instance_count(), 2);
}

#[test]
fn manager_assigns_unique_incremental_ids() {
    let mut manager = manager(10);

    let first = manager.create_instance(default_config()).unwrap();
    let second = manager.create_instance(default_config()).unwrap();
    let third = manager.create_instance(default_config()).unwrap();

    assert_eq!(first, 1);
    assert_eq!(second, 2);
    assert_eq!(third, 3);
}

#[test]
fn instances_have_independent_execution_states() {
    let mut manager = manager(10);

    let first = manager.create_instance(default_config()).unwrap();
    let second = manager.create_instance(default_config()).unwrap();

    manager.instance_mut(first).unwrap().start().unwrap();

    assert_eq!(
        manager.instance(first).unwrap().execution_state().status(),
        ProcessorStatus::Running
    );

    assert_eq!(
        manager.instance(second).unwrap().execution_state().status(),
        ProcessorStatus::Ready
    );
}

#[test]
fn instances_execute_arithmetic_independently() {
    let mut manager = manager(10);

    let first = manager.create_instance(default_config()).unwrap();
    let second = manager.create_instance(default_config()).unwrap();

    manager.instance_mut(first).unwrap().start().unwrap();
    manager.instance_mut(second).unwrap().start().unwrap();

    let first_result = manager
        .instance_mut(first)
        .unwrap()
        .execute_add_i16(10, 5)
        .unwrap();

    let second_result = manager
        .instance_mut(second)
        .unwrap()
        .execute_mul_i16(10, 5)
        .unwrap();

    assert_eq!(first_result, 15);
    assert_eq!(second_result, 50);

    assert_eq!(
        manager
            .instance(first)
            .unwrap()
            .execution_state()
            .completed_operations(),
        1
    );

    assert_eq!(
        manager
            .instance(second)
            .unwrap()
            .execution_state()
            .completed_operations(),
        1
    );
}

#[test]
fn manager_enforces_instance_limit() {
    let mut manager = manager(2);

    manager.create_instance(default_config()).unwrap();
    manager.create_instance(default_config()).unwrap();

    assert_eq!(
        manager.create_instance(default_config()),
        Err(N200Error::ResourceLimitExceeded)
    );

    assert_eq!(manager.instance_count(), 2);
}

#[test]
fn manager_rejects_zero_instance_limit() {
    assert!(matches!(
        N200InstanceManager::new(0),
        Err(N200Error::InvalidConfiguration(_))
    ));
}

#[test]
fn invalid_configuration_does_not_create_instance() {
    let mut manager = manager(10);
    let mut invalid_config = default_config();

    invalid_config.data_width = 32;

    assert!(matches!(
        manager.create_instance(invalid_config),
        Err(N200Error::InvalidConfiguration(_))
    ));

    assert_eq!(manager.instance_count(), 0);

    let valid_id = manager.create_instance(default_config()).unwrap();

    assert_eq!(valid_id, 1);
}

#[test]
fn manager_rejects_unknown_instance_ids() {
    let manager = manager(10);

    assert!(matches!(
        manager.instance(999),
        Err(N200Error::InstanceNotFound(999))
    ));
}

#[test]
fn manager_can_remove_instances() {
    let mut manager = manager(10);

    let instance_id = manager.create_instance(default_config()).unwrap();

    let removed = manager.remove_instance(instance_id).unwrap();

    assert_eq!(removed.execution_state().status(), ProcessorStatus::Ready);

    assert_eq!(manager.instance_count(), 0);
    assert!(manager.is_empty());

    assert!(matches!(
        manager.instance(instance_id),
        Err(N200Error::InstanceNotFound(_))
    ));
}

#[test]
fn removed_instance_ids_are_not_reused() {
    let mut manager = manager(2);

    let first = manager.create_instance(default_config()).unwrap();

    manager.remove_instance(first).unwrap();

    let second = manager.create_instance(default_config()).unwrap();

    assert_ne!(first, second);
    assert_eq!(second, 2);
}

#[test]
fn manager_releases_capacity_after_removal() {
    let mut manager = manager(1);

    let first = manager.create_instance(default_config()).unwrap();

    assert_eq!(
        manager.create_instance(default_config()),
        Err(N200Error::ResourceLimitExceeded)
    );

    manager.remove_instance(first).unwrap();

    let second = manager.create_instance(default_config()).unwrap();

    assert_eq!(second, 2);
    assert_eq!(manager.instance_count(), 1);
}

#[test]
fn manager_returns_active_instance_ids() {
    let mut manager = manager(10);

    let first = manager.create_instance(default_config()).unwrap();
    let second = manager.create_instance(default_config()).unwrap();
    let third = manager.create_instance(default_config()).unwrap();

    manager.remove_instance(second).unwrap();

    let active_ids: Vec<u64> = manager.instance_ids().collect();

    assert_eq!(active_ids, vec![first, third]);
}

#[test]
fn manager_instances_are_independent_after_fault_and_reset() {
    let mut manager = manager(10);

    let first = manager.create_instance(default_config()).unwrap();
    let second = manager.create_instance(default_config()).unwrap();

    manager.instance_mut(first).unwrap().start().unwrap();
    manager.instance_mut(second).unwrap().start().unwrap();

    manager.instance_mut(first).unwrap().fault();
    manager.instance_mut(first).unwrap().reset();

    assert_eq!(
        manager.instance(first).unwrap().execution_state().status(),
        ProcessorStatus::Ready
    );

    assert_eq!(
        manager.instance(second).unwrap().execution_state().status(),
        ProcessorStatus::Running
    );
}

#[test]
fn manager_can_access_mutable_processor_instances() {
    let mut manager = manager(10);

    let instance_id = manager.create_instance(default_config()).unwrap();

    let processor: &mut N200Processor = manager.instance_mut(instance_id).unwrap();

    processor.start().unwrap();

    assert_eq!(
        processor.execution_state().status(),
        ProcessorStatus::Running
    );
}

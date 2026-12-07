use std::collections::HashSet;

use n200_virtual_engine::{N200Error, N200InstanceManager, ProcessorConfig, ProcessorStatus};

const STRESS_INSTANCE_COUNT: usize = 215;

fn default_config() -> ProcessorConfig {
    ProcessorConfig::default()
}

fn create_stress_manager() -> N200InstanceManager {
    N200InstanceManager::new(STRESS_INSTANCE_COUNT)
        .expect("215-instance manager configuration should be valid")
}

#[test]
fn stress_creates_215_instances_with_unique_ids() {
    let mut manager = create_stress_manager();
    let mut instance_ids = Vec::with_capacity(STRESS_INSTANCE_COUNT);

    for _ in 0..STRESS_INSTANCE_COUNT {
        let id = manager
            .create_instance(default_config())
            .expect("instance creation should succeed");

        instance_ids.push(id);
    }

    let unique_ids: HashSet<u64> = instance_ids.iter().copied().collect();

    assert_eq!(manager.instance_count(), STRESS_INSTANCE_COUNT);
    assert_eq!(unique_ids.len(), STRESS_INSTANCE_COUNT);
    assert_eq!(instance_ids.first(), Some(&1));
    assert_eq!(instance_ids.last(), Some(&215));

    for id in &instance_ids {
        assert_eq!(
            manager.instance(*id).unwrap().execution_state().status(),
            ProcessorStatus::Ready
        );
    }
}

#[test]
fn stress_executes_operations_on_independent_instances() {
    let mut manager = create_stress_manager();
    let mut instance_ids = Vec::with_capacity(STRESS_INSTANCE_COUNT);

    for _ in 0..STRESS_INSTANCE_COUNT {
        let id = manager.create_instance(default_config()).unwrap();
        instance_ids.push(id);
    }

    let first_id = instance_ids[0];
    let middle_id = instance_ids[107];
    let last_id = instance_ids[214];

    manager.instance_mut(first_id).unwrap().start().unwrap();
    manager.instance_mut(middle_id).unwrap().start().unwrap();
    manager.instance_mut(last_id).unwrap().start().unwrap();

    let first_result = manager
        .instance_mut(first_id)
        .unwrap()
        .execute_add_i16(100, 25)
        .unwrap();

    let middle_result = manager
        .instance_mut(middle_id)
        .unwrap()
        .execute_mul_i16(12, 12)
        .unwrap();

    let last_result = manager
        .instance_mut(last_id)
        .unwrap()
        .execute_mac_i16(10, 20, 5)
        .unwrap();

    assert_eq!(first_result, 125);
    assert_eq!(middle_result, 144);
    assert_eq!(last_result, 205);

    for id in [first_id, middle_id, last_id] {
        assert_eq!(
            manager
                .instance(id)
                .unwrap()
                .execution_state()
                .completed_operations(),
            1
        );
    }

    for id in instance_ids
        .iter()
        .copied()
        .filter(|id| *id != first_id && *id != middle_id && *id != last_id)
    {
        assert_eq!(
            manager
                .instance(id)
                .unwrap()
                .execution_state()
                .completed_operations(),
            0
        );

        assert_eq!(
            manager.instance(id).unwrap().execution_state().status(),
            ProcessorStatus::Ready
        );
    }

    assert_eq!(manager.instance_count(), STRESS_INSTANCE_COUNT);
}

#[test]
fn stress_removes_and_recreates_instances_without_reusing_ids() {
    let mut manager = create_stress_manager();
    let mut original_ids = Vec::with_capacity(STRESS_INSTANCE_COUNT);

    for _ in 0..STRESS_INSTANCE_COUNT {
        original_ids.push(manager.create_instance(default_config()).unwrap());
    }

    let removed_ids = [original_ids[0], original_ids[107], original_ids[214]];

    for id in removed_ids {
        manager.remove_instance(id).unwrap();
    }

    assert_eq!(manager.instance_count(), 212);

    let recreated_first = manager.create_instance(default_config()).unwrap();
    let recreated_second = manager.create_instance(default_config()).unwrap();
    let recreated_third = manager.create_instance(default_config()).unwrap();

    assert_eq!(recreated_first, 216);
    assert_eq!(recreated_second, 217);
    assert_eq!(recreated_third, 218);

    for recreated_id in [recreated_first, recreated_second, recreated_third] {
        assert!(!original_ids.contains(&recreated_id));
    }

    assert_eq!(manager.instance_count(), STRESS_INSTANCE_COUNT);

    let active_ids: HashSet<u64> = manager.instance_ids().collect();

    assert_eq!(active_ids.len(), STRESS_INSTANCE_COUNT);

    for removed_id in removed_ids {
        assert!(!active_ids.contains(&removed_id));

        assert!(matches!(
            manager.instance(removed_id),
            Err(N200Error::InstanceNotFound(_))
        ));
    }
}

#[test]
fn stress_enforces_the_215_instance_capacity_limit() {
    let mut manager = create_stress_manager();

    for _ in 0..STRESS_INSTANCE_COUNT {
        manager.create_instance(default_config()).unwrap();
    }

    assert_eq!(manager.instance_count(), 215);
    assert_eq!(manager.max_instances(), 215);

    assert_eq!(
        manager.create_instance(default_config()),
        Err(N200Error::ResourceLimitExceeded)
    );

    assert_eq!(manager.instance_count(), 215);
        }

use std::thread;

use n200_virtual_engine::{
    N200Error, N200InstanceManager, ProcessorConfig, ProcessorStatus,
};

#[test]
fn recovery_rejects_instance_while_shared_handles_exist() {
    let mut manager = N200InstanceManager::new(4).unwrap();
    let instance_id = manager
        .create_instance(ProcessorConfig::default())
        .unwrap();

    let handle = manager.instance_handle(instance_id).unwrap();
    let poison_handle = handle.clone();

    let worker = thread::spawn(move || {
        let _guard = poison_handle.lock().unwrap();
        panic!("intentional panic to poison instance mutex");
    });

    assert!(worker.join().is_err());

    assert!(matches!(
        manager.recover_instance(instance_id),
        Err(N200Error::ExecutionFailure(_))
    ));

    drop(handle);

    manager.recover_instance(instance_id).unwrap();

    assert_eq!(manager.instance_count(), 1);
    assert_eq!(
        manager.instance(instance_id).unwrap().execution_state().status(),
        ProcessorStatus::Ready
    );
}

#[test]
fn recovery_resets_processor_state_and_operation_counter() {
    let mut manager = N200InstanceManager::new(4).unwrap();
    let instance_id = manager
        .create_instance(ProcessorConfig::default())
        .unwrap();

    manager.instance_mut(instance_id).unwrap().start().unwrap();
    manager
        .instance_mut(instance_id)
        .unwrap()
        .execute_add_i16(10, 5)
        .unwrap();

    let handle = manager.instance_handle(instance_id).unwrap();

    let poison_handle = handle.clone();

    let worker = thread::spawn(move || {
        let _guard = poison_handle.lock().unwrap();
        panic!("intentional panic to poison instance mutex");
    });

    assert!(worker.join().is_err());

    drop(handle);

    manager.recover_instance(instance_id).unwrap();

    let processor = manager.instance(instance_id).unwrap();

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
fn recovery_preserves_instance_identifier() {
    let mut manager = N200InstanceManager::new(4).unwrap();
    let instance_id = manager
        .create_instance(ProcessorConfig::default())
        .unwrap();

    let handle = manager.instance_handle(instance_id).unwrap();
    let poison_handle = handle.clone();

    let worker = thread::spawn(move || {
        let _guard = poison_handle.lock().unwrap();
        panic!("intentional panic to poison instance mutex");
    });

    assert!(worker.join().is_err());

    drop(handle);

    manager.recover_instance(instance_id).unwrap();

    assert_eq!(
        manager.instance_ids().collect::<Vec<u64>>(),
        vec![instance_id]
    );

    assert!(manager.instance(instance_id).is_ok());
}

#[test]
fn recovery_rejects_healthy_instance_without_damaging_it() {
    let mut manager = N200InstanceManager::new(4).unwrap();
    let instance_id = manager
        .create_instance(ProcessorConfig::default())
        .unwrap();

    assert!(matches!(
        manager.recover_instance(instance_id),
        Err(N200Error::ExecutionFailure(_))
    ));

    assert_eq!(
        manager.instance(instance_id).unwrap().execution_state().status(),
        ProcessorStatus::Ready
    );
}

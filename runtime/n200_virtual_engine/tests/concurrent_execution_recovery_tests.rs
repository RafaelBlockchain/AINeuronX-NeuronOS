use std::thread;

use n200_virtual_engine::{
    N200ConcurrentExecutionScheduler, N200Error, N200InstanceManager, N200Operation,
    N200OperationResult, ProcessorConfig,
};

fn add_operation(lhs: i16, rhs: i16) -> N200Operation {
    N200Operation::AddI16 { lhs, rhs }
}

#[test]
fn poisoned_instance_does_not_stop_other_workers_and_can_be_recovered() {
    let mut manager = N200InstanceManager::new(4).unwrap();

    let poisoned_instance = manager
        .create_instance(ProcessorConfig::default())
        .unwrap();

    let healthy_instance = manager
        .create_instance(ProcessorConfig::default())
        .unwrap();

    manager
        .instance_mut(poisoned_instance)
        .unwrap()
        .start()
        .unwrap();

    manager
        .instance_mut(healthy_instance)
        .unwrap()
        .start()
        .unwrap();

    // Poison the first instance using a real thread panic.
    let handle = manager.instance_handle(poisoned_instance).unwrap();
    let poison_handle = handle.clone();

    let poison_thread = thread::spawn(move || {
        let _guard = poison_handle.lock().unwrap();
        panic!("intentional instance panic");
    });

    assert!(poison_thread.join().is_err());
    drop(handle);

    let mut scheduler = N200ConcurrentExecutionScheduler::new(2, 8).unwrap();

    let poisoned_task = scheduler
        .enqueue(
            &manager,
            poisoned_instance,
            add_operation(1, 2),
        )
        .unwrap();

    let healthy_task = scheduler
        .enqueue(
            &manager,
            healthy_instance,
            add_operation(10, 5),
        )
        .unwrap();

    let first = scheduler.wait_next_result().unwrap();
    let second = scheduler.wait_next_result().unwrap();

    let results = [first, second];

    let poisoned_result = results
        .iter()
        .find(|result| result.task_id == poisoned_task)
        .unwrap();

    let healthy_result = results
        .iter()
        .find(|result| result.task_id == healthy_task)
        .unwrap();

    assert_eq!(poisoned_result.instance_id, poisoned_instance);
    assert!(matches!(
        poisoned_result.outcome,
        Err(N200Error::ExecutionFailure(_))
    ));

    assert_eq!(healthy_result.instance_id, healthy_instance);
    assert_eq!(
        healthy_result.outcome,
        Ok(N200OperationResult::ScalarI16(15))
    );

    // Join workers so all task-held instance handles are released.
    scheduler.shutdown();

    // Recover the poisoned instance without changing its identifier.
    manager.recover_instance(poisoned_instance).unwrap();

    assert!(manager.instance(poisoned_instance).is_ok());

    // A new scheduler can execute work on the recovered instance.
    let mut recovered_scheduler =
        N200ConcurrentExecutionScheduler::new(2, 8).unwrap();

    let recovered_task = recovered_scheduler
        .enqueue(
            &manager,
            poisoned_instance,
            add_operation(20, 22),
        )
        .unwrap();

    let recovered_result = recovered_scheduler.wait_next_result().unwrap();

    assert_eq!(recovered_result.task_id, recovered_task);
    assert_eq!(recovered_result.instance_id, poisoned_instance);
    assert_eq!(
        recovered_result.outcome,
        Ok(N200OperationResult::ScalarI16(42))
    );

    recovered_scheduler.shutdown();
  }

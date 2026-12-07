use n200_virtual_engine::{
    N200ConcurrentExecutionScheduler, N200Error, N200InstanceManager, N200Operation,
    N200OperationResult, ProcessorConfig,
};

fn create_running_manager(count: usize) -> (N200InstanceManager, Vec<u64>) {
    let mut manager = N200InstanceManager::new(count).unwrap();
    let mut ids = Vec::with_capacity(count);

    for _ in 0..count {
        let id = manager
            .create_instance(ProcessorConfig::default())
            .unwrap();

        manager.instance_mut(id).unwrap().start().unwrap();
        ids.push(id);
    }

    (manager, ids)
}

fn add_operation(lhs: i16, rhs: i16) -> N200Operation {
    N200Operation::AddI16 { lhs, rhs }
}

#[test]
fn concurrent_scheduler_executes_different_instances_independently() {
    let (manager, ids) = create_running_manager(2);
    let mut scheduler = N200ConcurrentExecutionScheduler::new(2, 8).unwrap();

    // Hold instance A's lock to simulate a busy processor.
    let handle_a = manager.instance_handle(ids[0]).unwrap();
    let guard_a = handle_a.lock().unwrap();

    let task_a = scheduler
        .enqueue(&manager, ids[0], add_operation(10, 5))
        .unwrap();

    let task_b = scheduler
        .enqueue(&manager, ids[1], add_operation(20, 7))
        .unwrap();

    // Instance B must finish while instance A remains locked.
    let result_b = scheduler.wait_next_result().unwrap();

    assert_eq!(result_b.task_id, task_b);
    assert_eq!(result_b.instance_id, ids[1]);
    assert_eq!(
        result_b.outcome,
        Ok(N200OperationResult::ScalarI16(27))
    );

    drop(guard_a);

    let result_a = scheduler.wait_next_result().unwrap();

    assert_eq!(result_a.task_id, task_a);
    assert_eq!(result_a.instance_id, ids[0]);
    assert_eq!(
        result_a.outcome,
        Ok(N200OperationResult::ScalarI16(15))
    );

    scheduler.shutdown();
}

#[test]
fn concurrent_scheduler_preserves_fifo_order_per_instance() {
    let (manager, ids) = create_running_manager(2);
    let mut scheduler = N200ConcurrentExecutionScheduler::new(2, 8).unwrap();

    let handle_a = manager.instance_handle(ids[0]).unwrap();
    let guard_a = handle_a.lock().unwrap();

    let first_task = scheduler
        .enqueue(&manager, ids[0], add_operation(1, 2))
        .unwrap();

    let second_task = scheduler
        .enqueue(&manager, ids[0], add_operation(10, 20))
        .unwrap();

    let independent_task = scheduler
        .enqueue(
            &manager,
            ids[1],
            N200Operation::MulI16 { lhs: 6, rhs: 7 },
        )
        .unwrap();

    // The independent instance must not be blocked by instance A.
    let independent_result = scheduler.wait_next_result().unwrap();

    assert_eq!(independent_result.task_id, independent_task);
    assert_eq!(
        independent_result.outcome,
        Ok(N200OperationResult::ScalarI16(42))
    );

    drop(guard_a);

    // Tasks belonging to instance A must complete in submission order.
    let first_result = scheduler.wait_next_result().unwrap();
    let second_result = scheduler.wait_next_result().unwrap();

    assert_eq!(first_result.task_id, first_task);
    assert_eq!(
        first_result.outcome,
        Ok(N200OperationResult::ScalarI16(3))
    );

    assert_eq!(second_result.task_id, second_task);
    assert_eq!(
        second_result.outcome,
        Ok(N200OperationResult::ScalarI16(30))
    );

    scheduler.shutdown();
}

#[test]
fn concurrent_scheduler_task_failure_does_not_stop_other_workers() {
    let mut manager = N200InstanceManager::new(2).unwrap();

    let failed_instance = manager
        .create_instance(ProcessorConfig::default())
        .unwrap();

    let healthy_instance = manager
        .create_instance(ProcessorConfig::default())
        .unwrap();

    manager
        .instance_mut(healthy_instance)
        .unwrap()
        .start()
        .unwrap();

    let mut scheduler = N200ConcurrentExecutionScheduler::new(2, 8).unwrap();

    let failed_task = scheduler
        .enqueue(&manager, failed_instance, add_operation(1, 2))
        .unwrap();

    let healthy_task = scheduler
        .enqueue(&manager, healthy_instance, add_operation(10, 5))
        .unwrap();

    let first = scheduler.wait_next_result().unwrap();
    let second = scheduler.wait_next_result().unwrap();

    let results = [first, second];

    let failed_result = results
        .iter()
        .find(|result| result.task_id == failed_task)
        .unwrap();

    let healthy_result = results
        .iter()
        .find(|result| result.task_id == healthy_task)
        .unwrap();

    assert_eq!(
        failed_result.outcome,
        Err(N200Error::InvalidExecutionState)
    );

    assert_eq!(
        healthy_result.outcome,
        Ok(N200OperationResult::ScalarI16(15))
    );

    scheduler.shutdown();
}

#[test]
fn concurrent_scheduler_rejects_invalid_resource_configuration() {
    assert!(matches!(
        N200ConcurrentExecutionScheduler::new(0, 8),
        Err(N200Error::InvalidConfiguration(_))
    ));

    assert!(matches!(
        N200ConcurrentExecutionScheduler::new(2, 0),
        Err(N200Error::InvalidConfiguration(_))
    ));
}

#[test]
fn concurrent_scheduler_shutdown_drains_accepted_tasks() {
    let (manager, ids) = create_running_manager(1);
    let mut scheduler = N200ConcurrentExecutionScheduler::new(2, 8).unwrap();

    let first_task = scheduler
        .enqueue(&manager, ids[0], add_operation(2, 3))
        .unwrap();

    let second_task = scheduler
        .enqueue(&manager, ids[0], add_operation(4, 5))
        .unwrap();

    // Shutdown must finish accepted work before returning.
    scheduler.shutdown();

    let first_result = scheduler.wait_next_result().unwrap();
    let second_result = scheduler.wait_next_result().unwrap();

    assert_eq!(first_result.task_id, first_task);
    assert_eq!(
        first_result.outcome,
        Ok(N200OperationResult::ScalarI16(5))
    );

    assert_eq!(second_result.task_id, second_task);
    assert_eq!(
        second_result.outcome,
        Ok(N200OperationResult::ScalarI16(9))
    );

    assert!(scheduler.wait_next_result().is_none());

    assert_eq!(
        scheduler.enqueue(&manager, ids[0], add_operation(1, 1)),
        Err(N200Error::InvalidExecutionState)
    );
}

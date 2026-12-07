use n200_virtual_engine::{
    N200Error, N200ExecutionScheduler, N200InstanceManager, N200Operation,
    N200OperationResult, ProcessorConfig,
};

fn create_running_manager(
    instance_count: usize,
) -> (N200InstanceManager, Vec<u64>) {
    let mut manager =
        N200InstanceManager::new(instance_count.max(1)).unwrap();

    let mut instance_ids = Vec::new();

    for _ in 0..instance_count {
        let instance_id = manager
            .create_instance(ProcessorConfig::default())
            .unwrap();

        manager
            .instance_mut(instance_id)
            .unwrap()
            .start()
            .unwrap();

        instance_ids.push(instance_id);
    }

    (manager, instance_ids)
}

#[test]
fn scheduler_processes_multiple_instances_in_fifo_order() {
    let (mut manager, ids) = create_running_manager(3);
    let mut scheduler = N200ExecutionScheduler::default();

    let task_ids = [
        scheduler
            .enqueue(
                &manager,
                ids[0],
                N200Operation::AddI16 { lhs: 10, rhs: 5 },
            )
            .unwrap(),
        scheduler
            .enqueue(
                &manager,
                ids[1],
                N200Operation::MulI16 { lhs: 6, rhs: 7 },
            )
            .unwrap(),
        scheduler
            .enqueue(
                &manager,
                ids[2],
                N200Operation::SubI16 { lhs: 100, rhs: 40 },
            )
            .unwrap(),
    ];

    for expected_task_id in task_ids {
        let result = scheduler.execute_next(&mut manager).unwrap();
        assert_eq!(result.task_id, expected_task_id);
        assert!(result.outcome.is_ok());
    }

    assert!(scheduler.is_empty());
}

#[test]
fn scheduler_preserves_instance_operation_counters() {
    let (mut manager, ids) = create_running_manager(2);
    let mut scheduler = N200ExecutionScheduler::default();

    for _ in 0..5 {
        scheduler
            .enqueue(
                &manager,
                ids[0],
                N200Operation::AddI16 { lhs: 1, rhs: 2 },
            )
            .unwrap();
    }

    scheduler
        .enqueue(
            &manager,
            ids[1],
            N200Operation::MulI16 { lhs: 3, rhs: 4 },
        )
        .unwrap();

    while scheduler.execute_next(&mut manager).is_some() {}

    assert_eq!(
        manager
            .instance(ids[0])
            .unwrap()
            .execution_state()
            .operation_count(),
        5
    );

    assert_eq!(
        manager
            .instance(ids[1])
            .unwrap()
            .execution_state()
            .operation_count(),
        1
    );
}

#[test]
fn scheduler_returns_empty_when_no_tasks_are_pending() {
    let (mut manager, _) = create_running_manager(1);
    let mut scheduler = N200ExecutionScheduler::default();

    assert!(scheduler.execute_next(&mut manager).is_none());
}

#[test]
fn scheduler_does_not_accept_tasks_for_missing_instances() {
    let manager = N200InstanceManager::default();
    let mut scheduler = N200ExecutionScheduler::default();

    let result = scheduler.enqueue(
        &manager,
        500,
        N200Operation::AddI16 { lhs: 1, rhs: 2 },
    );

    assert_eq!(result, Err(N200Error::InstanceNotFound(500)));
}

#[test]
fn scheduler_returns_correct_mac_result() {
    let (mut manager, ids) = create_running_manager(1);
    let mut scheduler = N200ExecutionScheduler::default();

    scheduler
        .enqueue(
            &manager,
            ids[0],
            N200Operation::MacI16 {
                accumulator: 5,
                lhs: 10,
                rhs: 20,
            },
        )
        .unwrap();

    let result = scheduler.execute_next(&mut manager).unwrap();

    assert_eq!(
        result.outcome,
        Ok(N200OperationResult::ScalarI32(205))
    );
}

#[test]
fn scheduler_reports_vector_mac_results() {
    let (mut manager, ids) = create_running_manager(1);
    let mut scheduler = N200ExecutionScheduler::default();

    scheduler
        .enqueue(
            &manager,
            ids[0],
            N200Operation::VectorMacI16 {
                accumulator: [1, 2, 3, 4],
                lhs: [2, 3, 4, 5],
                rhs: [10, 20, 30, 40],
            },
        )
        .unwrap();

    let result = scheduler.execute_next(&mut manager).unwrap();

    assert_eq!(
        result.outcome,
        Ok(N200OperationResult::VectorI32([
            21, 62, 123, 204
        ]))
    );
}

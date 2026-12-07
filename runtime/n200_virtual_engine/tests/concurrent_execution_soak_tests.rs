use n200_virtual_engine::{
    N200ConcurrentExecutionScheduler, N200InstanceManager, N200Operation, N200OperationResult,
    ProcessorConfig,
};
use std::collections::{BTreeMap, BTreeSet};

const SOAK_INSTANCE_COUNT: usize = 215;
const SOAK_WORKER_COUNT: usize = 8;
const SOAK_ROUND_COUNT: usize = 12;
const OPERATIONS_PER_INSTANCE_PER_ROUND: usize = 16;

#[test]
fn concurrent_execution_soak_preserves_results_across_repeated_rounds() {
    let mut manager = N200InstanceManager::new(SOAK_INSTANCE_COUNT).unwrap();
    let mut instance_ids = Vec::with_capacity(SOAK_INSTANCE_COUNT);

    for _ in 0..SOAK_INSTANCE_COUNT {
        let instance_id = manager.create_instance(ProcessorConfig::default()).unwrap();
        instance_ids.push(instance_id);

        let mut processor = manager.instance_mut(instance_id).unwrap();
        processor.start().unwrap();
    }

    let total_expected_operations =
        SOAK_INSTANCE_COUNT * SOAK_ROUND_COUNT * OPERATIONS_PER_INSTANCE_PER_ROUND;

    assert_eq!(total_expected_operations, 41_280);

    let mut scheduler =
        N200ConcurrentExecutionScheduler::new(SOAK_WORKER_COUNT, total_expected_operations)
            .unwrap();

    let mut last_task_per_instance = BTreeMap::new();
    let mut all_task_ids = BTreeSet::new();
    let mut completed_per_instance = BTreeMap::new();

    for round in 0..SOAK_ROUND_COUNT {
        let mut expected_results = BTreeMap::new();

        for instance_id in &instance_ids {
            for operation_index in 0..OPERATIONS_PER_INSTANCE_PER_ROUND {
                let lhs = (round * 10 + operation_index) as i16;
                let rhs = (operation_index + 1) as i16;

                let (operation, expected_outcome) = if operation_index % 2 == 0 {
                    (
                        N200Operation::AddI16 { lhs, rhs },
                        N200OperationResult::ScalarI16(lhs.wrapping_add(rhs)),
                    )
                } else {
                    (
                        N200Operation::VectorAddI16 {
                            lhs: [lhs; 4],
                            rhs: [rhs; 4],
                        },
                        N200OperationResult::VectorI16([lhs.wrapping_add(rhs); 4]),
                    )
                };

                let task_id = scheduler
                    .enqueue(&manager, *instance_id, operation)
                    .unwrap();

                assert!(
                    all_task_ids.insert(task_id),
                    "task identifiers must remain unique across all rounds"
                );

                assert!(
                    expected_results
                        .insert(task_id, (*instance_id, expected_outcome))
                        .is_none(),
                    "a task identifier must not be submitted twice"
                );
            }
        }

        let expected_round_operations = SOAK_INSTANCE_COUNT * OPERATIONS_PER_INSTANCE_PER_ROUND;

        assert_eq!(expected_results.len(), expected_round_operations);

        while !expected_results.is_empty() {
            let result = scheduler
                .wait_next_result()
                .expect("workers must remain available during soak execution");

            let (expected_instance_id, expected_outcome) = expected_results
                .remove(&result.task_id)
                .expect("every result must match a submitted task");

            assert_eq!(result.instance_id, expected_instance_id);
            assert_eq!(result.outcome, Ok(expected_outcome));

            if let Some(previous_task_id) = last_task_per_instance.get(&result.instance_id) {
                assert!(
                    result.task_id > *previous_task_id,
                    "tasks for the same instance must preserve FIFO order"
                );
            }

            last_task_per_instance.insert(result.instance_id, result.task_id);

            let completed_count = completed_per_instance
                .entry(result.instance_id)
                .or_insert(0usize);

            *completed_count += 1;
        }

        assert_eq!(
            scheduler.pending_task_count(),
            0,
            "the pending queue must be drained after each round"
        );

        assert_eq!(
            scheduler.worker_count(),
            SOAK_WORKER_COUNT,
            "the configured worker pool must remain available"
        );

        assert_eq!(completed_per_instance.len(), SOAK_INSTANCE_COUNT);

        for instance_id in &instance_ids {
            let completed_count = completed_per_instance.get(instance_id).unwrap();

            let expected_instance_operations = (round + 1) * OPERATIONS_PER_INSTANCE_PER_ROUND;

            assert_eq!(*completed_count, expected_instance_operations);
        }
    }

    assert_eq!(all_task_ids.len(), total_expected_operations);

    let mut total_completed = 0usize;

    for instance_id in &instance_ids {
        let expected_instance_operations =
            SOAK_ROUND_COUNT * OPERATIONS_PER_INSTANCE_PER_ROUND;

        assert_eq!(
            completed_per_instance.get(instance_id),
            Some(&expected_instance_operations)
        );

        let processor = manager.instance(*instance_id).unwrap();

        assert_eq!(
            processor.execution_state().completed_operations(),
            expected_instance_operations as u64
        );

        total_completed += completed_per_instance[instance_id];
    }

    assert_eq!(total_completed, total_expected_operations);

    scheduler.shutdown();

    assert_eq!(scheduler.pending_task_count(), 0);
    assert!(scheduler.try_next_result().is_none());
}
            

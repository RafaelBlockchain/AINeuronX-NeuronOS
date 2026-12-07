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

    let total_expected_operations = SOAK_INSTANCE_COUNT
        * SOAK_ROUND_COUNT
        * OPERATIONS_PER_INSTANCE_PER_ROUND;

    assert_eq!(total_expected_operations, 41_280);

    let scheduler =
        N200ConcurrentExecutionScheduler::new(SOAK_WORKER_COUNT, total_expected_operations)
            .unwrap();

    let mut expected_results = BTreeMap::new();
    let mut last_task_per_instance = BTreeMap::new();
    let mut all_task_ids = BTreeSet::new();

    for round in 0..SOAK_ROUND_COUNT {
        for instance_id in &instance_ids {
            for operation_index in 0..OPERATIONS_PER_INSTANCE_PER_ROUND {
                let lhs = (round * 10 + operation_index) as i16;
                let rhs = (operation_index + 1) as i16;

                let operation = if operation_index % 2 == 0 {
                    let expected = lhs.wrapping_add(rhs);

                    expected_results.insert(
                        (round, *instance_id, operation_index),
                        N200OperationResult::ScalarI16(expected),
                    );

                    N200Operation::AddI16 { lhs, rhs }
                } else {
                    let lhs_vector = [lhs; 4];
                    let rhs_vector = [rhs; 4];

                    let expected = [
                        lhs.wrapping_add(rhs);
                        4
                    ];

                    expected_results.insert(
                        (round, *instance_id, operation_index),
                        N200OperationResult::VectorI16(expected),
                    );

                    N200Operation::VectorAddI16 {
                        lhs: lhs_vector,
                        rhs: rhs_vector,
                    }
                };

                let task_id = scheduler
                    .enqueue(&manager, *instance_id, operation)
                    .unwrap();

                assert!(all_task_ids.insert(task_id));

                last_task_per_instance.insert(*instance_id, task_id);
            }
        }

        let expected_round_operations = SOAK_INSTANCE_COUNT * OPERATIONS_PER_INSTANCE_PER_ROUND;

        let mut round_results = Vec::with_capacity(expected_round_operations);

        while round_results.len() < expected_round_operations {
            let result = scheduler.wait_next_result().unwrap();
            round_results.push(result);
        }

        let mut round_counts = BTreeMap::new();

        for result in round_results {
            assert!(all_task_ids.contains(&result.task_id));

            let instance_id = result.instance_id;

            let previous_round_count = round_counts.entry(instance_id).or_insert(0);
            *previous_round_count += 1;

            if let Some(previous_task_id) = last_task_per_instance.get(&result.instance_id) {
                assert!(result.task_id <= *previous_task_id);
            }

            let expected_operation = expected_results
                .iter()
                .find(|((result_round, result_instance, _), _)| {
                    *result_round == round && *result_instance == instance_id
                });

            assert!(expected_operation.is_some());
        }

        assert_eq!(round_counts.len(), SOAK_INSTANCE_COUNT);

        for count in round_counts.values() {
            assert_eq!(*count, OPERATIONS_PER_INSTANCE_PER_ROUND);
        }

        assert_eq!(scheduler.worker_count(), SOAK_WORKER_COUNT);
        assert_eq!(scheduler.pending_task_count(), 0);
    }

    scheduler.shutdown();

    assert_eq!(scheduler.pending_task_count(), 0);

    for instance_id in &instance_ids {
        let processor = manager.instance(*instance_id).unwrap();

        let expected_instance_operations = SOAK_ROUND_COUNT * OPERATIONS_PER_INSTANCE_PER_ROUND;

        assert_eq!(
            processor.completed_operations(),
            expected_instance_operations as u64
        );
    }
}

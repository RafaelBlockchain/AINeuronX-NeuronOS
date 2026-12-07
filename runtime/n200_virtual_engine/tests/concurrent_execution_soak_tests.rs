use std::collections::{BTreeMap, BTreeSet};

use n200_virtual_engine::{
    N200ConcurrentExecutionScheduler, N200InstanceManager, N200Operation,
    N200OperationResult, ProcessorConfig,
};

const SOAK_INSTANCE_COUNT: usize = 215;
const SOAK_ROUND_COUNT: usize = 12;
const OPERATIONS_PER_INSTANCE_PER_ROUND: usize = 16;
const SOAK_WORKER_COUNT: usize = 8;
const MAX_PENDING_TASKS: usize = 4096;

fn create_running_manager(count: usize) -> (N200InstanceManager, Vec<u64>) {
    let mut manager = N200InstanceManager::new(count).unwrap();
    let mut instance_ids = Vec::with_capacity(count);

    for _ in 0..count {
        let instance_id = manager.create_instance(ProcessorConfig::default()).unwrap();

        manager.instance_mut(instance_id).unwrap().start().unwrap();
        instance_ids.push(instance_id);
    }

    (manager, instance_ids)
}

#[test]
fn soak_scheduler_processes_41280_operations_across_12_rounds() {
    let (manager, instance_ids) = create_running_manager(SOAK_INSTANCE_COUNT);

    let mut scheduler =
        N200ConcurrentExecutionScheduler::new(SOAK_WORKER_COUNT, MAX_PENDING_TASKS).unwrap();

    let mut completed_per_instance = vec![0usize; SOAK_INSTANCE_COUNT];
    let mut last_task_per_instance = BTreeMap::new();
    let mut all_task_ids = BTreeSet::new();

    let total_expected_operations =
        SOAK_INSTANCE_COUNT * SOAK_ROUND_COUNT * OPERATIONS_PER_INSTANCE_PER_ROUND;

    for round in 0..SOAK_ROUND_COUNT {
        let mut expected_results = BTreeMap::new();

        for (instance_index, instance_id) in instance_ids.iter().enumerate() {
            let instance_value = (instance_index % 100) as i16;

            for operation_index in 0..OPERATIONS_PER_INSTANCE_PER_ROUND {
                let lhs = ((round * 17 + operation_index) % 100) as i16;
                let rhs = instance_value;

                let (operation, expected_result) = if operation_index % 2 == 0 {
                    (
                        N200Operation::AddI16 { lhs, rhs },
                        N200OperationResult::ScalarI16(lhs + rhs),
                    )
                } else {
                    (
                        N200Operation::VectorAddI16 {
                            lhs: [lhs; 4],
                            rhs: [rhs; 4],
                        },
                        N200OperationResult::VectorI16([lhs + rhs; 4]),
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
                        .insert(task_id, (*instance_id, expected_result))
                        .is_none(),
                    "a task identifier must not be submitted twice"
                );
            }
        }

        let expected_round_operations =
            SOAK_INSTANCE_COUNT * OPERATIONS_PER_INSTANCE_PER_ROUND;

        assert_eq!(expected_results.len(), expected_round_operations);

        // Collect this round before submitting the next one.
        // The worker pool remains alive throughout all rounds.
        for _ in 0..expected_round_operations {
            let result = scheduler
                .wait_next_result()
                .expect("workers must remain available during soak execution");

            let (expected_instance_id, expected_outcome) = expected_results
                .remove(&result.task_id)
                .expect("every result must match a submitted task");

            assert_eq!(result.instance_id, expected_instance_id);
            assert_eq!(result.outcome, Ok(expected_outcome));

            let instance_index = instance_ids
                .iter()
                .position(|id| *id == result.instance_id)
                .expect("result must reference a known instance");

            completed_per_instance[instance_index] += 1;

            if let Some(previous_task_id) =
                last_task_per_instance.get(&result.instance_id)
            {
                assert!(
                    result.task_id > *previous_task_id,
                    "tasks for the same instance must preserve FIFO order"
                );
            }

            last_task_per_instance.insert(result.instance_id, result.task_id);
        }

        assert!(
            expected_results.is_empty(),
            "every task submitted in the round must complete"
        );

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
    }

    assert_eq!(all_task_ids.len(), total_expected_operations);

    let mut total_completed = 0usize;

    for (instance_index, instance_id) in instance_ids.iter().enumerate() {
        let expected_instance_operations =
            SOAK_ROUND_COUNT * OPERATIONS_PER_INSTANCE_PER_ROUND;

        assert_eq!(
            completed_per_instance[instance_index],
            expected_instance_operations
        );

        let processor = manager.instance(*instance_id).unwrap();

        assert_eq!(
            processor.execution_state().completed_operations(),
            expected_instance_operations as u64
        );

        total_completed += completed_per_instance[instance_index];
    }

    assert_eq!(total_completed, total_expected_operations);

    // The scheduler must still shut down cleanly after sustained operation.
    scheduler.shutdown();

    assert_eq!(scheduler.pending_task_count(), 0);
    assert!(scheduler.try_next_result().is_none());
}

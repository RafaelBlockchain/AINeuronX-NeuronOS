use std::collections::BTreeMap;

use n200_virtual_engine::{
    N200ConcurrentExecutionScheduler, N200InstanceManager, N200Operation,
    N200OperationResult, ProcessorConfig,
};

const STRESS_INSTANCE_COUNT: usize = 215;
const OPERATIONS_PER_INSTANCE: usize = 32;
const STRESS_WORKER_COUNT: usize = 8;

fn create_running_manager(count: usize) -> (N200InstanceManager, Vec<u64>) {
    let mut manager = N200InstanceManager::new(count).unwrap();
    let mut instance_ids = Vec::with_capacity(count);

    for _ in 0..count {
        let instance_id = manager
            .create_instance(ProcessorConfig::default())
            .unwrap();

        manager.instance_mut(instance_id).unwrap().start().unwrap();
        instance_ids.push(instance_id);
    }

    (manager, instance_ids)
}

#[test]
fn stress_executes_6880_operations_across_215_instances() {
    let (manager, instance_ids) = create_running_manager(STRESS_INSTANCE_COUNT);

    let total_operations = STRESS_INSTANCE_COUNT * OPERATIONS_PER_INSTANCE;

    let mut scheduler =
        N200ConcurrentExecutionScheduler::new(STRESS_WORKER_COUNT, total_operations)
            .unwrap();

    let mut expected_results = BTreeMap::new();

    for (instance_index, instance_id) in instance_ids.iter().enumerate() {
        let instance_value = instance_index as i16;

        for operation_index in 0..OPERATIONS_PER_INSTANCE {
            let lhs = operation_index as i16;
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

            expected_results.insert(
                task_id,
                (*instance_id, expected_result),
            );
        }
    }

    assert_eq!(expected_results.len(), total_operations);
    assert_eq!(scheduler.worker_count(), STRESS_WORKER_COUNT);
    assert_eq!(scheduler.max_pending_tasks(), total_operations);

    // Shutdown must drain every accepted task and join all workers.
    scheduler.shutdown();

    let mut completed_tasks = 0usize;
    let mut completed_per_instance = vec![0usize; STRESS_INSTANCE_COUNT];

    while let Some(result) = scheduler.try_next_result() {
        let (expected_instance_id, expected_outcome) = expected_results
            .remove(&result.task_id)
            .expect("every completed task must have a unique submitted task ID");

        assert_eq!(result.instance_id, expected_instance_id);
        assert_eq!(result.outcome, Ok(expected_outcome));

        let instance_index = instance_ids
            .iter()
            .position(|id| *id == result.instance_id)
            .expect("completed task must reference a known instance");

        completed_per_instance[instance_index] += 1;
        completed_tasks += 1;
    }

    assert_eq!(completed_tasks, total_operations);
    assert!(expected_results.is_empty());

    for completed_count in completed_per_instance {
        assert_eq!(completed_count, OPERATIONS_PER_INSTANCE);
    }

    // Every processor must account for all its successful operations.
    for instance_id in &instance_ids {
        let processor = manager.instance(*instance_id).unwrap();

        assert_eq!(
            processor.execution_state().completed_operations(),
            OPERATIONS_PER_INSTANCE as u64
        );
    }

    assert!(scheduler.try_next_result().is_none());
}

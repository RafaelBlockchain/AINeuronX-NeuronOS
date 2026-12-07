use std::collections::BTreeMap;
use std::thread;
use std::time::{Duration, Instant};

use n200_virtual_engine::{
    N200ConcurrentExecutionScheduler, N200Error, N200InstanceManager, N200Operation,
    N200OperationResult, ProcessorConfig,
};

const PRODUCER_COUNT: usize = 4;
const OPERATIONS_PER_PRODUCER: usize = 250;
const BURST_INSTANCE_COUNT: usize = 16;
const BURST_WORKER_COUNT: usize = 8;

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
fn pressure_scheduler_rejects_tasks_when_pending_queue_is_full() {
    let (manager, instance_ids) = create_running_manager(1);
    let instance_id = instance_ids[0];

    let mut scheduler = N200ConcurrentExecutionScheduler::new(1, 2).unwrap();

    // Hold the instance lock so the worker cannot finish its active task.
    let instance_handle = manager.instance_handle(instance_id).unwrap();
    let instance_guard = instance_handle.lock().unwrap();

    let first_task = scheduler
        .enqueue(
            &manager,
            instance_id,
            N200Operation::AddI16 { lhs: 1, rhs: 2 },
        )
        .unwrap();

    // Wait until the worker has claimed the first task.
    let deadline = Instant::now() + Duration::from_secs(5);

    while scheduler.pending_task_count() != 0 && Instant::now() < deadline {
        thread::yield_now();
    }

    assert_eq!(
        scheduler.pending_task_count(),
        0,
        "worker did not claim the first task"
    );

    // The active task is blocked by the held instance lock.
    // The two remaining queue slots must now be available.
    let second_task = scheduler
        .enqueue(
            &manager,
            instance_id,
            N200Operation::AddI16 { lhs: 10, rhs: 20 },
        )
        .unwrap();

    let third_task = scheduler
        .enqueue(
            &manager,
            instance_id,
            N200Operation::AddI16 { lhs: 100, rhs: 200 },
        )
        .unwrap();

    assert_eq!(scheduler.pending_task_count(), 2);

    // A fourth task must be rejected while the pending queue is full.
    assert_eq!(
        scheduler.enqueue(
            &manager,
            instance_id,
            N200Operation::AddI16 { lhs: 7, rhs: 8 },
        ),
        Err(N200Error::ResourceLimitExceeded)
    );

    assert_eq!(scheduler.pending_task_count(), 2);

    // Releasing the lock allows all accepted tasks to complete.
    drop(instance_guard);
    scheduler.shutdown();

    let results: Vec<_> = std::iter::from_fn(|| scheduler.try_next_result()).collect();

    assert_eq!(results.len(), 3);

    assert_eq!(results[0].task_id, first_task);
    assert_eq!(
        results[0].outcome,
        Ok(N200OperationResult::ScalarI16(3))
    );

    assert_eq!(results[1].task_id, second_task);
    assert_eq!(
        results[1].outcome,
        Ok(N200OperationResult::ScalarI16(30))
    );

    assert_eq!(results[2].task_id, third_task);
    assert_eq!(
        results[2].outcome,
        Ok(N200OperationResult::ScalarI16(300))
    );

    assert_eq!(scheduler.pending_task_count(), 0);
    assert!(scheduler.try_next_result().is_none());
}

#[test]
fn pressure_scheduler_handles_simultaneous_producer_bursts() {
    let (manager, instance_ids) = create_running_manager(BURST_INSTANCE_COUNT);

    let total_operations = PRODUCER_COUNT * OPERATIONS_PER_PRODUCER;

    let scheduler =
        N200ConcurrentExecutionScheduler::new(BURST_WORKER_COUNT, total_operations).unwrap();

    // Multiple producer threads submit tasks through the same scheduler.
    let submissions = thread::scope(|scope| {
        let handles: Vec<_> = (0..PRODUCER_COUNT)
            .map(|producer_index| {
                let scheduler_ref = &scheduler;
                let manager_ref = &manager;
                let instance_ids_ref = &instance_ids;

                scope.spawn(move || {
                    let mut producer_submissions =
                        Vec::with_capacity(OPERATIONS_PER_PRODUCER);

                    for operation_index in 0..OPERATIONS_PER_PRODUCER {
                        let instance_index =
                            (producer_index + operation_index) % instance_ids_ref.len();

                        let instance_id = instance_ids_ref[instance_index];
                        let lhs = (operation_index % 100) as i16;
                        let rhs = producer_index as i16;

                        let task_id = scheduler_ref
                            .enqueue(
                                manager_ref,
                                instance_id,
                                N200Operation::AddI16 { lhs, rhs },
                            )
                            .unwrap();

                        producer_submissions.push((
                            task_id,
                            instance_id,
                            N200OperationResult::ScalarI16(lhs + rhs),
                        ));
                    }

                    producer_submissions
                })
            })
            .collect();

        handles
            .into_iter()
            .map(|handle| handle.join().unwrap())
            .collect::<Vec<_>>()
    });

    let mut expected_results = BTreeMap::new();

    for producer_submissions in submissions {
        for (task_id, instance_id, expected_result) in producer_submissions {
            assert!(
                expected_results
                    .insert(task_id, (instance_id, expected_result))
                    .is_none(),
                "task identifiers must be unique"
            );
        }
    }

    assert_eq!(expected_results.len(), total_operations);
    assert_eq!(scheduler.worker_count(), BURST_WORKER_COUNT);

    // Drain all accepted tasks and join the workers.
    let mut scheduler = scheduler;
    scheduler.shutdown();

    let mut completed_per_instance = BTreeMap::new();
    let mut last_task_per_instance = BTreeMap::new();
    let mut completed_tasks = 0usize;

    while let Some(result) = scheduler.try_next_result() {
        let (expected_instance_id, expected_outcome) = expected_results
            .remove(&result.task_id)
            .expect("every completed task must have a submitted task ID");

        assert_eq!(result.instance_id, expected_instance_id);
        assert_eq!(result.outcome, Ok(expected_outcome));

        if let Some(previous_task_id) = last_task_per_instance.get(&result.instance_id) {
            assert!(
                result.task_id > *previous_task_id,
                "tasks for the same instance must preserve submission order"
            );
        }

        last_task_per_instance.insert(result.instance_id, result.task_id);

        *completed_per_instance
            .entry(result.instance_id)
            .or_insert(0usize) += 1;

        completed_tasks += 1;
    }

    assert_eq!(completed_tasks, total_operations);
    assert!(expected_results.is_empty());

    for instance_id in &instance_ids {
        let completed_count = completed_per_instance
            .get(instance_id)
            .copied()
            .unwrap_or(0);

        assert!(completed_count > 0);

        let processor = manager.instance(*instance_id).unwrap();

        assert_eq!(
            processor.execution_state().completed_operations(),
            completed_count as u64
        );
    }

    assert!(scheduler.try_next_result().is_none());
}
                  

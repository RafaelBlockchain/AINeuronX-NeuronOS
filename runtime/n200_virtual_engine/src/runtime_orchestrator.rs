use std::path::Path;

use crate::{
    ExecutionMode, HostProfile, N200ConcurrentExecutionScheduler, N200Error, N200InstanceId,
    N200InstanceManager, N200Operation, N200ResourceManager, N200Result, N200ScheduledTaskResult,
    N200TaskId, PersistentConfig, ProcessorConfig, ProcessorStatus,
};

/// Coordinates initialization, lifecycle management, and functional execution
/// of N200 Virtual instances.
///
/// This orchestrator currently supports Functional mode only.
/// Cycle-aware simulation, scalable virtual execution, licensing, and
/// deployment remain separate implementation stages.
pub struct N200RuntimeOrchestrator {
    host: HostProfile,
    resources: N200ResourceManager,
    persistent_config: PersistentConfig,
    instances: N200InstanceManager,
    scheduler: N200ConcurrentExecutionScheduler,
    shutdown: bool,
}

impl std::fmt::Debug for N200RuntimeOrchestrator {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("N200RuntimeOrchestrator")
            .field("host", &self.host)
            .field("resources", &self.resources)
            .field("instance_count", &self.instances.instance_count())
            .field("worker_count", &self.scheduler.worker_count())
            .field("pending_task_count", &self.scheduler.pending_task_count())
            .field("shutdown", &self.shutdown)
            .finish()
    }
}

impl N200RuntimeOrchestrator {
    /// Initializes the runtime using the supplied persistent configuration.
    ///
    /// A missing configuration file is initialized with defaults and saved.
    /// Existing invalid configuration files are rejected rather than
    /// overwritten.
    pub fn initialize<P: AsRef<Path>>(config_path: P) -> N200Result<Self> {
        let config_path = config_path.as_ref();
        let config_was_missing = !config_path.exists();

        let persistent_config = PersistentConfig::load_or_default(config_path)?;
        let processor_config = persistent_config.config();

        if processor_config.execution_mode != ExecutionMode::Functional {
            return Err(N200Error::InvalidConfiguration(
                "N200 Runtime Orchestrator currently supports Functional mode only".into(),
            ));
        }

        processor_config.validate()?;

        let host = HostProfile::detect()?;
        let resources = N200ResourceManager::from_host(host.clone())?;
        let limits = resources.limits();

        resources.validate_workers(limits.max_workers)?;
        resources.validate_instances(limits.max_instances)?;
        resources.validate_pending_tasks(limits.max_pending_tasks)?;

        let instances = N200InstanceManager::new(limits.max_instances)?;

        let scheduler =
            N200ConcurrentExecutionScheduler::new(limits.max_workers, limits.max_pending_tasks)?;

        if config_was_missing {
            persistent_config.save(config_path)?;
        }

        Ok(Self {
            host,
            resources,
            persistent_config,
            instances,
            scheduler,
            shutdown: false,
        })
    }

    /// Returns the detected host profile.
    pub fn host(&self) -> &HostProfile {
        &self.host
    }

    /// Returns the host-derived resource policy.
    pub fn resources(&self) -> &N200ResourceManager {
        &self.resources
    }

    /// Returns the active processor configuration.
    pub fn config(&self) -> &ProcessorConfig {
        self.persistent_config.config()
    }

    /// Returns the number of managed N200 Virtual instances.
    pub fn instance_count(&self) -> usize {
        self.instances.instance_count()
    }

    /// Returns the number of worker threads.
    pub fn worker_count(&self) -> usize {
        self.scheduler.worker_count()
    }

    /// Returns the number of tasks currently waiting in the scheduler queue.
    pub fn pending_task_count(&self) -> usize {
        self.scheduler.pending_task_count()
    }

    /// Returns whether the runtime has been shut down.
    pub fn is_shutdown(&self) -> bool {
        self.shutdown
    }

    /// Creates a new N200 instance and transitions it to Running.
    ///
    /// If accessing or starting the new instance fails, the orchestrator
    /// attempts to remove the partially initialized instance.
    pub fn create_instance(&mut self) -> N200Result<N200InstanceId> {
        if self.shutdown {
            return Err(N200Error::InvalidExecutionState);
        }

        let instance_id = self
            .instances
            .create_instance(self.persistent_config.config().clone())?;

        let start_result = match self.instances.instance_mut(instance_id) {
            Ok(mut processor) => processor.start(),
            Err(error) => Err(error),
        };

        if let Err(error) = start_result {
            if let Err(cleanup_error) = self.instances.remove_instance(instance_id) {
                return Err(N200Error::ExecutionFailure(format!(
                    "Unable to start N200 instance {instance_id}: {error}. \
                     Cleanup also failed: {cleanup_error}"
                )));
            }

            return Err(error);
        }

        Ok(instance_id)
    }

    /// Submits an operation for concurrent functional execution.
    ///
    /// Tasks belonging to the same instance are serialized by the scheduler.
    /// Tasks belonging to different instances may execute concurrently.
    pub fn submit_operation(
        &self,
        instance_id: N200InstanceId,
        operation: N200Operation,
    ) -> N200Result<N200TaskId> {
        if self.shutdown {
            return Err(N200Error::InvalidExecutionState);
        }

        self.scheduler
            .enqueue(&self.instances, instance_id, operation)
    }

    /// Retrieves a completed task result without blocking.
    pub fn try_next_result(&self) -> Option<N200ScheduledTaskResult> {
        self.scheduler.try_next_result()
    }

    /// Waits for the next completed task result.
    ///
    /// Returns None after all scheduler workers have stopped and no result
    /// remains available.
    pub fn wait_next_result(&self) -> Option<N200ScheduledTaskResult> {
        self.scheduler.wait_next_result()
    }

    /// Returns the current lifecycle status of an instance.
    pub fn instance_status(
        &self,
        instance_id: N200InstanceId,
    ) -> N200Result<ProcessorStatus> {
        let processor = self.instances.instance(instance_id)?;

        Ok(processor.execution_state().status())
    }

    /// Returns the number of successfully completed operations for an
    /// instance.
    pub fn completed_operations(
        &self,
        instance_id: N200InstanceId,
    ) -> N200Result<u64> {
        let processor = self.instances.instance(instance_id)?;

        Ok(processor.execution_state().completed_operations())
    }

    /// Returns whether an instance currently has queued or executing tasks.
    ///
    /// Completed task results do not count as active work.
    pub fn instance_has_pending_work(
        &self,
        instance_id: N200InstanceId,
    ) -> N200Result<bool> {
        // Verify that the instance exists before consulting the scheduler.
        self.instances.instance_handle(instance_id)?;

        Ok(self.scheduler.has_tasks_for_instance(instance_id))
    }

    /// Finishes the execution session of an instance.
    ///
    /// The transition is allowed only when the instance has no queued or
    /// executing tasks. The processor must currently be Running.
    pub fn finish_instance(&mut self, instance_id: N200InstanceId) -> N200Result<()> {
        if self.shutdown {
            return Err(N200Error::InvalidExecutionState);
        }

        if self.scheduler.has_tasks_for_instance(instance_id) {
            return Err(N200Error::InvalidExecutionState);
        }

        let mut processor = self.instances.instance_mut(instance_id)?;

        processor.finish()
    }

    /// Resets an instance to Ready and clears its completed-operation counter.
    ///
    /// Reset is rejected while the instance has queued or executing tasks.
    /// This operation can also recover an instance in the Faulted state.
    pub fn reset_instance(&mut self, instance_id: N200InstanceId) -> N200Result<()> {
        if self.shutdown {
            return Err(N200Error::InvalidExecutionState);
        }

        if self.scheduler.has_tasks_for_instance(instance_id) {
            return Err(N200Error::InvalidExecutionState);
        }

        let mut processor = self.instances.instance_mut(instance_id)?;

        processor.reset();

        Ok(())
    }

    /// Recovers an instance whose synchronization mutex has been poisoned.
    ///
    /// Recovery requires that the scheduler has no queued or executing work
    /// for this instance and that the instance manager can obtain exclusive
    /// ownership of its shared handle.
    ///
    /// The instance identifier is preserved. The recovered processor is
    /// reset to Ready with its operation counter cleared.
    pub fn recover_instance(&mut self, instance_id: N200InstanceId) -> N200Result<()> {
        if self.shutdown {
            return Err(N200Error::InvalidExecutionState);
        }

        if self.scheduler.has_tasks_for_instance(instance_id) {
            return Err(N200Error::InvalidExecutionState);
        }

        self.instances.recover_instance(instance_id)
    }

    /// Removes an instance if it has no queued or executing tasks and no
    /// outstanding shared handles.
    ///
    /// The instance manager performs the final exclusive-ownership check.
    pub fn remove_instance(&mut self, instance_id: N200InstanceId) -> N200Result<()> {
        if self.shutdown {
            return Err(N200Error::InvalidExecutionState);
        }

        if self.scheduler.has_tasks_for_instance(instance_id) {
            return Err(N200Error::InvalidExecutionState);
        }

        self.instances.remove_instance(instance_id).map(|_| ())
    }

    /// Stops accepting new work, drains accepted tasks, and joins all workers.
    ///
    /// This operation is idempotent.
    pub fn shutdown(&mut self) {
        if !self.shutdown {
            self.scheduler.shutdown();
            self.shutdown = true;
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::path::PathBuf;
    use std::sync::atomic::{AtomicU64, Ordering};

    static TEST_COUNTER: AtomicU64 = AtomicU64::new(0);

    fn temporary_config_path() -> PathBuf {
        let counter = TEST_COUNTER.fetch_add(1, Ordering::Relaxed);

        std::env::temp_dir().join(format!(
            "n200_runtime_orchestrator_{}_{}.cfg",
            std::process::id(),
            counter
        ))
    }

    #[test]
    fn initializes_runtime_and_persists_default_configuration() {
        let path = temporary_config_path();

        {
            let runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

            assert!(runtime.host().logical_cpu_count > 0);
            assert!(runtime.worker_count() > 0);
            assert_eq!(runtime.instance_count(), 0);
            assert_eq!(runtime.config().execution_mode, ExecutionMode::Functional);
            assert!(!runtime.is_shutdown());
        }

        assert!(path.exists());
        std::fs::remove_file(path).unwrap();
    }

    #[test]
    fn creates_instance_and_executes_scalar_operation() {
        let path = temporary_config_path();
        let mut runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

        let instance_id = runtime.create_instance().unwrap();

        assert_eq!(runtime.instance_count(), 1);
        assert_eq!(
            runtime.instance_status(instance_id).unwrap(),
            ProcessorStatus::Running
        );
        assert_eq!(runtime.completed_operations(instance_id).unwrap(), 0);

        let task_id = runtime
            .submit_operation(instance_id, N200Operation::AddI16 { lhs: 19, rhs: 23 })
            .unwrap();

        let result = runtime.wait_next_result().unwrap();

        assert_eq!(result.task_id, task_id);
        assert_eq!(result.instance_id, instance_id);
        assert_eq!(
            result.outcome,
            Ok(crate::N200OperationResult::ScalarI16(42))
        );

        assert_eq!(runtime.completed_operations(instance_id).unwrap(), 1);
        assert!(!runtime.instance_has_pending_work(instance_id).unwrap());

        runtime.shutdown();

        std::fs::remove_file(path).unwrap();
    }

    #[test]
    fn finishes_instance_and_transitions_to_completed() {
        let path = temporary_config_path();
        let mut runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

        let instance_id = runtime.create_instance().unwrap();

        runtime.finish_instance(instance_id).unwrap();

        assert_eq!(
            runtime.instance_status(instance_id).unwrap(),
            ProcessorStatus::Completed
        );

        runtime.shutdown();

        std::fs::remove_file(path).unwrap();
    }

    #[test]
    fn reset_instance_returns_completed_instance_to_ready() {
        let path = temporary_config_path();
        let mut runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

        let instance_id = runtime.create_instance().unwrap();

        let task_id = runtime
            .submit_operation(instance_id, N200Operation::AddI16 { lhs: 10, rhs: 20 })
            .unwrap();

        let result = runtime.wait_next_result().unwrap();

        assert_eq!(result.task_id, task_id);
        assert_eq!(
            result.outcome,
            Ok(crate::N200OperationResult::ScalarI16(30))
        );

        assert_eq!(runtime.completed_operations(instance_id).unwrap(), 1);

        runtime.finish_instance(instance_id).unwrap();
        runtime.reset_instance(instance_id).unwrap();

        assert_eq!(
            runtime.instance_status(instance_id).unwrap(),
            ProcessorStatus::Ready
        );
        assert_eq!(runtime.completed_operations(instance_id).unwrap(), 0);

        runtime.shutdown();

        std::fs::remove_file(path).unwrap();
    }

    #[test]
    fn reset_instance_recovers_faulted_processor_state() {
        let path = temporary_config_path();
        let mut runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

        let instance_id = runtime.create_instance().unwrap();

        {
            let mut processor = runtime.instances.instance_mut(instance_id).unwrap();
            processor.fault();
        }

        assert_eq!(
            runtime.instance_status(instance_id).unwrap(),
            ProcessorStatus::Faulted
        );

        runtime.reset_instance(instance_id).unwrap();

        assert_eq!(
            runtime.instance_status(instance_id).unwrap(),
            ProcessorStatus::Ready
        );

        assert_eq!(runtime.completed_operations(instance_id).unwrap(), 0);

        runtime.shutdown();

        std::fs::remove_file(path).unwrap();
    }

    #[test]
    fn rejects_finishing_instance_with_pending_work() {
        let path = temporary_config_path();
        let mut runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

        let instance_id = runtime.create_instance().unwrap();

        let task_id = runtime
            .submit_operation(instance_id, N200Operation::AddI16 { lhs: 5, rhs: 7 })
            .unwrap();

        // The task may already be executing or may still be queued.
        // If it has completed, consume its result before checking lifecycle.
        if !runtime.instance_has_pending_work(instance_id).unwrap() {
            let result = runtime.try_next_result().unwrap();
            assert_eq!(result.task_id, task_id);
        } else {
            assert!(matches!(
                runtime.finish_instance(instance_id),
                Err(N200Error::InvalidExecutionState)
            ));
        }

        runtime.shutdown();

        std::fs::remove_file(path).unwrap();
    }

    #[test]
    fn creates_and_removes_instance_successfully() {
        let path = temporary_config_path();
        let mut runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

        let instance_id = runtime.create_instance().unwrap();

        assert_eq!(runtime.instance_count(), 1);

        runtime.remove_instance(instance_id).unwrap();

        assert_eq!(runtime.instance_count(), 0);

        assert!(matches!(
            runtime.submit_operation(instance_id, N200Operation::AddI16 { lhs: 1, rhs: 2 }),
            Err(N200Error::InstanceNotFound(_))
        ));

        runtime.shutdown();

        std::fs::remove_file(path).unwrap();
    }

    #[test]
    fn rejects_removal_while_scheduler_has_instance_work() {
        let path = temporary_config_path();
        let mut runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

        let instance_id = runtime.create_instance().unwrap();

        let task_id = runtime
            .submit_operation(instance_id, N200Operation::AddI16 { lhs: 8, rhs: 9 })
            .unwrap();

        if runtime.instance_has_pending_work(instance_id).unwrap() {
            assert!(matches!(
                runtime.remove_instance(instance_id),
                Err(N200Error::InvalidExecutionState)
            ));
        }

        let result = runtime.wait_next_result().unwrap();

        assert_eq!(result.task_id, task_id);

        runtime.remove_instance(instance_id).unwrap();

        assert_eq!(runtime.instance_count(), 0);

        runtime.shutdown();

        std::fs::remove_file(path).unwrap();
    }

    #[test]
    fn rejects_reserved_execution_modes() {
        let path = temporary_config_path();

        let config = ProcessorConfig {
            execution_mode: ExecutionMode::CycleAware,
            ..ProcessorConfig::default()
        };

        PersistentConfig::new(config).unwrap().save(&path).unwrap();

        let result = N200RuntimeOrchestrator::initialize(&path);

        assert!(matches!(
            result,
            Err(N200Error::InvalidConfiguration(_))
        ));

        std::fs::remove_file(path).unwrap();
    }

    #[test]
    fn rejects_submissions_after_shutdown() {
        let path = temporary_config_path();
        let mut runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

        let instance_id = runtime.create_instance().unwrap();

        runtime.shutdown();

        assert!(matches!(
            runtime.submit_operation(instance_id, N200Operation::AddI16 { lhs: 1, rhs: 2 }),
            Err(N200Error::InvalidExecutionState)
        ));

        std::fs::remove_file(path).unwrap();
    }

    #[test]
    fn rejects_instance_creation_after_shutdown() {
        let path = temporary_config_path();
        let mut runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

        runtime.shutdown();

        assert!(matches!(
            runtime.create_instance(),
            Err(N200Error::InvalidExecutionState)
        ));

        std::fs::remove_file(path).unwrap();
    }

    #[test]
    fn shutdown_is_idempotent() {
        let path = temporary_config_path();
        let mut runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

        runtime.shutdown();
        runtime.shutdown();

        assert!(runtime.is_shutdown());

        std::fs::remove_file(path).unwrap();
    }
}        

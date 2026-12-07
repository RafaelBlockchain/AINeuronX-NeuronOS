use std::collections::BTreeMap;
use std::sync::{Arc, Mutex, MutexGuard};

use crate::config::ProcessorConfig;
use crate::error::{N200Error, N200Result};
use crate::processor::N200Processor;

/// Unique identifier for one N200 Virtual instance.
pub type N200InstanceId = u64;

/// Shared, synchronized handle to one N200 Virtual processor.
pub type N200SharedInstance = Arc<Mutex<N200Processor>>;

/// Default maximum number of instances managed by one runtime.
pub const N200_DEFAULT_MAX_INSTANCES: usize = 1024;

/// Manages multiple independent N200 Virtual processor instances.
#[derive(Debug)]
pub struct N200InstanceManager {
    instances: BTreeMap<N200InstanceId, N200SharedInstance>,
    max_instances: usize,
    next_instance_id: Option<N200InstanceId>,
}

impl Default for N200InstanceManager {
    fn default() -> Self {
        Self {
            instances: BTreeMap::new(),
            max_instances: N200_DEFAULT_MAX_INSTANCES,
            next_instance_id: Some(1),
        }
    }
}

impl N200InstanceManager {
    /// Creates a manager with a configurable instance limit.
    pub fn new(max_instances: usize) -> N200Result<Self> {
        if max_instances == 0 {
            return Err(N200Error::InvalidConfiguration(
                "Maximum instance count must be greater than zero".into(),
            ));
        }

        Ok(Self {
            instances: BTreeMap::new(),
            max_instances,
            next_instance_id: Some(1),
        })
    }

    pub fn max_instances(&self) -> usize {
        self.max_instances
    }

    pub fn instance_count(&self) -> usize {
        self.instances.len()
    }

    pub fn is_empty(&self) -> bool {
        self.instances.is_empty()
    }

    /// Creates a new independent N200 Virtual instance.
    pub fn create_instance(&mut self, config: ProcessorConfig) -> N200Result<N200InstanceId> {
        if self.instances.len() >= self.max_instances {
            return Err(N200Error::ResourceLimitExceeded);
        }

        let processor = N200Processor::new(config)?;

        let instance_id = self
            .next_instance_id
            .ok_or(N200Error::ResourceLimitExceeded)?;

        let next_instance_id = instance_id.checked_add(1);

        self.instances
            .insert(instance_id, Arc::new(Mutex::new(processor)));

        self.next_instance_id = next_instance_id;

        Ok(instance_id)
    }

    /// Returns a synchronized immutable-access guard to an instance.
    pub fn instance(
        &self,
        instance_id: N200InstanceId,
    ) -> N200Result<MutexGuard<'_, N200Processor>> {
        let instance = self
            .instances
            .get(&instance_id)
            .ok_or(N200Error::InstanceNotFound(instance_id))?;

        instance.lock().map_err(|_| {
            N200Error::ExecutionFailure(format!(
                "N200 instance {instance_id} synchronization lock is poisoned"
            ))
        })
    }

    /// Returns a synchronized mutable-access guard to an instance.
    pub fn instance_mut(
        &mut self,
        instance_id: N200InstanceId,
    ) -> N200Result<MutexGuard<'_, N200Processor>> {
        let instance = self
            .instances
            .get(&instance_id)
            .ok_or(N200Error::InstanceNotFound(instance_id))?;

        instance.lock().map_err(|_| {
            N200Error::ExecutionFailure(format!(
                "N200 instance {instance_id} synchronization lock is poisoned"
            ))
        })
    }

    /// Returns a cloned shared handle to an instance.
    pub fn instance_handle(&self, instance_id: N200InstanceId) -> N200Result<N200SharedInstance> {
        self.instances
            .get(&instance_id)
            .cloned()
            .ok_or(N200Error::InstanceNotFound(instance_id))
    }

    /// Recovers an instance whose synchronization mutex is poisoned.
    ///
    /// Recovery is rejected while another component still owns a shared
    /// handle. A successful recovery resets the processor lifecycle and
    /// operation counter, then replaces the poisoned mutex with a clean one.
    ///
    /// The instance identifier is preserved.
    pub fn recover_instance(&mut self, instance_id: N200InstanceId) -> N200Result<()> {
        let instance = self
            .instances
            .remove(&instance_id)
            .ok_or(N200Error::InstanceNotFound(instance_id))?;

        let mutex = match Arc::try_unwrap(instance) {
            Ok(mutex) => mutex,
            Err(shared_instance) => {
                self.instances.insert(instance_id, shared_instance);

                return Err(N200Error::ExecutionFailure(format!(
                    "N200 instance {instance_id} is still in use; recovery requires exclusive ownership"
                )));
            }
        };

        match mutex.into_inner() {
            Err(poisoned) => {
                let mut processor = poisoned.into_inner();

                processor.reset();

                self.instances
                    .insert(instance_id, Arc::new(Mutex::new(processor)));

                Ok(())
            }
            Ok(processor) => {
                self.instances
                    .insert(instance_id, Arc::new(Mutex::new(processor)));

                Err(N200Error::ExecutionFailure(format!(
                    "N200 instance {instance_id} is not poisoned; recovery is not required"
                )))
            }
        }
    }

    /// Removes an instance and returns its processor.
    ///
    /// Removal is rejected while another owner still holds a shared handle.
    /// Removed instance identifiers are never reused.
    pub fn remove_instance(&mut self, instance_id: N200InstanceId) -> N200Result<N200Processor> {
        let instance = self
            .instances
            .remove(&instance_id)
            .ok_or(N200Error::InstanceNotFound(instance_id))?;

        match Arc::try_unwrap(instance) {
            Ok(mutex) => match mutex.into_inner() {
                Ok(processor) => Ok(processor),
                Err(poisoned) => {
                    self.instances
                        .insert(instance_id, Arc::new(Mutex::new(poisoned.into_inner())));

                    Err(N200Error::ExecutionFailure(format!(
                        "N200 instance {instance_id} synchronization lock is poisoned"
                    )))
                }
            },
            Err(shared_instance) => {
                self.instances.insert(instance_id, shared_instance);

                Err(N200Error::ExecutionFailure(format!(
                    "N200 instance {instance_id} is still in use"
                )))
            }
        }
    }

    /// Returns all active instance identifiers in ascending order.
    pub fn instance_ids(&self) -> impl Iterator<Item = N200InstanceId> + '_ {
        self.instances.keys().copied()
    }
}

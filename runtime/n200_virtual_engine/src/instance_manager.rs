use std::collections::BTreeMap;

use crate::config::ProcessorConfig;
use crate::error::{N200Error, N200Result};
use crate::processor::N200Processor;

/// Unique identifier for one N200 Virtual instance.
pub type N200InstanceId = u64;

/// Default maximum number of instances managed by one runtime.
pub const N200_DEFAULT_MAX_INSTANCES: usize = 1024;

/// Manages multiple independent N200 Virtual processor instances.
#[derive(Debug)]
pub struct N200InstanceManager {
    instances: BTreeMap<N200InstanceId, N200Processor>,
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

    /// Returns the configured maximum number of instances.
    pub fn max_instances(&self) -> usize {
        self.max_instances
    }

    /// Returns the number of currently managed instances.
    pub fn instance_count(&self) -> usize {
        self.instances.len()
    }

    /// Returns true when no instances are currently managed.
    pub fn is_empty(&self) -> bool {
        self.instances.is_empty()
    }

    /// Creates a new independent N200 Virtual instance.
    pub fn create_instance(
        &mut self,
        config: ProcessorConfig,
    ) -> N200Result<N200InstanceId> {
        if self.instances.len() >= self.max_instances {
            return Err(N200Error::ResourceLimitExceeded);
        }

        let processor = N200Processor::new(config)?;

        let instance_id = self
            .next_instance_id
            .ok_or(N200Error::ResourceLimitExceeded)?;

        self.next_instance_id = instance_id.checked_add(1);

        self.instances.insert(instance_id, processor);

        Ok(instance_id)
    }

    /// Returns an immutable reference to an instance.
    pub fn instance(
        &self,
        instance_id: N200InstanceId,
    ) -> N200Result<&N200Processor> {
        self.instances
            .get(&instance_id)
            .ok_or(N200Error::InstanceNotFound(instance_id))
    }

    /// Returns a mutable reference to an instance.
    pub fn instance_mut(
        &mut self,
        instance_id: N200InstanceId,
    ) -> N200Result<&mut N200Processor> {
        self.instances
            .get_mut(&instance_id)
            .ok_or(N200Error::InstanceNotFound(instance_id))
    }

    /// Removes an instance and returns its processor.
    ///
    /// Removed instance identifiers are never reused.
    pub fn remove_instance(
        &mut self,
        instance_id: N200InstanceId,
    ) -> N200Result<N200Processor> {
        self.instances
            .remove(&instance_id)
            .ok_or(N200Error::InstanceNotFound(instance_id))
    }

    /// Returns all active instance identifiers in ascending order.
    pub fn instance_ids(&self) -> impl Iterator<Item = N200InstanceId> + '_ {
        self.instances.keys().copied()
    }
}

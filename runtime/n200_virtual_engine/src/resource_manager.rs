use crate::error::{N200Error, N200Result};
use crate::host_environment::HostProfile;

/// Maximum number of virtual instances supported by the default policy.
pub const N200_RESOURCE_MAX_INSTANCES: usize = 1024;

/// Maximum number of pending tasks supported by the default policy.
pub const N200_RESOURCE_MAX_PENDING_TASKS: usize = 4096;

/// Number of virtual instances recommended per worker.
const INSTANCES_PER_WORKER: usize = 8;

/// Number of pending tasks recommended per worker.
const PENDING_TASKS_PER_WORKER: usize = 64;

/// Maximum number of workers allowed by the default policy.
const MAX_WORKERS: usize = 256;

/// Conservative resource limits for the host runtime.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ResourceLimits {
    pub max_workers: usize,
    pub max_instances: usize,
    pub max_pending_tasks: usize,
}

/// Calculates safe runtime resource limits from the host profile.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct N200ResourceManager {
    host: HostProfile,
    limits: ResourceLimits,
}

impl N200ResourceManager {
    /// Builds a resource policy using the detected host environment.
    pub fn from_host(host: HostProfile) -> N200Result<Self> {
        if host.logical_cpu_count == 0 {
            return Err(N200Error::InvalidConfiguration(
                "Logical CPU count must be greater than zero".to_string(),
            ));
        }

        let max_workers = host
            .logical_cpu_count
            .saturating_sub(1)
            .max(1)
            .min(MAX_WORKERS);

        let max_instances = max_workers
            .saturating_mul(INSTANCES_PER_WORKER)
            .min(N200_RESOURCE_MAX_INSTANCES);

        let max_pending_tasks = max_workers
            .saturating_mul(PENDING_TASKS_PER_WORKER)
            .min(N200_RESOURCE_MAX_PENDING_TASKS);

        let limits = ResourceLimits {
            max_workers,
            max_instances,
            max_pending_tasks,
        };

        Ok(Self { host, limits })
    }

    /// Returns the detected host profile.
    pub fn host(&self) -> &HostProfile {
        &self.host
    }

    /// Returns the calculated resource limits.
    pub fn limits(&self) -> &ResourceLimits {
        &self.limits
    }

    /// Validates a requested worker count.
    pub fn validate_workers(&self, requested: usize) -> N200Result<()> {
        if requested == 0 || requested > self.limits.max_workers {
            return Err(N200Error::ResourceLimitExceeded);
        }

        Ok(())
    }

    /// Validates a requested virtual instance count.
    pub fn validate_instances(&self, requested: usize) -> N200Result<()> {
        if requested == 0 || requested > self.limits.max_instances {
            return Err(N200Error::ResourceLimitExceeded);
        }

        Ok(())
    }

    /// Validates a requested pending task capacity.
    pub fn validate_pending_tasks(&self, requested: usize) -> N200Result<()> {
        if requested == 0 || requested > self.limits.max_pending_tasks {
            return Err(N200Error::ResourceLimitExceeded);
        }

        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn host_with_cpus(cpu_count: usize) -> HostProfile {
        HostProfile {
            operating_system: "test-os",
            architecture: "test-arch",
            operating_system_family: "unix",
            logical_cpu_count: cpu_count,
        }
    }

    #[test]
    fn resource_manager_calculates_limits_from_host() {
        let manager = N200ResourceManager::from_host(host_with_cpus(8)).unwrap();

        assert_eq!(manager.limits().max_workers, 7);
        assert_eq!(manager.limits().max_instances, 56);
        assert_eq!(manager.limits().max_pending_tasks, 448);
    }

    #[test]
    fn resource_manager_keeps_one_worker_on_single_cpu_hosts() {
        let manager = N200ResourceManager::from_host(host_with_cpus(1)).unwrap();

        assert_eq!(manager.limits().max_workers, 1);
        assert_eq!(manager.limits().max_instances, 8);
        assert_eq!(manager.limits().max_pending_tasks, 64);
    }

    #[test]
    fn resource_manager_rejects_zero_cpu_count() {
        let result = N200ResourceManager::from_host(host_with_cpus(0));

        assert!(matches!(result, Err(N200Error::InvalidConfiguration(_))));
    }

    #[test]
    fn resource_manager_caps_large_host_limits() {
        let manager = N200ResourceManager::from_host(host_with_cpus(usize::MAX)).unwrap();

        assert_eq!(manager.limits().max_workers, MAX_WORKERS);
        assert_eq!(
            manager.limits().max_instances,
            N200_RESOURCE_MAX_INSTANCES
        );
        assert_eq!(
            manager.limits().max_pending_tasks,
            N200_RESOURCE_MAX_PENDING_TASKS
        );
    }

    #[test]
    fn resource_manager_validates_worker_requests() {
        let manager = N200ResourceManager::from_host(host_with_cpus(8)).unwrap();

        assert!(manager.validate_workers(1).is_ok());
        assert!(manager.validate_workers(7).is_ok());
        assert!(manager.validate_workers(0).is_err());
        assert!(manager.validate_workers(8).is_err());
    }

    #[test]
    fn resource_manager_validates_instance_requests() {
        let manager = N200ResourceManager::from_host(host_with_cpus(8)).unwrap();

        assert!(manager.validate_instances(1).is_ok());
        assert!(manager.validate_instances(56).is_ok());
        assert!(manager.validate_instances(0).is_err());
        assert!(manager.validate_instances(57).is_err());
    }

    #[test]
    fn resource_manager_validates_pending_task_requests() {
        let manager = N200ResourceManager::from_host(host_with_cpus(8)).unwrap();

        assert!(manager.validate_pending_tasks(1).is_ok());
        assert!(manager.validate_pending_tasks(448).is_ok());
        assert!(manager.validate_pending_tasks(0).is_err());
        assert!(manager.validate_pending_tasks(449).is_err());
    }
}

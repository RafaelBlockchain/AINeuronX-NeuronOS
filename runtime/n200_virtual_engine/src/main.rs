use n200_virtual_engine::{
    HostProfile, N200InstanceManager, N200ResourceManager, N200Result, N200_RUNTIME_NAME,
    N200_RUNTIME_VERSION,
};

struct RuntimeApplication {
    host: HostProfile,
    resources: N200ResourceManager,
    instances: N200InstanceManager,
}

impl RuntimeApplication {
    fn initialize() -> N200Result<Self> {
        let host = HostProfile::detect()?;

        let resources = N200ResourceManager::from_host(host.clone())?;

        let limits = resources.limits();

        resources.validate_workers(limits.max_workers)?;
        resources.validate_instances(limits.max_instances)?;
        resources.validate_pending_tasks(limits.max_pending_tasks)?;

        let instances = N200InstanceManager::new(limits.max_instances)?;

        Ok(Self {
            host,
            resources,
            instances,
        })
    }

    fn display_status(&self) {
        let limits = self.resources.limits();

        println!();
        println!("==============================================");
        println!("          AINeuronX N200 VIRTUAL");
        println!("==============================================");
        println!();
        println!("Runtime:       {}", N200_RUNTIME_NAME);
        println!("Version:       {}", N200_RUNTIME_VERSION);
        println!("Status:        INITIALIZED");
        println!();
        println!("HOST ENVIRONMENT");
        println!("----------------------------------------------");
        println!("{}", self.host.description());
        println!();
        println!("RESOURCE LIMITS");
        println!("----------------------------------------------");
        println!("Maximum workers:       {}", limits.max_workers);
        println!("Maximum instances:     {}", limits.max_instances);
        println!("Maximum pending tasks: {}", limits.max_pending_tasks);
        println!();
        println!("INSTANCE MANAGER");
        println!("----------------------------------------------");
        println!("Manager status:        READY");
        println!("Active instances:      {}", self.instances.instance_count());
        println!("Instance capacity:     {}", self.instances.max_instances());
        println!();
        println!("N200 Virtual Runtime initialized successfully.");
        println!("==============================================");
        println!();
    }
}

fn run() -> N200Result<()> {
    let application = RuntimeApplication::initialize()?;

    application.display_status();

    Ok(())
}

fn main() {
    if let Err(error) = run() {
        eprintln!();
        eprintln!("N200 Virtual Runtime startup failed.");
        eprintln!("Reason: {}", error);
        std::process::exit(1);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn runtime_application_initializes_successfully() {
        let application = RuntimeApplication::initialize().unwrap();

        assert!(application.host.logical_cpu_count > 0);
        assert!(application.resources.limits().max_workers > 0);
        assert!(application.resources.limits().max_instances > 0);
        assert_eq!(
            application.instances.max_instances(),
            application.resources.limits().max_instances
        );
        assert_eq!(application.instances.instance_count(), 0);
    }

    #[test]
    fn runtime_application_has_consistent_resource_limits() {
        let application = RuntimeApplication::initialize().unwrap();
        let limits = application.resources.limits();

        assert!(
            application
                .resources
                .validate_workers(limits.max_workers)
                .is_ok()
        );

        assert!(
            application
                .resources
                .validate_instances(limits.max_instances)
                .is_ok()
        );

        assert!(
            application
                .resources
                .validate_pending_tasks(limits.max_pending_tasks)
                .is_ok()
        );
    }
}

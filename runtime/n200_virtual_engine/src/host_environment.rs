use crate::error::{N200Error, N200Result};

/// Describes the host computer where N200 Virtual Runtime is running.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct HostProfile {
    /// Operating system reported by the Rust target environment.
    pub operating_system: &'static str,

    /// CPU architecture reported by the Rust target environment.
    pub architecture: &'static str,

    /// Operating system family.
    pub operating_system_family: &'static str,

    /// Logical CPU count available to the current process.
    pub logical_cpu_count: usize,
}

impl HostProfile {
    /// Detects the current host environment.
    pub fn detect() -> N200Result<Self> {
        let logical_cpu_count = std::thread::available_parallelism()
            .map_err(|error| {
                N200Error::ExecutionFailure(format!(
                    "Unable to detect available logical CPUs: {error}"
                ))
            })?
            .get();

        Ok(Self {
            operating_system: std::env::consts::OS,
            architecture: std::env::consts::ARCH,
            operating_system_family: std::env::consts::FAMILY,
            logical_cpu_count,
        })
    }

    /// Returns a human-readable description of the detected host.
    pub fn description(&self) -> String {
        format!(
            "{} / {} / {} / {} logical CPUs",
            self.operating_system,
            self.architecture,
            self.operating_system_family,
            self.logical_cpu_count
        )
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn host_profile_detects_operating_environment() {
        let profile = HostProfile::detect().unwrap();

        assert!(!profile.operating_system.is_empty());
        assert!(!profile.architecture.is_empty());
        assert!(!profile.operating_system_family.is_empty());
        assert!(profile.logical_cpu_count > 0);
    }

    #[test]
    fn host_profile_description_contains_detected_information() {
        let profile = HostProfile::detect().unwrap();
        let description = profile.description();

        assert!(description.contains(profile.operating_system));
        assert!(description.contains(profile.architecture));
        assert!(description.contains(&profile.logical_cpu_count.to_string()));
    }

    #[test]
    fn host_profile_detection_is_repeatable() {
        let first = HostProfile::detect().unwrap();
        let second = HostProfile::detect().unwrap();

        assert_eq!(first, second);
    }
}

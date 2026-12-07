use std::fmt;

/// Errors returned by the AINeuronX N200 Virtual Runtime.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum N200Error {
    /// The supplied processor configuration is invalid.
    InvalidConfiguration(String),

    /// An operation is not valid in the current execution state.
    InvalidExecutionState,

    /// A requested instance does not exist.
    InstanceNotFound(u64),

    /// A configured or requested resource exceeds supported limits.
    ResourceLimitExceeded,

    /// An execution operation failed.
    ExecutionFailure(String),
}

/// Result type used throughout the N200 Virtual Runtime.
pub type N200Result<T> = Result<T, N200Error>;

impl fmt::Display for N200Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::InvalidConfiguration(message) => {
                write!(f, "Invalid N200 configuration: {message}")
            }
            Self::InvalidExecutionState => {
                write!(f, "Invalid N200 execution state")
            }
            Self::InstanceNotFound(instance_id) => {
                write!(f, "N200 instance not found: {instance_id}")
            }
            Self::ResourceLimitExceeded => {
                write!(f, "N200 resource limit exceeded")
            }
            Self::ExecutionFailure(message) => {
                write!(f, "N200 execution failure: {message}")
            }
        }
    }
}

impl std::error::Error for N200Error {}

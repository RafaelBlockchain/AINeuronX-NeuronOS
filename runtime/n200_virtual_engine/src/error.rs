
use std::fmt;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum N200Error {
    InvalidConfiguration(String),
    InvalidExecutionState,
    ResourceLimitExceeded,
    ExecutionFailure(String),
}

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

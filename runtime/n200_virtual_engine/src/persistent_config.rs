use crate::{
    ExecutionMode, N200Error, N200Result, ProcessorConfig,
};
use std::collections::BTreeMap;
use std::fs;
use std::path::Path;

const CONFIG_HEADER: &str = "AINeuronX N200 Virtual Configuration";
const CONFIG_VERSION: &str = "1";

/// Persistent configuration wrapper for the N200 Virtual Runtime.
#[derive(Debug, Clone)]
pub struct PersistentConfig {
    config: ProcessorConfig,
}

impl PersistentConfig {
    /// Creates a persistent configuration from an existing processor config.
    pub fn new(config: ProcessorConfig) -> N200Result<Self> {
        config.validate()?;

        Ok(Self { config })
    }

    /// Creates a persistent configuration using default processor settings.
    pub fn default_config() -> Self {
        Self {
            config: ProcessorConfig::default(),
        }
    }

    /// Returns the processor configuration.
    pub fn config(&self) -> &ProcessorConfig {
        &self.config
    }

    /// Loads a configuration from disk.
    ///
    /// Missing files are not silently replaced with defaults.
    pub fn load<P: AsRef<Path>>(path: P) -> N200Result<Self> {
        let contents = fs::read_to_string(path.as_ref()).map_err(|error| {
            N200Error::InvalidConfiguration(format!(
                "Unable to read configuration file: {}",
                error
            ))
        })?;

        Self::parse(&contents)
    }

    /// Loads an existing configuration or returns defaults if the file
    /// does not exist.
    ///
    /// Corrupt or invalid files return an error.
    pub fn load_or_default<P: AsRef<Path>>(path: P) -> N200Result<Self> {
        if !path.as_ref().exists() {
            return Ok(Self::default_config());
        }

        Self::load(path)
    }

    /// Saves the configuration to disk.
    pub fn save<P: AsRef<Path>>(&self, path: P) -> N200Result<()> {
        self.config.validate()?;

        let path = path.as_ref();

        if let Some(parent) = path.parent() {
            if !parent.as_os_str().is_empty() {
                fs::create_dir_all(parent).map_err(|error| {
                    N200Error::InvalidConfiguration(format!(
                        "Unable to create configuration directory: {}",
                        error
                    ))
                })?;
            }
        }

        fs::write(path, self.serialize()).map_err(|error| {
            N200Error::InvalidConfiguration(format!(
                "Unable to save configuration file: {}",
                error
            ))
        })
    }

    /// Serializes the configuration into a versioned text format.
    pub fn serialize(&self) -> String {
        let execution_mode = match self.config.execution_mode {
            ExecutionMode::Functional => "functional",
            ExecutionMode::CycleAware => "cycle_aware",
            ExecutionMode::ScalableVirtual => "scalable_virtual",
        };

        format!(
            "{}
version={}
data_width={}
accumulator_width={}
vector_lanes={}
mesh_rows={}
mesh_cols={}
execution_mode={}
",
            CONFIG_HEADER,
            CONFIG_VERSION,
            self.config.data_width,
            self.config.accumulator_width,
            self.config.vector_lanes,
            self.config.mesh_rows,
            self.config.mesh_cols,
            execution_mode
        )
    }

    /// Parses and validates a serialized configuration.
    pub fn parse(contents: &str) -> N200Result<Self> {
        let mut lines = contents.lines();

        let header = lines.next().ok_or_else(|| {
            N200Error::InvalidConfiguration(
                "Configuration header is missing".to_string(),
            )
        })?;

        if header != CONFIG_HEADER {
            return Err(N200Error::InvalidConfiguration(
                "Invalid configuration header".to_string(),
            ));
        }

        let mut fields = BTreeMap::new();

        for line in lines {
            let line = line.trim();

            if line.is_empty() {
                continue;
            }

            let (key, value) = line.split_once('=').ok_or_else(|| {
                N200Error::InvalidConfiguration(format!(
                    "Invalid configuration entry: {}",
                    line
                ))
            })?;

            let key = key.trim();
            let value = value.trim();

            if key.is_empty() || value.is_empty() {
                return Err(N200Error::InvalidConfiguration(
                    "Configuration keys and values cannot be empty".to_string(),
                ));
            }

            if fields.insert(key.to_string(), value.to_string()).is_some() {
                return Err(N200Error::InvalidConfiguration(format!(
                    "Duplicate configuration field: {}",
                    key
                )));
            }
        }

        let expected_fields = [
            "version",
            "data_width",
            "accumulator_width",
            "vector_lanes",
            "mesh_rows",
            "mesh_cols",
            "execution_mode",
        ];

        if fields.len() != expected_fields.len()
            || expected_fields.iter().any(|key| !fields.contains_key(*key))
        {
            return Err(N200Error::InvalidConfiguration(
                "Missing or unknown configuration fields".to_string(),
            ));
        }

        let version = fields.get("version").unwrap();

        if version != CONFIG_VERSION {
            return Err(N200Error::InvalidConfiguration(format!(
                "Unsupported configuration version: {}",
                version
            )));
        }

        let parse_u32 = |key: &str| -> N200Result<u32> {
            fields
                .get(key)
                .unwrap()
                .parse::<u32>()
                .map_err(|_| {
                    N200Error::InvalidConfiguration(format!(
                        "Invalid numeric value for {}",
                        key
                    ))
                })
        };

        let parse_usize = |key: &str| -> N200Result<usize> {
            fields
                .get(key)
                .unwrap()
                .parse::<usize>()
                .map_err(|_| {
                    N200Error::InvalidConfiguration(format!(
                        "Invalid numeric value for {}",
                        key
                    ))
                })
        };

        let execution_mode = match fields.get("execution_mode").unwrap().as_str() {
            "functional" => ExecutionMode::Functional,
            "cycle_aware" => ExecutionMode::CycleAware,
            "scalable_virtual" => ExecutionMode::ScalableVirtual,
            value => {
                return Err(N200Error::InvalidConfiguration(format!(
                    "Unsupported execution mode: {}",
                    value
                )));
            }
        };

        let config = ProcessorConfig {
            data_width: parse_u32("data_width")?,
            accumulator_width: parse_u32("accumulator_width")?,
            vector_lanes: parse_usize("vector_lanes")?,
            mesh_rows: parse_usize("mesh_rows")?,
            mesh_cols: parse_usize("mesh_cols")?,
            execution_mode,
        };

        config.validate()?;

        Ok(Self { config })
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
            "n200_virtual_config_{}_{}.cfg",
            std::process::id(),
            counter
        ))
    }

    #[test]
    fn default_configuration_is_valid() {
        let persistent = PersistentConfig::default_config();

        assert!(persistent.config().validate().is_ok());
        assert_eq!(persistent.config().data_width, 16);
        assert_eq!(persistent.config().accumulator_width, 32);
        assert_eq!(persistent.config().vector_lanes, 4);
    }

    #[test]
    fn configuration_serialization_round_trip() {
        let persistent = PersistentConfig::default_config();
        let serialized = persistent.serialize();

        let restored = PersistentConfig::parse(&serialized).unwrap();

        assert_eq!(
            restored.config().data_width,
            persistent.config().data_width
        );
        assert_eq!(
            restored.config().accumulator_width,
            persistent.config().accumulator_width
        );
        assert_eq!(
            restored.config().vector_lanes,
            persistent.config().vector_lanes
        );
        assert_eq!(
            restored.config().mesh_rows,
            persistent.config().mesh_rows
        );
        assert_eq!(
            restored.config().mesh_cols,
            persistent.config().mesh_cols
        );
    }

    #[test]
    fn configuration_is_saved_and_loaded_from_disk() {
        let path = temporary_config_path();
        let persistent = PersistentConfig::default_config();

        persistent.save(&path).unwrap();

        let restored = PersistentConfig::load(&path).unwrap();

        assert_eq!(
            restored.config().mesh_rows,
            persistent.config().mesh_rows
        );

        fs::remove_file(path).unwrap();
    }

    #[test]
    fn missing_file_returns_default_configuration() {
        let path = temporary_config_path();

        let restored = PersistentConfig::load_or_default(&path).unwrap();

        assert_eq!(restored.config().data_width, 16);
        assert_eq!(restored.config().vector_lanes, 4);
    }

    #[test]
    fn unsupported_version_is_rejected() {
        let contents = "\
AINeuronX N200 Virtual Configuration
version=99
data_width=16
accumulator_width=32
vector_lanes=4
mesh_rows=2
mesh_cols=2
execution_mode=functional
";

        assert!(PersistentConfig::parse(contents).is_err());
    }

    #[test]
    fn duplicate_fields_are_rejected() {
        let contents = "\
AINeuronX N200 Virtual Configuration
version=1
version=1
data_width=16
accumulator_width=32
vector_lanes=4
mesh_rows=2
mesh_cols=2
execution_mode=functional
";

        assert!(PersistentConfig::parse(contents).is_err());
    }

    #[test]
    fn invalid_execution_mode_is_rejected() {
        let contents = "\
AINeuronX N200 Virtual Configuration
version=1
data_width=16
accumulator_width=32
vector_lanes=4
mesh_rows=2
mesh_cols=2
execution_mode=unknown
";

        assert!(PersistentConfig::parse(contents).is_err());
    }

    #[test]
    fn unknown_fields_are_rejected() {
        let contents = "\
AINeuronX N200 Virtual Configuration
version=1
data_width=16
accumulator_width=32
vector_lanes=4
mesh_rows=2
mesh_cols=2
execution_mode=functional
unexpected_field=1
";

        assert!(PersistentConfig::parse(contents).is_err());
    }
}
            

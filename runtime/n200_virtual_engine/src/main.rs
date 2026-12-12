use std::io::{self, BufRead, Write};
use std::path::PathBuf;

use n200_virtual_engine::{
    N200Operation, N200OperationResult, N200Result, N200RuntimeOrchestrator, N200_RUNTIME_NAME,
    N200_RUNTIME_VERSION,
};

#[derive(Debug, PartialEq, Eq)]
enum Command {
    Help,
    Status,
    Create,
    Instances,
    SubmitAdd {
        instance_id: u64,
        lhs: i16,
        rhs: i16,
    },
    SubmitSub {
        instance_id: u64,
        lhs: i16,
        rhs: i16,
    },
    SubmitMul {
        instance_id: u64,
        lhs: i16,
        rhs: i16,
    },
    SubmitMac {
        instance_id: u64,
        accumulator: i32,
        lhs: i16,
        rhs: i16,
    },
    Result,
    Finish {
        instance_id: u64,
    },
    Reset {
        instance_id: u64,
    },
    Remove {
        instance_id: u64,
    },
    Exit,
}

fn parse_command(input: &str) -> Result<Command, String> {
    let parts: Vec<&str> = input.split_whitespace().collect();

    if parts.is_empty() {
        return Err("Enter a command or use 'help'.".into());
    }

    match parts[0].to_ascii_lowercase().as_str() {
        "help" if parts.len() == 1 => Ok(Command::Help),
        "status" if parts.len() == 1 => Ok(Command::Status),
        "create" if parts.len() == 1 => Ok(Command::Create),
        "instances" if parts.len() == 1 => Ok(Command::Instances),
        "result" if parts.len() == 1 => Ok(Command::Result),
        "exit" | "quit" if parts.len() == 1 => Ok(Command::Exit),

        "add" if parts.len() == 4 => Ok(Command::SubmitAdd {
            instance_id: parse_u64(parts[1], "instance ID")?,
            lhs: parse_i16(parts[2], "left operand")?,
            rhs: parse_i16(parts[3], "right operand")?,
        }),

        "sub" if parts.len() == 4 => Ok(Command::SubmitSub {
            instance_id: parse_u64(parts[1], "instance ID")?,
            lhs: parse_i16(parts[2], "left operand")?,
            rhs: parse_i16(parts[3], "right operand")?,
        }),

        "mul" if parts.len() == 4 => Ok(Command::SubmitMul {
            instance_id: parse_u64(parts[1], "instance ID")?,
            lhs: parse_i16(parts[2], "left operand")?,
            rhs: parse_i16(parts[3], "right operand")?,
        }),

        "mac" if parts.len() == 5 => Ok(Command::SubmitMac {
            instance_id: parse_u64(parts[1], "instance ID")?,
            accumulator: parts[2]
                .parse::<i32>()
                .map_err(|_| "Invalid accumulator: expected a signed 32-bit integer".to_string())?,
            lhs: parse_i16(parts[3], "left operand")?,
            rhs: parse_i16(parts[4], "right operand")?,
        }),

        "finish" if parts.len() == 2 => Ok(Command::Finish {
            instance_id: parse_u64(parts[1], "instance ID")?,
        }),

        "reset" if parts.len() == 2 => Ok(Command::Reset {
            instance_id: parse_u64(parts[1], "instance ID")?,
        }),

        "remove" if parts.len() == 2 => Ok(Command::Remove {
            instance_id: parse_u64(parts[1], "instance ID")?,
        }),

        "help" | "status" | "create" | "instances" | "result" | "exit" | "quit" | "add" | "sub"
        | "mul" | "mac" | "finish" | "reset" | "remove" => {
            Err("Invalid number of arguments. Use 'help' for command syntax.".into())
        }

        _ => Err(format!("Unknown command '{}'. Use 'help'.", parts[0])),
    }
}

fn parse_u64(value: &str, label: &str) -> Result<u64, String> {
    value
        .parse::<u64>()
        .map_err(|_| format!("Invalid {label}: expected a positive integer"))
}

fn parse_i16(value: &str, label: &str) -> Result<i16, String> {
    value
        .parse::<i16>()
        .map_err(|_| format!("Invalid {label}: expected a signed 16-bit integer"))
}

fn print_help<W: Write>(output: &mut W) -> io::Result<()> {
    writeln!(output)?;
    writeln!(output, "N200 VIRTUAL RUNTIME COMMANDS")?;
    writeln!(output, "----------------------------------------------")?;
    writeln!(output, "help                         Show commands")?;
    writeln!(output, "status                       Show runtime status")?;
    writeln!(output, "create                       Create an instance")?;
    writeln!(output, "instances                    List instance count")?;
    writeln!(
        output,
        "add <id> <lhs> <rhs>         Submit signed I16 addition"
    )?;
    writeln!(
        output,
        "sub <id> <lhs> <rhs>         Submit signed I16 subtraction"
    )?;
    writeln!(
        output,
        "mul <id> <lhs> <rhs>         Submit signed I16 multiplication"
    )?;
    writeln!(output, "mac <id> <acc> <lhs> <rhs>   Submit signed I16 MAC")?;
    writeln!(
        output,
        "result                       Wait for next task result"
    )?;
    writeln!(output, "finish <id>                  Finish an instance")?;
    writeln!(output, "reset <id>                   Reset an instance")?;
    writeln!(output, "remove <id>                  Remove an instance")?;
    writeln!(output, "exit                         Shutdown and exit")?;
    writeln!(output)?;
    writeln!(
        output,
        "Instance IDs are valid only during the current runtime session."
    )?;
    writeln!(
        output,
        "Configuration is persisted separately from instance execution state."
    )?;
    writeln!(output)?;
    Ok(())
}

fn print_status<W: Write>(runtime: &N200RuntimeOrchestrator, output: &mut W) -> io::Result<()> {
    let limits = runtime.resources().limits();

    writeln!(output)?;
    writeln!(output, "==============================================")?;
    writeln!(output, "          AINeuronX N200 VIRTUAL")?;
    writeln!(output, "==============================================")?;
    writeln!(output, "Runtime:              {N200_RUNTIME_NAME}")?;
    writeln!(output, "Version:              {N200_RUNTIME_VERSION}")?;
    writeln!(
        output,
        "Execution mode:       {:?}",
        runtime.config().execution_mode
    )?;
    writeln!(output, "Runtime status:       ACTIVE")?;
    writeln!(output)?;
    writeln!(output, "HOST ENVIRONMENT")?;
    writeln!(output, "----------------------------------------------")?;
    writeln!(output, "{}", runtime.host().description())?;
    writeln!(output)?;
    writeln!(output, "RESOURCE POLICY")?;
    writeln!(output, "----------------------------------------------")?;
    writeln!(output, "Maximum workers:      {}", limits.max_workers)?;
    writeln!(output, "Maximum instances:    {}", limits.max_instances)?;
    writeln!(
        output,
        "Maximum pending tasks: {}",
        limits.max_pending_tasks
    )?;
    writeln!(output)?;
    writeln!(output, "RUNTIME ACTIVITY")?;
    writeln!(output, "----------------------------------------------")?;
    writeln!(output, "Worker threads:       {}", runtime.worker_count())?;
    writeln!(output, "Active instances:     {}", runtime.instance_count())?;
    writeln!(
        output,
        "Pending tasks:        {}",
        runtime.pending_task_count()
    )?;
    writeln!(output, "==============================================")?;
    writeln!(output)?;
    Ok(())
}

fn print_result<W: Write>(
    result: &n200_virtual_engine::N200ScheduledTaskResult,
    output: &mut W,
) -> io::Result<()> {
    writeln!(output)?;
    writeln!(output, "TASK RESULT")?;
    writeln!(output, "----------------------------------------------")?;
    writeln!(output, "Task ID:      {}", result.task_id)?;
    writeln!(output, "Instance ID:  {}", result.instance_id)?;

    match &result.outcome {
        Ok(N200OperationResult::ScalarI16(value)) => {
            writeln!(output, "Result type:  ScalarI16")?;
            writeln!(output, "Value:        {value}")?;
        }
        Ok(N200OperationResult::ScalarI32(value)) => {
            writeln!(output, "Result type:  ScalarI32")?;
            writeln!(output, "Value:        {value}")?;
        }
        Ok(N200OperationResult::VectorI16(values)) => {
            writeln!(output, "Result type:  VectorI16")?;
            writeln!(output, "Value:        {values:?}")?;
        }
        Ok(N200OperationResult::VectorI32(values)) => {
            writeln!(output, "Result type:  VectorI32")?;
            writeln!(output, "Value:        {values:?}")?;
        }
        Err(error) => {
            writeln!(output, "Execution:    FAILED")?;
            writeln!(output, "Reason:       {error}")?;
        }
    }

    writeln!(output, "----------------------------------------------")?;
    writeln!(output)?;
    Ok(())
}

fn execute_command<W: Write>(
    runtime: &mut N200RuntimeOrchestrator,
    command: Command,
    output: &mut W,
) -> Result<bool, String> {
    match command {
        Command::Help => {
            print_help(output).map_err(|error| error.to_string())?;
        }

        Command::Status => {
            print_status(runtime, output).map_err(|error| error.to_string())?;
        }

        Command::Create => {
            let instance_id = runtime
                .create_instance()
                .map_err(|error| error.to_string())?;
            writeln!(
                output,
                "N200 instance created successfully. ID: {instance_id}"
            )
            .map_err(|error| error.to_string())?;
        }

        Command::Instances => {
            writeln!(
                output,
                "Active N200 instances: {}",
                runtime.instance_count()
            )
            .map_err(|error| error.to_string())?;
        }

        Command::SubmitAdd {
            instance_id,
            lhs,
            rhs,
        } => {
            let task_id = runtime
                .submit_operation(instance_id, N200Operation::AddI16 { lhs, rhs })
                .map_err(|error| error.to_string())?;
            writeln!(output, "Addition submitted. Task ID: {task_id}")
                .map_err(|error| error.to_string())?;
        }

        Command::SubmitSub {
            instance_id,
            lhs,
            rhs,
        } => {
            let task_id = runtime
                .submit_operation(instance_id, N200Operation::SubI16 { lhs, rhs })
                .map_err(|error| error.to_string())?;
            writeln!(output, "Subtraction submitted. Task ID: {task_id}")
                .map_err(|error| error.to_string())?;
        }

        Command::SubmitMul {
            instance_id,
            lhs,
            rhs,
        } => {
            let task_id = runtime
                .submit_operation(instance_id, N200Operation::MulI16 { lhs, rhs })
                .map_err(|error| error.to_string())?;
            writeln!(output, "Multiplication submitted. Task ID: {task_id}")
                .map_err(|error| error.to_string())?;
        }

        Command::SubmitMac {
            instance_id,
            accumulator,
            lhs,
            rhs,
        } => {
            let task_id = runtime
                .submit_operation(
                    instance_id,
                    N200Operation::MacI16 {
                        accumulator,
                        lhs,
                        rhs,
                    },
                )
                .map_err(|error| error.to_string())?;
            writeln!(output, "MAC submitted. Task ID: {task_id}")
                .map_err(|error| error.to_string())?;
        }

        Command::Result => match runtime.wait_next_result() {
            Some(result) => print_result(&result, output).map_err(|error| error.to_string())?,
            None => writeln!(output, "No task result is available.")
                .map_err(|error| error.to_string())?,
        },

        Command::Finish { instance_id } => {
            runtime
                .finish_instance(instance_id)
                .map_err(|error| error.to_string())?;
            writeln!(output, "Instance {instance_id} finished.")
                .map_err(|error| error.to_string())?;
        }

        Command::Reset { instance_id } => {
            runtime
                .reset_instance(instance_id)
                .map_err(|error| error.to_string())?;
            writeln!(output, "Instance {instance_id} reset to Ready.")
                .map_err(|error| error.to_string())?;
        }

        Command::Remove { instance_id } => {
            runtime
                .remove_instance(instance_id)
                .map_err(|error| error.to_string())?;
            writeln!(output, "Instance {instance_id} removed.")
                .map_err(|error| error.to_string())?;
        }

        Command::Exit => {
            writeln!(output, "Shutting down N200 Virtual Runtime...")
                .map_err(|error| error.to_string())?;
            runtime.shutdown();
            writeln!(output, "N200 Virtual Runtime stopped.").map_err(|error| error.to_string())?;
            return Ok(false);
        }
    }

    Ok(true)
}

fn run_cli<R: BufRead, W: Write>(
    runtime: &mut N200RuntimeOrchestrator,
    input: &mut R,
    output: &mut W,
) -> io::Result<()> {
    print_help(output)?;

    loop {
        write!(output, "n200> ")?;
        output.flush()?;

        let mut line = String::new();
        if input.read_line(&mut line)? == 0 {
            break;
        }

        let command = match parse_command(&line) {
            Ok(command) => command,
            Err(error) => {
                writeln!(output, "Error: {error}")?;
                continue;
            }
        };

        match execute_command(runtime, command, output) {
            Ok(true) => {}
            Ok(false) => return Ok(()),
            Err(error) => writeln!(output, "Error: {error}")?,
        }
    }

    Ok(())
}

fn config_path() -> PathBuf {
    std::env::var_os("N200_CONFIG_PATH")
        .map(PathBuf::from)
        .unwrap_or_else(|| PathBuf::from("n200_virtual.cfg"))
}

fn run() -> N200Result<()> {
    let path = config_path();
    let mut runtime = N200RuntimeOrchestrator::initialize(&path)?;

    println!("{N200_RUNTIME_NAME} v{N200_RUNTIME_VERSION}");
    println!("Configuration: {}", path.display());
    println!("Runtime initialized successfully.");

    let stdin = io::stdin();
    let stdout = io::stdout();

    let result = run_cli(&mut runtime, &mut stdin.lock(), &mut stdout.lock());

    runtime.shutdown();

    result.map_err(|error| {
        n200_virtual_engine::N200Error::ExecutionFailure(format!(
            "CLI input/output failure: {error}"
        ))
    })?;

    Ok(())
}

fn main() {
    if let Err(error) = run() {
        eprintln!();
        eprintln!("N200 Virtual Runtime startup failed.");
        eprintln!("Reason: {error}");
        std::process::exit(1);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::atomic::{AtomicU64, Ordering};

    static TEST_COUNTER: AtomicU64 = AtomicU64::new(0);

    fn temporary_config_path() -> PathBuf {
        let counter = TEST_COUNTER.fetch_add(1, Ordering::Relaxed);
        std::env::temp_dir().join(format!(
            "n200_virtual_cli_{}_{}.cfg",
            std::process::id(),
            counter
        ))
    }

    #[test]
    fn parses_supported_commands() {
        assert_eq!(parse_command("help").unwrap(), Command::Help);
        assert_eq!(parse_command("status").unwrap(), Command::Status);
        assert_eq!(parse_command("create").unwrap(), Command::Create);
        assert_eq!(parse_command("instances").unwrap(), Command::Instances);
        assert_eq!(
            parse_command("add 1 19 23").unwrap(),
            Command::SubmitAdd {
                instance_id: 1,
                lhs: 19,
                rhs: 23,
            }
        );
        assert_eq!(
            parse_command("sub 2 30 10").unwrap(),
            Command::SubmitSub {
                instance_id: 2,
                lhs: 30,
                rhs: 10,
            }
        );
        assert_eq!(
            parse_command("mul 3 6 7").unwrap(),
            Command::SubmitMul {
                instance_id: 3,
                lhs: 6,
                rhs: 7,
            }
        );
        assert_eq!(
            parse_command("mac 4 100 5 6").unwrap(),
            Command::SubmitMac {
                instance_id: 4,
                accumulator: 100,
                lhs: 5,
                rhs: 6,
            }
        );
        assert_eq!(parse_command("result").unwrap(), Command::Result);
        assert_eq!(
            parse_command("finish 1").unwrap(),
            Command::Finish { instance_id: 1 }
        );
        assert_eq!(
            parse_command("reset 1").unwrap(),
            Command::Reset { instance_id: 1 }
        );
        assert_eq!(
            parse_command("remove 1").unwrap(),
            Command::Remove { instance_id: 1 }
        );
        assert_eq!(parse_command("exit").unwrap(), Command::Exit);
    }

    #[test]
    fn rejects_invalid_commands_and_numeric_ranges() {
        assert!(parse_command("unknown").is_err());
        assert!(parse_command("create extra").is_err());
        assert!(parse_command("add 1 40000 2").is_err());
        assert!(parse_command("add invalid 1 2").is_err());
        assert!(parse_command("mac 1 999999999999 2 3").is_err());
    }

    #[test]
    fn executes_cli_end_to_end_and_persists_configuration() {
        let path = temporary_config_path();
        let mut runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

        let mut input = io::Cursor::new(b"create\nadd 1 19 23\nresult\nstatus\nexit\n".to_vec());
        let mut output = Vec::new();

        run_cli(&mut runtime, &mut input, &mut output).unwrap();

        let output = String::from_utf8(output).unwrap();

        assert!(output.contains("N200 instance created successfully. ID: 1"));
        assert!(output.contains("Addition submitted. Task ID:"));
        assert!(output.contains("Value:        42"));
        assert!(output.contains("Active instances:     1"));
        assert!(output.contains("N200 Virtual Runtime stopped."));
        assert!(runtime.is_shutdown());
        assert!(path.exists());

        let persisted = n200_virtual_engine::PersistentConfig::load_or_default(&path).unwrap();
        assert_eq!(
            persisted.config().execution_mode,
            n200_virtual_engine::ExecutionMode::Functional
        );

        std::fs::remove_file(path).unwrap();
    }

    #[test]
    fn cli_handles_invalid_input_without_terminating_session() {
        let path = temporary_config_path();
        let mut runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

        let mut input = io::Cursor::new(b"invalid\nhelp\nexit\n".to_vec());
        let mut output = Vec::new();

        run_cli(&mut runtime, &mut input, &mut output).unwrap();

        let output = String::from_utf8(output).unwrap();

        assert!(output.contains("Unknown command"));
        assert!(output.contains("N200 VIRTUAL RUNTIME COMMANDS"));
        assert!(runtime.is_shutdown());

        std::fs::remove_file(path).unwrap();
    }

    #[test]
    fn orchestrator_executes_multiple_scalar_operations() {
        let path = temporary_config_path();
        let mut runtime = N200RuntimeOrchestrator::initialize(&path).unwrap();

        let instance_id = runtime.create_instance().unwrap();

        let add_task = runtime
            .submit_operation(instance_id, N200Operation::AddI16 { lhs: 19, rhs: 23 })
            .unwrap();

        let mul_task = runtime
            .submit_operation(instance_id, N200Operation::MulI16 { lhs: 6, rhs: 7 })
            .unwrap();

        let mut results = Vec::new();

        for _ in 0..2 {
            results.push(runtime.wait_next_result().unwrap());
        }

        let add_result = results
            .iter()
            .find(|result| result.task_id == add_task)
            .unwrap();
        let mul_result = results
            .iter()
            .find(|result| result.task_id == mul_task)
            .unwrap();
        
        assert_eq!(add_result.outcome, 
Ok(N200OperationResult::ScalarI16(42)));
        assert_eq!(mul_result.outcome, 
Ok(N200OperationResult::ScalarI16(42)));
        assert_eq!(runtime.completed_operations(instance_id).unwrap(), 2);

        runtime.finish_instance(instance_id).unwrap();
        runtime.remove_instance(instance_id).unwrap();
        runtime.shutdown();

        assert!(runtime.is_shutdown());

        std::fs::remove_file(path).unwrap();
    }
}







        
    

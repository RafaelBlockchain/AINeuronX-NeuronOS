
# AINeuronX N200 — ICS55 — 16x16
# Clock-only constraints for preliminary register-to-register STA.
#
# Top: n200_synthesis_wrapper
# Clock port: clk
# Target frequency: 75 MHz
# Period: 13.333333 ns
#
# Scope:
# - Defines only the primary clock.
# - Does not claim complete I/O timing coverage.
# - Does not add false paths or multicycle paths.
# - Does not model clock uncertainty, input delays,
#   output delays, transition limits or output loads.
#
# Reset rst_n is synchronous in the inspected RTL.
# It is intentionally NOT declared as an asynchronous false path.
#
# NOT SIGN-OFF READY.

create_clock \
    -name n200_clk \
    -period 13.333333 \
    [get_ports {clk}]


# N200 ICS55 — 16x16 — 75 MHz Constraints

## Purpose

This directory contains independent timing constraints for the
AINeuronX N200 systolic array configured as:

- Top module: `n200_synthesis_wrapper`
- RTL top: `AINeuronX_N200_SYSTOLIC_NXN`
- Array size: 16x16
- Tile count: 256
- Data width: 16 bits
- Vector lanes: 4
- Clock target: 75 MHz
- Clock period: 13.333333 ns
- Technology: ICS55 SVT

The existing STA v1 and STA v2 files are not modified.

## Files

### clock_only.sdc

Defines the primary clock on the `clk` input port.

This is an initial constraint set for preliminary
register-to-register timing analysis.

It is not a complete timing environment.

## Reset semantics

The inspected N200 core uses:

    always_ff @(posedge clk)
        if (!rst_n)

Therefore, reset is synchronous and active-low in the
inspected RTL.

This constraint package does not declare `rst_n` as an
asynchronous false path.

Reset recovery, assertion and deassertion behavior must
be considered when the complete timing environment
is prepared.

## Timing coverage limitations

The clock-only SDC intentionally does not define:

- Input delays.
- Output delays.
- Input transition times.
- Output loads.
- Clock uncertainty.
- Clock latency.
- False paths.
- Multicycle paths.
- Generated clocks.

These values must not be invented to obtain a passing
timing report.

Until interface timing assumptions are approved, reports
must identify unconstrained input and output paths.

## Validation stages

1. Confirm the synthesis top and clock port.
2. Load the selected TT or SS Liberty library.
3. Load the mapped netlist.
4. Read this SDC.
5. Confirm that the primary clock is recognized.
6. Run preliminary register-to-register timing analysis.
7. Report unconstrained paths and timing coverage.
8. Preserve tool versions, input hashes and reports.

## Acceptance boundary

A successful clock-only STA run does not establish:

- Complete I/O timing closure.
- Physical timing closure.
- Placement or routing quality.
- Clock-tree implementation.
- Parasitic-aware timing.
- DRC or LVS correctness.
- Foundry sign-off.

No RTL modification is authorized by this package.

Any RTL change requires a demonstrated defect,
reproducible evidence and separate approval.

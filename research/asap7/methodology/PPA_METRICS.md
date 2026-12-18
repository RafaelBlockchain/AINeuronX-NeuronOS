PPA Metrics and Measurement Methodology
    
AINeuronX N200 AI-NATIVE — ASAP7 Research Program

- Document: "research/asap7/methodology/PPA_METRICS.md"
- Document Version: 2.0.0
- Status: APPROVED METHODOLOGY BASELINE
- Architecture: AINeuronX N200 AI-NATIVE
- ISA Baseline: N200 ISA v2.0.0
- Technology Research Platform: ASAP7 Predictive 7nm FinFET PDK
- Research Scope: 12 Shared Research Lines + 58 N200-Specific Research Lines
- Total Research Lines: 70
- Related Protocol: "EXPERIMENT_PROTOCOL.md" v2.0.0

---

1. Purpose

This document defines the mandatory metrics, measurement conventions, calculation methods, reporting requirements, and comparison rules for the AINeuronX N200 AI-NATIVE ASAP7 research program.

Its purpose is to establish a consistent and auditable methodology for evaluating:

- Power.
- Performance.
- Area.
- Timing.
- Energy.
- Memory and register structures.
- Systolic architecture.
- Physical implementation.
- Routing and parasitic effects.
- Design rule and layout verification.

Every applicable experiment must produce measurements that are:

1. Technically identifiable.
2. Traceable to an approved RTL revision.
3. Associated with a documented implementation stage.
4. Supported by original tool reports.
5. Reproducible under documented conditions.
6. Quantitatively comparable when configurations are equivalent.
7. Explicit about assumptions and limitations.

ASAP7 measurements are predictive technology research results. They must never be represented as measurements of fabricated N200 silicon.

2. Scope and Authority

This methodology applies exclusively to the current AINeuronX N200 AI-NATIVE ASAP7 research phase.

The authorized scope consists of:

Research group| Lines
Shared research infrastructure| 12
N200-specific research| 58
Total| 70

The 12 shared lines establish reusable characterization and research infrastructure.

The 58 N200-specific lines evaluate the approved N200 architecture.

N300 AI-CONCURRENT is maintained in an independent GitHub repository and is excluded from the current execution scope.

The methodology may be reused in the future, but N300 must independently establish and validate its own measurements, configurations, baselines, and acceptance criteria.

2.1 Architectural Authority

The approved N200 architectural baseline is:

- N200 ISA v2.0.0.
- Approved N200 functional architecture.
- Approved N200 RTL baseline.
- Official reference frequency: 75 MHz.

This methodology does not authorize modifications to the ISA, functional architecture, or approved RTL behavior.

PPA optimization must preserve the approved architectural and functional behavior.

2.2 Relationship with the Experiment Protocol

"EXPERIMENT_PROTOCOL.md" v2.0.0 defines the experiment lifecycle, execution requirements, validation model, reproducibility rules, evidence management, and program closure.

This document defines the metrics and measurement methodology.

If a measurement or reporting rule appears inconsistent with the experiment protocol, the experiment protocol governs the lifecycle and engineering status classification.

3. PPA Measurement Principles

All measurements must follow these principles:

1. Identify the exact RTL revision.
2. Identify the applicable ISA version.
3. Identify the ASAP7 PDK and library revisions.
4. Record process, voltage, and temperature assumptions.
5. Identify the implementation stage.
6. Preserve original tool reports.
7. Record tool versions and configuration files.
8. Distinguish measured, estimated, calculated, and unavailable values.
9. Avoid comparisons between incompatible configurations.
10. Document uncertainty and methodological limitations.
11. Preserve failed and incomplete measurements.
12. Never substitute missing measurements with zero.
13. Never represent predictive PDK results as actual silicon measurements.
14. Never infer architectural correctness from PPA results alone.

No PPA result is valid without sufficient configuration information to interpret it.

4. Measurement Stages

Every reported PPA result must identify its implementation stage.

Stage| Name| Measurement scope
S0| RTL Analysis| Structural and logical analysis
S1| Post-Synthesis| Mapped standard-cell netlist
S2| Post-Placement| Placed cells and available physical estimates
S3| Post-Clock-Tree Synthesis| Clock distribution and associated implementation effects
S4| Post-Routing| Routed implementation and available parasitic information
S5| Post-Layout Analysis| Final available timing, area, power, and physical analysis

4.1 Stage Reporting Requirements

- S0 results must be identified as RTL-level analysis.
- S1 area must not be presented as final core area.
- S1 timing must not be presented as post-route timing.
- S2 timing must identify whether parasitics are estimated.
- S3 timing must identify the clock-tree implementation included.
- S4 timing must identify the routing and parasitic extraction methodology.
- S5 results must identify the exact analyses completed.

A metric must never be reported without its applicable stage.

4.2 Stage Completion

The following stage execution values may be used in experiment records:

- "NOT_STARTED"
- "IN_PROGRESS"
- "COMPLETED"
- "BLOCKED"
- "NOT_APPLICABLE"

These values describe stage execution only. They do not replace the experiment validation or reproducibility classifications defined by "EXPERIMENT_PROTOCOL.md".

A completed stage does not automatically establish a successful engineering validation.

5. Area Metrics

Area measurements must identify the library, cell categories, implementation stage, and tool reporting convention.

5.1 Standard Cell Area

Metric: Standard Cell Area
Unit: µm²

Standard cell area is the sum of the physical areas of mapped standard cells.

[
A_{\mathrm{cells}}=\sum_{i=1}^{N}A_i
]

Where:

- (N) is the number of mapped standard cells.
- (A_i) is the library area of cell (i).

Report the area according to the implementation tool.

Identify whether the result includes:

- Combinational cells.
- Sequential cells.
- Clock buffers.
- Timing buffers.
- Tie cells.
- Hold-fix cells.
- Other implementation cells.

Do not assume that different tools include identical cell categories.

5.2 Core Area

Metric: Core Area
Unit: µm²

Core area represents the floorplanned implementation region.

[
A_{\mathrm{core}}=W_{\mathrm{core}}\times H_{\mathrm{core}}
]

Where:

- (W_{\mathrm{core}}) is the core width.
- (H_{\mathrm{core}}) is the core height.

Standard cell area and core area must always be reported separately.

5.3 Die Area

Metric: Die Area
Unit: µm²

When a die boundary is defined, report:

[
A_{\mathrm{die}}=W_{\mathrm{die}}\times H_{\mathrm{die}}
]

Die area must not be inferred from core area without documented floorplan information.

5.4 Cell Utilization

Metric: Standard Cell Utilization
Unit: %

The nominal utilization calculation is:

[
U_{\mathrm{cells}}=
\frac{A_{\mathrm{cells}}}{A_{\mathrm{core}}}\times100
]

The report must identify the denominator and utilization definition used by the implementation tool.

If the tool excludes blockages, reserved regions, or other areas, document its exact convention.

5.5 Cell Count

Report, when available:

- Total standard cell count.
- Combinational cell count.
- Sequential cell count.
- Buffer count.
- Inverter count.
- Clock cell count.
- Tie cell count.
- Hold-fix cell count.
- Other relevant cell categories.

Cell categories must be consistent with the selected library and reporting tool.

5.6 Area Comparison

For a new implementation and a reference implementation:

[
\Delta A(%)=
\frac{A_{\mathrm{new}}-A_{\mathrm{reference}}}
{A_{\mathrm{reference}}}\times100
]

Report:

- Reference area.
- New area.
- Absolute difference.
- Percentage difference.
- Measurement stage.
- Cell categories included.

A percentage comparison is invalid when the reference area is zero or unavailable.

6. Timing and Performance Metrics

Timing results must identify the clock constraints, timing libraries, process corner, voltage, temperature, implementation stage, and analyzed path.

6.1 Clock Period

Metric: Clock Period
Unit: ns

The clock period is the timing constraint applied to the design.

[
T_{\mathrm{clock}}=\frac{1}{f_{\mathrm{clock}}}
]

When frequency is expressed in MHz:

[
T_{\mathrm{ns}}=\frac{1000}{f_{\mathrm{MHz}}}
]

Record the exact applied clock period for every frequency experiment.

6.2 Critical Path Delay

Metric: Critical Path Delay
Unit: ns

Critical path delay is the delay of the most timing-critical analyzed path under the specified constraints and analysis conditions.

Record:

- Startpoint.
- Endpoint.
- Path type.
- Cell delay.
- Net delay.
- Clock assumptions.
- Setup requirements.
- Timing stage.
- Process corner.
- Applicable clock domain.

Where available, distinguish:

- Register-to-register paths.
- Input-to-register paths.
- Register-to-output paths.
- Input-to-output paths.
- Clock-related paths.

Do not compare critical paths from different constraint configurations without explicitly documenting the differences.

6.3 Setup Slack

Metric: Setup Slack
Unit: ns

Setup slack represents the difference between required time and arrival time under the timing tool's reporting convention.

[
Slack_{\mathrm{setup}}=
T_{\mathrm{required}}-T_{\mathrm{arrival}}
]

Positive setup slack indicates that the analyzed path meets its setup requirement.

Negative setup slack indicates a setup violation.

Report:

- Worst setup slack.
- Total negative slack (TNS).
- Number of setup-violating endpoints.
- Relevant clock domain.
- Timing stage.

6.4 Hold Slack

Metric: Hold Slack
Unit: ns

Hold slack represents the margin against minimum-delay requirements.

Report:

- Worst hold slack.
- Total hold violation information available.
- Number of violating endpoints.
- Relevant clock domain.
- Whether hold repair was performed.
- Timing stage.

Setup and hold analysis must be documented separately.

6.5 Timing Violation Count

Report, where applicable:

- Setup violations.
- Hold violations.
- Unconstrained paths.
- Recovery violations.
- Removal violations.
- Other relevant timing violations.

Unconstrained paths must be identified and investigated.

A zero violation count is meaningful only when timing constraints adequately cover the intended design scope.

6.6 Maximum Estimated Frequency

Metric: Maximum Estimated Clock Frequency
Unit: MHz

For a simplified register-to-register timing relationship:

[
f_{\mathrm{max,est}}=
\frac{1000}{T_{\mathrm{required,ns}}}
]

The required period must account for the applicable timing requirements, including setup time, clock uncertainty, skew, and other relevant timing effects.

For a complete design, the reported maximum estimated frequency must be derived from the actual timing constraints and the worst relevant analyzed path.

Do not derive a guaranteed operating frequency from an isolated combinational delay.

Every maximum frequency result must be identified as an estimate under its documented analysis conditions.

6.7 Timing Comparison

For a new and reference implementation:

[
\Delta T(%)=
\frac{T_{\mathrm{new}}-T_{\mathrm{reference}}}
{T_{\mathrm{reference}}}\times100
]

Report:

- Reference delay.
- New delay.
- Absolute delay difference.
- Percentage difference.
- Setup slack difference.
- Estimated frequency difference.
- Timing violation counts.
- Implementation stage.

Lower delay does not automatically establish a valid timing improvement if constraints or analyzed paths differ.

7. N200 Frequency Evaluation

The official N200 reference frequency remains:

75 MHz

The experimental frequency targets are:

Frequency| Clock Period
75 MHz reference| 13.333333 ns
100 MHz| 10.000000 ns
150 MHz| 6.666667 ns
200 MHz| 5.000000 ns
250 MHz| 4.000000 ns
300 MHz| 3.333333 ns

Clock periods are calculated using:

[
T_{\mathrm{ns}}=\frac{1000}{f_{\mathrm{MHz}}}
]

7.1 Independent Frequency Experiments

Each frequency target must be evaluated independently.

For every target, record:

- Applied clock period.
- Worst setup slack.
- Worst hold slack.
- Critical path.
- Timing violation counts.
- Implementation stage.
- Process corner.
- Voltage assumptions.
- Temperature assumptions.
- Timing constraints.
- Tool and library versions.

7.2 Official Frequency Protection

The 75 MHz reference remains unchanged during experimental frequency exploration.

Results at 100, 150, 200, 250, or 300 MHz are experimental until separately evaluated and formally approved.

No experimental result automatically changes:

- The official reference frequency.
- The approved N200 ISA.
- The functional architecture.
- The approved RTL baseline.

An official frequency change requires separate engineering evidence, review, and authorization.

8. Power Metrics

Power measurements must identify the activity source, supply voltage, frequency, process corner, temperature, library models, implementation stage, and analysis methodology.

8.1 Dynamic Power

Metric: Dynamic Power
Unit: mW

Dynamic power is associated with circuit switching activity.

The simplified CMOS relationship is:

[
P_{\mathrm{dynamic}}=\alpha C V^2 f
]

Where:

- (\alpha) is the switching activity factor.
- (C) is effective switched capacitance.
- (V) is supply voltage.
- (f) is operating frequency.

This equation describes a simplified physical relationship. It is not a replacement for tool-based power analysis.

Record:

- Activity source.
- Switching activity assumptions.
- Supply voltage.
- Operating frequency.
- Library models.
- Power-analysis stage.
- Tool methodology.
- Workload conditions.

Identify whether activity comes from simulation, vectorless estimation, or another source.

8.2 Leakage Power

Metric: Leakage Power
Unit: mW

Leakage power represents static power consumption under the modeled process, voltage, and temperature conditions.

Report:

- Library revision.
- Process corner.
- Voltage.
- Temperature.
- Tool and model version.
- Measurement stage.

Do not compare leakage values across different corners without identifying the differences.

8.3 Clock Power

Metric: Clock Power
Unit: mW

When available, report clock-network power separately.

Identify:

- Whether clock-tree synthesis was completed.
- Clock buffer and inverter contributions.
- Clock network assumptions.
- Clock activity.
- Analysis stage.

Clock power must not be added again to a total that already includes it.

8.4 SRAM Power

Metric: SRAM Power
Unit: mW

Report memory power separately when applicable SRAM implementation and characterization models are available.

Distinguish:

- Read power.
- Write power.
- Standby power.
- Leakage power.

If no validated SRAM macro model is available, classify the measurement according to the experiment protocol and explain the limitation.

Do not substitute standard-cell estimates for an unavailable SRAM macro model without explicitly identifying the approximation.

8.5 Total Power

Metric: Total Power
Unit: mW

Total power must follow the power-analysis tool's accounting methodology.

Where dynamic and leakage components are independently reported and non-overlapping:

[
P_{\mathrm{total}}=
P_{\mathrm{dynamic}}+P_{\mathrm{leakage}}
]

Clock and memory power must not be added again if they are already included in the dynamic or leakage totals.

Document the accounting methodology and included components to prevent double counting.

8.6 Power Comparison

For equivalent configurations:

[
\Delta P(%)=
\frac{P_{\mathrm{new}}-P_{\mathrm{reference}}}
{P_{\mathrm{reference}}}\times100
]

The comparison must identify:

- Power type.
- Accounting methodology.
- Workload.
- Activity source.
- Voltage.
- Frequency.
- Temperature.
- Process corner.
- Implementation stage.

9. Energy Metrics

Energy measurements must define the operation, workload, measurement interval, power type, and execution boundary.

9.1 Energy

Metric: Energy
Unit: pJ

Energy is calculated from power and elapsed time:

[
E=P\times t
]

When power is expressed in mW and time in ns:

[
E_{\mathrm{pJ}}=
P_{\mathrm{mW}}\times t_{\mathrm{ns}}
]

The calculation is valid only when the power value represents the relevant measurement interval and the stated workload.

9.2 Energy per Operation

Metric: Energy per Operation
Unit: pJ/op

For an execution containing multiple defined operations:

[
E_{\mathrm{op}}=
\frac{P_{\mathrm{average}}\times t_{\mathrm{execution}}}
{N_{\mathrm{operations}}}
]

When using mW, ns, and a dimensionless operation count, the result is pJ/op.

Report whether the power value represents:

- Dynamic power.
- Leakage power.
- Total power.

Do not mix power definitions between compared experiments.

9.3 Operation Definition

Every energy experiment must define exactly what constitutes one operation.

Examples include:

- One scalar integer ADD.
- One scalar multiplication.
- One MAC operation.
- One vector instruction.
- One systolic processing operation.
- One completed matrix workload.

An instruction, an arithmetic operation, a MAC, and a completed workload are not necessarily equivalent units.

The operation-counting convention must be explicit.

9.4 Workload Conditions

Record:

- Input dimensions.
- Output dimensions.
- Data format.
- Number of instructions, if relevant.
- Number of arithmetic operations.
- Number of completed workloads.
- Execution cycles.
- Operating frequency.
- Activity assumptions.
- Memory traffic.
- Measurement interval.
- Power-analysis stage.

Comparisons are valid only when workloads and measurement boundaries are equivalent or appropriately normalized.

9.5 Energy Efficiency

Energy efficiency must be reported using an explicitly defined useful-work metric.

Possible units include:

- Operations/J.
- GOPS/W.
- TOPS/W.

The report must define the operation count and precision.

A higher throughput or lower energy figure must not be interpreted as an improvement unless the useful work and measurement conditions are comparable.

10. Systolic Array Metrics

The N200 research inventory includes the following configurations:

- 2×2.
- 4×4.
- 8×8.
- 16×16.
- 32×32.

Each configuration must be evaluated and documented independently.

10.1 Processing Element Count

For an (M\times N) array:

[
N_{\mathrm{PE}}=M\times N
]

For a square array:

[
N_{\mathrm{PE}}=N^2
]

The number of processing elements must correspond to the implemented configuration, not merely the intended configuration.

10.2 Required Systolic Metrics

Metric| Unit
Processing element count| PE
Standard cell area| µm²
Core area| µm²
Critical path delay| ns
Estimated maximum frequency| MHz
Dynamic power| mW
Leakage power| mW
Total power| mW
Clock power| mW, when available
Energy per workload| pJ
Throughput| Operations/s
Cell utilization| %
Routing congestion| Tool-defined % or metric

10.3 Throughput

Throughput must be calculated using the actual verified workload and implementation schedule.

[
Throughput=
\frac{N_{\mathrm{completed\ operations}}}
{t_{\mathrm{execution}}}
]

Report the result in operations/s, GOPS, or TOPS with an explicit definition of the counted operation.

Do not assume that every PE completes one operation per cycle unless the implemented architecture and workload demonstrate that behavior.

10.4 Systolic Scaling Comparisons

Compare array configurations using:

- Total standard cell area.
- Core area.
- Area per PE.
- Critical path delay.
- Timing slack.
- Estimated maximum frequency.
- Dynamic power.
- Leakage power.
- Energy per completed operation.
- Throughput.
- Routing congestion.
- Memory bandwidth.
- Interconnect constraints.

For area per PE:

[
A_{\mathrm{PE}}=
\frac{A_{\mathrm{cells}}}{N_{\mathrm{PE}}}
]

The report must identify which area measurement stage and cell categories were used.

An increase in PE count does not automatically imply a proportional increase in useful throughput.

11. Memory and Register Metrics

Memory and register experiments must report the applicable structural, timing, area, power, and bandwidth characteristics.

Required metrics include:

- Memory capacity.
- Number of banks.
- Word width.
- Read-port count.
- Write-port count.
- Access latency.
- Read and write behavior.
- Standard cell area.
- Core area, when applicable.
- Power.
- Timing.
- Clock load.
- Interconnect overhead.
- Bandwidth.
- Implementation stage.

11.1 Scalar Register File

For SRF experiments, report:

- Register count.
- Register width.
- Total logical storage capacity.
- Read-port count.
- Write-port count.
- Access latency.
- Area.
- Clock load.
- Power.
- Timing-critical paths.

11.2 Vector Register File

For VRF experiments, report:

- Register count.
- Register width.
- Total logical storage capacity.
- Read-port count.
- Write-port count.
- Access latency.
- Area.
- Clock load.
- Power.
- Timing-critical paths.

The approved 512-bit VRF architectural width must be preserved during characterization.

11.3 Mask Registers and VLEN

When applicable, report:

- Mask register count.
- Mask register width.
- Masking logic area.
- Masking logic delay.
- Mask-related power.
- VLEN width.
- VLEN control logic.
- VLEN-dependent timing.
- Relevant data-path and control-path effects.

Measurements must preserve the approved N200 architectural behavior.

11.4 Memory Bandwidth

For an interface transferring (D) bits per transfer at a rate of (f) transfers per second:

[
BW_{\mathrm{bytes/s}}=
\frac{D\times f}{8}
]

For reporting in GB/s:

[
BW_{\mathrm{GB/s}}=
\frac{D\times f}{8\times10^9}
]

The report must state whether the transfer rate assumes:

- One transfer per cycle.
- Multiple transfers per cycle.
- A particular bus protocol.
- Another documented interface behavior.

Distinguish theoretical interface bandwidth from demonstrated sustained bandwidth.

12. Arithmetic and Numeric Metrics

Applicable arithmetic experiments must report:

- Operand width.
- Result width.
- Numeric format.
- Supported operation.
- Pipeline depth.
- Latency.
- Initiation interval.
- Throughput.
- Standard cell area.
- Critical path delay.
- Dynamic power.
- Leakage power.
- Energy per operation.
- Timing violations.

12.1 Integer Arithmetic

For integer ADD, SUB, and MUL experiments, identify:

- Operand width.
- Result width.
- Signed or unsigned interpretation.
- Overflow behavior.
- Pipeline characteristics.
- Implementation stage.

12.2 Multiply-Accumulate

For MAC experiments, report:

- Operand formats.
- Accumulator width.
- Number of arithmetic operations counted.
- Pipeline latency.
- Initiation interval.
- Critical path.
- Area.
- Power.
- Energy per MAC.

The operation-counting convention must distinguish one MAC instruction from its constituent arithmetic operations where relevant.

12.3 Floating-Point and Reduced-Precision Arithmetic

Applicable N200 numeric formats include:

- FP16.
- BF16.
- FP8.
- FP32.

For each applicable format, report:

- Input format.
- Output format.
- Conversion behavior.
- Rounding assumptions.
- Supported operations.
- Pipeline depth.
- Latency.
- Throughput.
- Area.
- Timing.
- Power.
- Energy.

Results from different precision formats must not be compared without explicitly identifying the precision and workload differences.

13. Physical Design Metrics

Physical design metrics must identify the implementation stage and the actual available physical reports.

13.1 Placement

Record:

- Placed cell area.
- Core area.
- Cell utilization.
- Placement density.
- Timing estimates.
- Congestion estimates.
- Buffer insertion.
- Placement completion status.

13.2 Clock Tree

When clock-tree synthesis is applicable, record:

- Clock-tree completion status.
- Clock buffer count.
- Clock inverter count.
- Clock cell area.
- Clock power.
- Clock insertion delay.
- Clock skew.
- Clock latency.
- Timing effects.

Clock-tree results must not be presented as available before the corresponding implementation stage has been executed.

13.3 Routing

Record:

- Routing completion status.
- Metal layer usage.
- Wire length, when available.
- Routing congestion.
- DRC violations.
- Routing-related timing changes.
- Buffer insertion.
- Unrouted nets.
- Routing warnings and errors.

13.4 Parasitic Extraction

Identify the extraction methodology:

- Estimated parasitics.
- Extracted resistance.
- Extracted capacitance.
- Coupling capacitance, when available.

Report whether parasitics are:

- Pre-route estimated.
- Global-route derived.
- Detailed-route derived.
- Extracted from a completed physical layout.

Estimated and extracted parasitics must never be presented as equivalent measurements.

13.5 Design Rule Check

Metric: DRC Status

Report:

- Total violations.
- Violation categories.
- Rule identifiers.
- Unresolved violations.
- Tool version.
- Rule-deck version.
- Verification configuration.

A DRC "PASS" must be supported by the applicable rule deck and complete verification report.

13.6 Layout Versus Schematic

Metric: LVS Status

Report:

- LVS status.
- Compared netlists.
- Reference schematic or source netlist.
- Layout source.
- Tool version.
- Rule configuration.
- Unmatched elements, if any.

A successful LVS result must identify the exact design artifacts compared.

A tool invocation without a complete verification result does not establish DRC or LVS success.

14. Measurement Environment

Every PPA experiment must record the relevant measurement environment.

Parameter| Required information
Architecture| N200 AI-NATIVE
ISA version| N200 v2.0.0
RTL revision| Git commit hash
PDK| Exact ASAP7 revision
Library| Exact library identification
Library revision| Version or source identifier
Process corner| Exact corner name
Voltage| Applied voltage
Temperature| Applied temperature
Frequency| Applied clock frequency
Clock constraints| Exact constraint configuration
Tool| Name and version
Scripts| Revision or content hash
Dependencies| Versions and configuration
Measurement stage| S0–S5
Workload| Exact workload identifier
Activity source| Simulation, vectorless, or other
Power methodology| Exact analysis method

Missing information must be documented rather than inferred.

15. Result Comparison Rules

Two PPA results may be compared directly only when their relevant assumptions are equivalent.

Check:

1. Same architecture baseline.
2. Same ISA baseline.
3. Same RTL revision, unless intentionally comparing revisions.
4. Same PDK revision.
5. Compatible standard-cell library.
6. Same process corner.
7. Same voltage.
8. Same temperature.
9. Same clock constraints.
10. Same implementation stage.
11. Same tool methodology or documented equivalence.
12. Same workload and activity assumptions.
13. Same measurement definitions.

When conditions differ, classify the comparison as a configuration comparison and explicitly explain the differences.

15.1 Area Comparison

Report:

- Absolute area difference.
- Percentage area difference.
- Relevant implementation stage.
- Cell categories included.

[
\Delta A(%)=
\frac{A_{\mathrm{new}}-A_{\mathrm{reference}}}
{A_{\mathrm{reference}}}\times100
]

15.2 Timing Comparison

Report:

- Critical path delay difference.
- Setup slack difference.
- Hold slack difference.
- Estimated frequency difference.
- Timing violation counts.
- Implementation stage.

[
\Delta T(%)=
\frac{T_{\mathrm{new}}-T_{\mathrm{reference}}}
{T_{\mathrm{reference}}}\times100
]

15.3 Power Comparison

Report:

- Absolute power difference.
- Percentage power difference.
- Power type.
- Accounting methodology.
- Workload and activity assumptions.

[
\Delta P(%)=
\frac{P_{\mathrm{new}}-P_{\mathrm{reference}}}
{P_{\mathrm{reference}}}\times100
]

15.4 Energy Comparison

Report energy differences only for equivalent workloads and operation definitions.

A lower energy result must not be interpreted as improved efficiency if the compared workloads perform different amounts of useful work.

15.5 Missing and Invalid Reference Values

If the reference value is zero, unavailable, or invalid, do not calculate a percentage difference.

Report the absolute difference when mathematically valid and document why the percentage comparison cannot be performed.

16. Measurement Quality and Uncertainty

Every report must distinguish:

- Tool-reported values.
- Calculated values.
- Estimated values.
- Extracted values.
- Unavailable values.
- Invalid measurements.

Where applicable, record:

- Tool precision.
- Numerical rounding.
- Modeling limitations.
- Statistical variation.
- Sensitivity to configuration.
- Uncertainty in assumptions.
- Differences between estimated and extracted results.

Do not add unsupported precision to reported values.

A value classified as estimated must retain that classification in tables, charts, summaries, and conclusions.

A missing result must never be represented as zero.

16.1 Measurement Classification

Use the following measurement availability classifications:

- "MEASURED": Directly reported by the applicable measurement tool.
- "CALCULATED": Derived from identified input values using a documented formula.
- "ESTIMATED": Produced through a documented estimation methodology.
- "NOT_MEASURED": The measurement was not obtained.
- "NOT_AVAILABLE": The required data or model is unavailable.
- "NOT_APPLICABLE": The metric does not apply to the experiment, with technical justification.

These classifications describe measurement availability and provenance. They do not replace the experiment validation result.

17. Standard PPA Result Template

Every applicable experiment must include a result summary using the following structure.

Metric| Result| Unit| Stage| Classification
Standard cell area| TBD| µm²| TBD| TBD
Core area| TBD| µm²| TBD| TBD
Die area| TBD| µm²| TBD| TBD
Cell utilization| TBD| %| TBD| TBD
Cell count| TBD| cells| TBD| TBD
Critical path delay| TBD| ns| TBD| TBD
Maximum estimated frequency| TBD| MHz| TBD| TBD
Setup slack| TBD| ns| TBD| TBD
Hold slack| TBD| ns| TBD| TBD
Dynamic power| TBD| mW| TBD| TBD
Leakage power| TBD| mW| TBD| TBD
Clock power| TBD| mW| TBD| TBD
SRAM power| TBD| mW| TBD| TBD
Total power| TBD| mW| TBD| TBD
Energy per operation| TBD| pJ/op| TBD| TBD
Throughput| TBD| Operations/s| TBD| TBD
Routing congestion| TBD| Tool-defined| TBD| TBD
DRC| TBD| Status| TBD| TBD
LVS| TBD| Status| TBD| TBD

"TBD" is a documentation placeholder only.

It must be replaced by an actual result or an explicitly justified measurement classification before final experiment approval.

Not every experiment requires every metric. Applicability must be established by the experiment scope and documented in its experiment record.

18. PPA Acceptance Rules

PPA engineering validation must follow the status model defined in "EXPERIMENT_PROTOCOL.md" v2.0.0.

The engineering validation results are:

- "NOT_EVALUATED"
- "PASS"
- "FAIL"
- "BLOCKED"
- "NOT_APPLICABLE"

18.1 PASS

A PPA experiment may receive "PASS" only when:

1. Its measurement configuration is documented.
2. Its implementation stage is identified.
3. Applicable acceptance criteria were defined before execution.
4. Required measurements are available.
5. Original tool reports are preserved.
6. Results are internally consistent.
7. Applicable reproducibility requirements are evaluated.
8. Limitations and deviations are documented.
9. Engineering review is recorded.
10. The results satisfy the experiment's defined acceptance criteria.

A successful tool invocation alone does not establish "PASS".

18.2 FAIL

Use "FAIL" when completed and sufficiently evaluated evidence demonstrates that one or more required acceptance criteria were not satisfied.

Failed results must remain preserved and traceable.

18.3 BLOCKED

Use "BLOCKED" when an experiment cannot be completed or evaluated because of an unresolved technical, environmental, tool, library, configuration, or dependency issue.

The blocking condition must be documented.

18.4 NOT_APPLICABLE

Use "NOT_APPLICABLE" only when the metric or experiment does not apply to the defined technical scope.

A technical justification is mandatory.

Unavailable data is not automatically "NOT_APPLICABLE".

18.5 Separation of Execution, Validation, and Reproducibility

PPA experiment reporting must preserve the independent status dimensions defined in "EXPERIMENT_PROTOCOL.md" v2.0.0.

Every experiment record must report separately:

- Execution Status: whether the experiment was executed, is in progress, remains blocked, or was not started.
- Engineering Validation Result: whether the available evidence satisfies the defined engineering acceptance criteria.
- Reproducibility Classification: whether the experiment can be reproduced under the documented conditions.

These dimensions must never be merged into a single status.

A completed execution does not automatically establish a successful engineering validation.

A successful engineering validation does not automatically establish reproducibility.

A reproducible experiment does not automatically establish that its engineering result passes the acceptance criteria.

Measurement availability classifications defined in Section 16.1 are a separate dimension and must not replace any of these experiment-level classifications.

The PPA experiment summary must include all three experiment-level status fields and the applicable measurement availability classifications.

All status values must follow "EXPERIMENT_PROTOCOL.md" v2.0.0 and the applicable requirements of "REPRODUCIBILITY.md".

18.6 Limits of PPA Acceptance

A PPA "PASS" does not automatically establish:

- Architectural correctness.
- ISA conformance.
- Commercial manufacturability.
- Production readiness.
- Fabricated silicon performance.
- Guaranteed operating frequency.
- Commercial product readiness.

These require separate evidence and approval.

19. Reporting and Repository Organization

PPA results must be stored in the AINeuronX N200 AI-NATIVE research repository.

Recommended organization:

research/
└── asap7/
    ├── methodology/
    │   ├── EXPERIMENT_PROTOCOL.md
    │   ├── PPA_METRICS.md
    │   └── REPRODUCIBILITY.md
    ├── shared/
    ├── n200/
    │   ├── logic/
    │   ├── registers/
    │   ├── arithmetic/
    │   ├── systolic/
    │   ├── timing/
    │   ├── power/
    │   └── physical_design/
    └── results/
        └── n200/

Each result must be associated with its experiment ID.

Each result record must identify:

- Experiment ID.
- Research line.
- RTL revision.
- Configuration.
- Implementation stage.
- Tool versions.
- Measurement date.
- Original report locations.
- Measurement classifications.
- Engineering validation result.
- Reproducibility classification.

The final consolidated report must distinguish synthesis, placement, clock-tree, routing, and post-layout results.

Original evidence must remain preserved and traceable.

20. Official N200 PPA Reporting Policy

The following rules are mandatory:

1. 75 MHz remains the official N200 reference frequency.
2. 100, 150, 200, 250, and 300 MHz remain experimental frequency targets.
3. ASAP7 results are predictive and model-dependent.
4. Standard cell area and core area must remain separate.
5. Die area must be reported separately when available.
6. Pre-layout and post-layout timing must remain separate.
7. Estimated power must be identified as estimated.
8. Extracted parasitics must be distinguished from estimated parasitics.
9. Energy measurements must define their operation and workload.
10. Throughput measurements must use verified operation counts.
11. Physical verification claims require actual verification reports.
12. Missing measurements must never be replaced by zero.
13. No PPA result automatically changes the approved N200 architecture or ISA.
14. No N200 result establishes N300 performance.
15. No predictive ASAP7 result proves commercial silicon performance.

21. Research Limitations

ASAP7 is a predictive academic and experimental technology platform.

Its results must be interpreted within the capabilities and limitations of the available PDK, libraries, models, tools, constraints, and physical-design methodology.

ASAP7 research alone does not establish:

- Fabricated silicon performance.
- Manufacturing yield.
- Commercial manufacturability.
- Production reliability.
- Complete thermal behavior.
- Package-level performance.
- Final product power consumption.
- Commercial operating guarantees.

Any conclusion beyond the demonstrated scope of the available evidence is prohibited.

22. Final Objective

This methodology establishes a consistent, reproducible, and auditable PPA measurement framework for the AINeuronX N200 AI-NATIVE ASAP7 research program.

The objective is to produce technically defensible evidence for area, timing, power, energy, memory, arithmetic, systolic architecture, and physical design across the 70 authorized research lines.

Every N200 PPA conclusion must be supported by:

- Identifiable configurations.
- Approved architecture and RTL baselines.
- Original tool reports.
- Correctly classified measurements.
- Reproducible procedures.
- Explicit engineering review.
- Documented technical limitations.

The methodology must preserve the approved N200 ISA v2.0.0, functional architecture, and official 75 MHz reference frequency.

The N200 ASAP7 research program must be completed and formally approved before the independent N300 AI-CONCURRENT ASAP7 research phase begins.

PPA Metrics and Measurement Methodology

AINeuronX N200 AI-NATIVE — ASAP7 Research Program

Document: "research/asap7/methodology/PPA_METRICS.md"
Document Version: 1.0.0
Architecture: AINeuronX N200 AI-NATIVE
Technology Research Platform: ASAP7 Predictive 7nm FinFET PDK
Research Scope: 12 Shared Research Lines + 58 N200-Specific Research Lines

---

1. Purpose

This document defines the mandatory metrics, measurement conventions, calculation methods, reporting requirements, and comparison rules for the AINeuronX N200 AI-NATIVE ASAP7 research program.

Its purpose is to ensure that all Power, Performance, and Area (PPA) results are:

- Technically consistent.
- Reproducible.
- Quantitatively comparable.
- Traceable to a specific RTL revision.
- Associated with an identifiable implementation stage.
- Supported by original tool reports.
- Clearly distinguished from measured silicon performance.

Every applicable experiment must follow this methodology.

2. Scope

This document governs PPA measurements for:

- Shared research infrastructure.
- RTL synthesis.
- Register and memory structures.
- Arithmetic units.
- Numeric processing.
- Systolic arrays.
- Timing characterization.
- Power estimation.
- Physical implementation.

The current execution program consists of:

Research group| Lines
Shared research| 12
N200 AI-NATIVE| 58
Total| 70

N300 AI-CONCURRENT is maintained in an independent GitHub repository and is excluded from the current execution scope.

The methodology may be reused in the future, but N300 must independently validate its own measurements and acceptance criteria.

3. PPA Measurement Principles

All PPA measurements must follow these principles:

1. Identify the exact RTL revision.
2. Identify the ASAP7 library and PDK revision.
3. Record process, voltage, and temperature assumptions.
4. Identify the implementation stage.
5. Preserve original reports.
6. Record tool versions and constraints.
7. Distinguish estimates from extracted or tool-reported values.
8. Avoid comparisons between incompatible configurations.
9. Document uncertainty and methodological limitations.
10. Never represent predictive PDK results as actual silicon measurements.

No PPA value is valid without sufficient configuration information to interpret it.

4. Measurement Stages

Every PPA result must identify its measurement stage.

Stage| Description| Measurement scope
S0| RTL analysis| Structural and logical analysis
S1| Post-synthesis| Mapped standard-cell netlist
S2| Post-placement| Placed cells and estimated physical effects
S3| Post-clock-tree synthesis| Clock distribution and associated implementation effects
S4| Post-routing| Routed implementation and extracted or estimated parasitics
S5| Post-layout analysis| Final available timing, area, and power analysis

A metric must never be reported without its stage.

Stage restrictions

- S1 area must not be presented as final core area.
- S1 timing must not be presented as post-route timing.
- S2 timing must identify whether physical parasitics are estimated.
- S3 timing must account for the clock implementation available at that stage.
- S4 timing must identify the parasitic extraction methodology.
- S5 results must identify exactly which final analyses were performed.

A stage that has not been executed must be reported as NOT_RUN.

5. Area Metrics

5.1 Standard Cell Area

Metric: Standard Cell Area

Unit: µm²

Standard cell area is the sum of the physical areas of mapped standard cells.

[
A_{\text{cells}}=\sum_{i=1}^{N} A_i
]

Where:

- (N) is the number of mapped standard cells.
- (A_i) is the library area of cell (i).

Report the area according to the synthesis or physical-design tool.

Identify whether the reported value includes:

- Combinational cells.
- Sequential cells.
- Clock buffers.
- Timing buffers.
- Tie cells.
- Other implementation cells.

Do not assume that every tool includes the same cell categories.

5.2 Core Area

Metric: Core Area

Unit: µm²

Core area represents the floorplanned physical implementation region.

[
A_{\text{core}}=W_{\text{core}}\times H_{\text{core}}
]

Where:

- (W_{\text{core}}) is core width.
- (H_{\text{core}}) is core height.

Report standard cell area and core area separately.

5.3 Cell Utilization

Metric: Standard Cell Utilization

Unit: %

[
U_{\text{cells}}=
\frac{A_{\text{cells}}}{A_{\text{core}}}\times100
]

The report must identify the denominator used by the implementation tool.

If the tool uses a different utilization definition, document its exact formula.

5.4 Cell Count

Report:

- Total standard cell count.
- Combinational cell count.
- Sequential cell count.
- Buffer and inverter count.
- Other relevant cell categories.

The exact categories depend on the library and tool reporting capabilities.

6. Timing and Performance Metrics

6.1 Clock Period

Metric: Clock Period

Unit: ns

The clock period is the timing constraint applied to the design.

[
T_{\text{clock}}=\frac{1}{f_{\text{clock}}}
]

The applied clock period must be recorded for every frequency experiment.

6.2 Critical Path Delay

Metric: Critical Path Delay

Unit: ns

Critical path delay is the delay associated with the most timing-critical analyzed path under the specified constraints.

The report must identify:

- Startpoint.
- Endpoint.
- Path type.
- Cell delay.
- Net delay.
- Clock assumptions.
- Timing stage.
- Process corner.

Where available, separate:

- Register-to-register paths.
- Input-to-register paths.
- Register-to-output paths.
- Input-to-output paths.

Do not compare paths from different constraint configurations without disclosure.

6.3 Maximum Estimated Frequency

Metric: Maximum Estimated Clock Frequency

Unit: MHz

For a simplified register-to-register path, the theoretical timing-based frequency estimate is:

[
f_{\text{max,est}}=\frac{1}{T_{\text{required}}}
]

The required period must account for the applicable setup requirement and clock effects.

For a complete timing analysis, the reported maximum frequency must be derived from the actual timing constraints and worst relevant path.

Do not derive a guaranteed operating frequency from an isolated combinational path delay.

Report the result as an estimated timing capability under the documented assumptions.

6.4 Setup Slack

Metric: Setup Slack

Unit: ns

Setup slack represents the difference between required and arrival times under the timing tool's analysis convention.

Positive setup slack indicates that the analyzed path meets its setup requirement.

Negative setup slack indicates a setup violation.

Report:

- Worst setup slack.
- Total negative slack (TNS).
- Number of setup-violating endpoints.
- Relevant clock domain.

6.5 Hold Slack

Metric: Hold Slack

Unit: ns

Hold slack represents the margin against minimum-delay requirements.

Report:

- Worst hold slack.
- Total hold violation information available.
- Number of violating endpoints.
- Whether hold repair was performed.

Setup and hold analysis must be documented separately.

6.6 Timing Violation Count

Report the number of:

- Setup violations.
- Hold violations.
- Unconstrained paths.
- Other relevant timing violations.

Unconstrained paths must be identified and investigated.

A zero violation count is meaningful only when the timing constraints cover the intended design scope.

7. N200 Frequency Evaluation

The official N200 reference frequency remains:

75 MHz

The experimental frequency targets are:

Target| Clock period
75 MHz reference| 13.333333 ns
100 MHz| 10.000000 ns
150 MHz| 6.666667 ns
200 MHz| 5.000000 ns
250 MHz| 4.000000 ns
300 MHz| 3.333333 ns

Clock periods are calculated from:

[
T_{\text{ns}}=\frac{1000}{f_{\text{MHz}}}
]

Each target must be evaluated independently using documented timing constraints.

For every frequency point, record:

- Applied clock period.
- Worst setup slack.
- Worst hold slack.
- Critical path.
- Timing violations.
- Implementation stage.
- Process corner.
- Voltage and temperature assumptions.

The 75 MHz reference must remain unchanged during experimental frequency exploration.

Experimental results may support a separate future frequency decision, but they do not automatically authorize an architectural or official specification change.

8. Power Metrics

8.1 Dynamic Power

Metric: Dynamic Power

Unit: mW

Dynamic power is associated with circuit switching activity.

The simplified CMOS switching-power relationship is:

[
P_{\text{dynamic}}=\alpha C V^2 f
]

Where:

- (\alpha) is the switching activity factor.
- (C) is effective switched capacitance.
- (V) is supply voltage.
- (f) is operating frequency.

This equation is a conceptual relationship, not a replacement for tool-based power analysis.

The report must identify:

- Activity source.
- Switching activity assumptions.
- Voltage.
- Frequency.
- Library models.
- Power-analysis stage.
- Tool methodology.

8.2 Leakage Power

Metric: Leakage Power

Unit: mW

Leakage power represents static power consumption under the modeled process, voltage, and temperature conditions.

Report the applicable library and corner assumptions.

Do not compare leakage values across different corners without identifying the differences.

8.3 Clock Power

Metric: Clock Power

Unit: mW

When available, report clock-network power separately.

Identify whether the clock tree has been implemented and whether the power analysis includes its buffers and distribution network.

8.4 SRAM Power

Metric: SRAM Power

Unit: mW

Report memory power separately when the applicable SRAM implementation and characterization models are available.

Distinguish:

- Read power.
- Write power.
- Standby power.
- Leakage power.

If no validated SRAM macro model is available, mark the metric as NOT_MEASURED or NOT_APPLICABLE with an explanation.

Do not substitute standard-cell estimates for an unavailable SRAM macro model without explicitly identifying the approximation.

8.5 Total Power

Metric: Total Power

Unit: mW

The total must follow the power-analysis tool's accounting methodology.

Where the components are independently reported and non-overlapping:

[
P_{\text{total}}=
P_{\text{dynamic}}+P_{\text{leakage}}
]

Clock and memory power must not be added again if already included in the dynamic or leakage totals.

The report must document the accounting method to avoid double counting.

9. Energy Metrics

9.1 Energy per Operation

Metric: Energy per Operation

Unit: pJ/op

Energy is calculated from power and execution time.

[
E=P\times t
]

For power expressed in mW and time in ns:

[
E_{\text{pJ}}=P_{\text{mW}}\times t_{\text{ns}}
]

For an execution containing multiple operations:

[
E_{\text{op}}=
\frac{P_{\text{average}}\times t_{\text{execution}}}
{N_{\text{operations}}}
]

The report must specify whether power includes dynamic, leakage, or total power.

9.2 Operation Definition

Every energy experiment must define exactly what constitutes one operation.

Examples:

- One scalar integer ADD.
- One scalar multiplication.
- One MAC operation.
- One vector instruction.
- One systolic array workload.
- One completed matrix operation.

An instruction, an arithmetic operation, and a completed workload are not necessarily equivalent units.

9.3 Workload Conditions

Record:

- Input dimensions.
- Data format.
- Number of operations.
- Execution cycles.
- Frequency.
- Activity assumptions.
- Memory traffic.
- Power-analysis interval.

Comparisons are valid only when workloads and measurement boundaries are equivalent or appropriately normalized.

10. Systolic Array Metrics

The following configurations are included in the N200 research inventory:

- 2×2.
- 4×4.
- 8×8.
- 16×16.
- 32×32.

For every configuration, record:

Metric| Unit
Processing element count| PE
Standard cell area| µm²
Critical path delay| ns
Estimated maximum frequency| MHz
Dynamic power| mW
Leakage power| mW
Total power| mW
Clock power| mW, when available
Energy per workload| pJ
Throughput| Operations/s
Cell utilization| %
Routing congestion| %

10.1 Processing Element Count

For an M×N array:

[
N_{\text{PE}}=M\times N
]

For square configurations:

[
N_{\text{PE}}=N^2
]

10.2 Throughput

Throughput must be calculated using the actual verified workload and implementation schedule.

[
Throughput=
\frac{N_{\text{completed operations}}}
{t_{\text{execution}}}
]

Report operations/s, GOPS, or TOPS with an explicit definition of the counted operation.

Do not assume that every PE completes one operation per cycle unless the implemented architecture and workload demonstrate that behavior.

10.3 Scaling Comparisons

Compare array configurations using:

- Total area.
- Area per PE.
- Timing.
- Power.
- Energy per completed operation.
- Throughput.
- Routing congestion.
- Memory and interconnect constraints.

An increase in PE count does not automatically imply a proportional increase in useful throughput.

11. Memory and Register Metrics

Applicable experiments must report:

- Memory capacity.
- Number of banks.
- Word width.
- Access latency.
- Read and write behavior.
- Area.
- Power.
- Bandwidth.
- Timing.
- Interconnect overhead.

11.1 Register File Metrics

For SRF and VRF experiments, report:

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

For the 512-bit VRF, preserve the approved architectural width during characterization.

11.2 Memory Bandwidth

For a memory interface:

[
BW=\frac{D\times f}{8}
]

Where:

- (D) is transferred data width in bits per transfer.
- (f) is the transfer rate in transfers per second.

The report must state whether the rate assumes one transfer per cycle, multiple transfers, or another interface protocol.

Distinguish theoretical interface bandwidth from demonstrated sustained bandwidth.

12. Physical Design Metrics

12.1 Placement

Record:

- Placed cell area.
- Utilization.
- Placement density.
- Timing estimates.
- Congestion estimates.
- Buffer insertion.

12.2 Routing

Record:

- Routing completion status.
- Metal layer usage.
- Wire length, when available.
- Congestion.
- DRC violations.
- Routing-related timing changes.

12.3 Parasitics

Identify the extraction methodology:

- Estimated parasitics.
- Extracted resistance.
- Extracted capacitance.
- Coupling capacitance, when available.

Report whether parasitics are pre-route, global-route, or detailed-route derived.

12.4 DRC

Report:

- Total violations.
- Violation categories.
- Rule identifiers.
- Unresolved violations.
- Tool and rule-deck versions.

A DRC PASS must be supported by the applicable rule deck and complete verification report.

12.5 LVS

Report:

- LVS status.
- Compared netlists.
- Reference schematic or source netlist.
- Layout source.
- Tool version.
- Rule configuration.
- Unmatched elements, if any.

A successful LVS result must identify the exact design artifacts compared.

13. Measurement Environment

Every PPA report must include the following environment information:

Parameter| Required information
Architecture| N200 AI-NATIVE
RTL revision| Git commit hash
ISA version| N200 v2.0.0
PDK| ASAP7 revision
Library| Exact library identification
Process corner| Exact corner name
Voltage| Applied voltage
Temperature| Applied temperature
Frequency| Applied clock frequency
Tool| Name and version
Constraints| Configuration and revision
Measurement stage| S0–S5

Missing information must be documented rather than inferred.

14. Result Comparison Rules

Two PPA results may be compared directly only when the relevant assumptions are equivalent.

Check:

- Same architecture baseline.
- Same RTL revision, unless intentionally comparing revisions.
- Same PDK revision.
- Compatible library.
- Same process corner.
- Same voltage.
- Same temperature.
- Same clock constraints.
- Same implementation stage.
- Same workload and activity assumptions.

When conditions differ, label the comparison as a configuration comparison and explain the differences.

14.1 Area Comparison

Report:

- Absolute area difference.
- Percentage area difference.
- Relevant implementation stage.

[
\Delta A(%)=
\frac{A_{\text{new}}-A_{\text{reference}}}
{A_{\text{reference}}}\times100
]

14.2 Timing Comparison

Report:

- Critical path delay difference.
- Slack difference.
- Estimated frequency difference.
- Timing violations.

[
\Delta T(%)=
\frac{T_{\text{new}}-T_{\text{reference}}}
{T_{\text{reference}}}\times100
]

14.3 Power Comparison

Report:

[
\Delta P(%)=
\frac{P_{\text{new}}-P_{\text{reference}}}
{P_{\text{reference}}}\times100
]

Ensure the power accounting methodology is identical.

14.4 Energy Comparison

Report the energy difference for equivalent workloads and operation definitions.

A lower energy result must not be interpreted as improved efficiency if the compared workloads perform different amounts of useful work.

15. Measurement Quality and Uncertainty

Every report must distinguish:

- Tool-reported values.
- Derived values.
- Estimated values.
- Unavailable values.

Where applicable, record:

- Tool precision.
- Rounding.
- Modeling limitations.
- Statistical variation.
- Sensitivity to configuration.
- Uncertainty in assumptions.

Do not add unsupported precision to reported values.

A value reported as an estimate must retain that classification in tables, charts, and conclusions.

16. Standard PPA Result Template

Every applicable experiment must include a result summary using this structure:

Metric| Result| Unit| Stage
Standard cell area| TBD| µm²| TBD
Core area| TBD| µm²| TBD
Cell utilization| TBD| %| TBD
Cell count| TBD| cells| TBD
Critical path delay| TBD| ns| TBD
Estimated maximum frequency| TBD| MHz| TBD
Setup slack| TBD| ns| TBD
Hold slack| TBD| ns| TBD
Dynamic power| TBD| mW| TBD
Leakage power| TBD| mW| TBD
Total power| TBD| mW| TBD
Energy per operation| TBD| pJ/op| TBD
Routing congestion| TBD| %| TBD
DRC| TBD| PASS/FAIL| TBD
LVS| TBD| PASS/FAIL| TBD

TBD is a documentation placeholder only and must be replaced with an actual result or an explicitly justified status before final approval.

17. PPA Acceptance Rules

A PPA experiment may receive PASS only when:

1. Its measurement configuration is documented.
2. Its implementation stage is identified.
3. Required metrics are available.
4. Original tool reports are preserved.
5. Acceptance criteria are satisfied.
6. Results are internally consistent.
7. Applicable reproducibility requirements are met.
8. Limitations and deviations are documented.

Not every experiment requires every metric.

A metric may be marked NOT_APPLICABLE only when the experiment scope justifies that classification.

A missing measurement must not be reported as zero.

A PPA PASS does not automatically establish:

- Architectural correctness.
- ISA conformance.
- Commercial manufacturability.
- Production readiness.
- Guaranteed silicon performance.

These require separate evidence and approval.

18. Reporting and Repository Organization

PPA results must be stored in the N200 research repository.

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

The final consolidated report must distinguish synthesis, placement, clock-tree, routing, and post-layout results.

19. Official N200 PPA Reporting Policy

The following rules are mandatory:

- 75 MHz remains the official N200 reference frequency.
- 100–300 MHz remain experimental frequency targets.
- ASAP7 results are predictive and model-dependent.
- Standard cell area and core area must remain separate.
- Pre-layout and post-layout timing must remain separate.
- Estimated power must be identified as estimated.

- Energy measurements must define their operation and workload.
- Physical verification claims require actual reports.
- No result automatically changes approved N200 architecture or ISA.
- No N200 result establishes N300 performance.

20. Final Objective

This methodology establishes a consistent PPA measurement framework for the AINeuronX N200 AI-NATIVE ASAP7 research program.

The objective is to produce technically defensible area, timing, power, energy, and physical-design evidence for every applicable experiment.

Every N200 PPA conclusion must be supported by identifiable configurations, original reports, reproducible measurements, and explicit engineering review.

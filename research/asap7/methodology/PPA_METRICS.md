
# PPA Metrics and Measurement Methodology

AINeuronX N200 AI-NATIVE — ASAP7 Research Program

- Document: `research/asap7/methodology/PPA_METRICS.md`
- Document Version: 3.0.0
- Status: APPROVED METHODOLOGY BASELINE
- Architecture: AINeuronX N200 AI-NATIVE — Global Redesign
- ISA Baseline: N200 ISA v3.0.0 Proposed Baseline
- Historical ISA: N200 ISA v2.0.0
- Vector Architecture: 32 × 512-bit Architectural Vector Registers
- Target Frequency: 300 MHz
- Target Clock Period: 3.333333 ns
- Technology Research Platform: ASAP7 Predictive PDK v1.7
- Research Scope: 12 Shared Research Lines + 58 N200-Specific Research Lines
- Total N200 Research Lines: 70
- Related Protocol: `EXPERIMENT_PROTOCOL.md` v3.0.0
- Synthesis Authorization: NOT APPROVED

---

# 1. Purpose

This document defines the mandatory metrics, measurement conventions, calculation methods, reporting requirements, and comparison rules for the AINeuronX N200 AI-NATIVE ASAP7 research program.

Its purpose is to establish a consistent, auditable, and reproducible methodology for evaluating the redesigned N200 architecture.

The methodology covers:

- Power.
- Performance.
- Area.
- Timing.
- Energy.
- Scalar and vector register structures.
- Full 512-bit vector datapaths.
- Arithmetic execution.
- Tensor execution.
- Systolic architecture.
- Memory and data movement.
- Clock architecture.
- Physical implementation.
- Routing and parasitic effects.
- Design rule and layout verification.
- Workload throughput.
- Resource utilization.
- Implementation efficiency.

Every applicable experiment must produce results that are:

1. Technically identifiable.
2. Traceable to an exact architecture and RTL revision.
3. Associated with a documented ISA version.
4. Associated with an identified implementation stage.
5. Supported by original tool reports or documented calculation inputs.
6. Reproducible under documented conditions.
7. Quantitatively comparable when configurations are equivalent.
8. Explicit about assumptions and limitations.
9. Consistent with the applicable experiment acceptance criteria.
10. Within the scope of the authorization granted for the activity.

ASAP7 results are predictive technology research results.

They must never be represented as measurements of fabricated N200 silicon.

A PPA result does not independently prove architectural correctness, ISA conformance, or complete implementation.

A successful tool invocation does not independently establish a valid engineering result.

# 2. Scope and Authority

This methodology applies to the N200 AI-NATIVE ASAP7 research program.

The authorized research inventory consists of:

| Research group | Lines |
|---|---:|
| Shared research infrastructure | 12 |
| N200-specific research | 58 |
| Total N200 research inventory | 70 |

The 12 shared lines establish reusable characterization and research infrastructure.

The 58 N200-specific lines evaluate the redesigned N200 architecture and its implementation.

The methodology applies to the relevant research activities, including:

- PDK and library characterization.
- Process-corner evaluation.
- Voltage and temperature evaluation.
- Logic synthesis methodology.
- Scalar and vector register characterization.
- Full-width vector datapath evaluation.
- Arithmetic and numeric-format evaluation.
- Tensor execution.
- Systolic structures.
- Memory architecture.
- Clock and timing architecture.
- Power and energy.
- Physical design.
- Routing and parasitic extraction.
- Automated PPA evaluation.
- Benchmark infrastructure.
- Reproducibility and regression.

N300 SINGULARITY is maintained in a separate GitHub repository and is outside this document's current execution scope.

N200 results must not be used as proof of N300 correctness or performance.

A future N300 research phase must independently establish its architecture, configurations, measurement baselines, acceptance criteria, and authorization.

## 2.1 Architectural Authority

The N200 research program is authorized to redesign the historical architecture and implementation.

The current redesign direction is:

- N200 AI-NATIVE.
- Proposed N200 ISA v3.0.0.
- Full 512-bit vector architecture.
- 32 architectural vector registers.
- 512 bits per vector register.
- 64 bytes per architectural vector register.
- Full-width vector execution and data movement.
- Scalar, vector, tensor, and systolic optimization.
- 300 MHz target frequency.
- ASAP7 v1.7 predictive research platform.

The historical N200 ISA v2.0.0 and ICS55 V2 implementation remain identifiable as historical engineering references.

They are not immutable restrictions on the redesign.

Every PPA experiment must identify the actual architecture, ISA, RTL, and configuration evaluated.

A proposed architectural feature must not be represented as implemented merely because it appears in a specification.

## 2.2 Relationship with the Experiment Protocol

`EXPERIMENT_PROTOCOL.md` v3.0.0 defines:

- Experiment lifecycle.
- Execution requirements.
- Validation classifications.
- Reproducibility rules.
- Evidence management.
- Architectural change control.
- Synthesis authorization.
- Program closure.

This document defines:

- PPA metrics.
- Measurement conventions.
- Calculation methods.
- Implementation-stage distinctions.
- Result comparison rules.
- PPA reporting requirements.
- Measurement limitations.

The experiment protocol governs experiment lifecycle, authorization, and engineering status.

This document governs the technical meaning and reporting of PPA metrics.

If a measurement or reporting rule conflicts with the experiment protocol, the experiment protocol governs the lifecycle and engineering status classification.

Neither document independently grants synthesis authorization.

## 2.3 Measurement Authority and Evidence

Every reported metric must identify its evidence source.

Possible evidence sources include:

- RTL analysis.
- Simulation.
- Formal verification.
- Synthesis reports.
- Static timing analysis.
- Placement reports.
- Clock-tree reports.
- Routing reports.
- Parasitic extraction.
- Power analysis.
- Physical verification.
- Documented mathematical calculations.

The report must identify which source supports each result.

A value copied from a report must retain its original measurement stage and classification.

A calculated value must identify the inputs and formula.

An estimated value must identify the estimation methodology and assumptions.

## 2.4 Synthesis Authorization Boundary

The N200 redesign authorization does not automatically authorize synthesis.

The current synthesis authorization state is:

`NOT APPROVED`

Before synthesis-derived PPA experiments may execute, the applicable PDK, library, license, toolchain, RTL, constraint, and verification qualifications must be completed.

An explicit synthesis authorization must be recorded.

Before authorization, permitted work may include:

- Architectural analysis.
- RTL development.
- Functional simulation.
- Non-synthesis structural analysis.
- PDK provenance audits.
- Library inventory.
- Toolchain qualification.
- Methodology preparation.
- Documentation.
- Experiment configuration preparation.

Synthesis-derived metrics must not be presented as actual results when synthesis has not been authorized and executed.

A missing measurement must be classified explicitly.

# 3. PPA Measurement Principles

All measurements must follow these principles:

1. Identify the exact N200 architecture baseline.
2. Identify the applicable ISA version.
3. Identify the exact RTL revision.
4. Identify the ASAP7 PDK and library revisions.
5. Record process, voltage, and temperature assumptions.
6. Identify the implementation stage.
7. Preserve original tool reports.
8. Record tool versions and configuration files.
9. Distinguish measured, calculated, estimated, and unavailable values.
10. Avoid comparisons between incompatible configurations.
11. Document uncertainty and methodological limitations.
12. Preserve failed and incomplete measurements.
13. Never substitute missing measurements with zero.
14. Never represent predictive PDK results as actual silicon measurements.
15. Never infer architectural correctness from PPA results alone.
16. Never claim timing closure from a clock constraint alone.
17. Never claim full 512-bit execution from an interface declaration alone.
18. Never compare different workloads without documenting the operation-counting convention.
19. Never claim physical verification without corresponding evidence.
20. Never present an unauthorized synthesis result as an approved research result.

No PPA result is valid without sufficient configuration information to interpret it.

## 3.1 Metric Provenance

Each metric must identify:

- Metric name.
- Numeric value, if available.
- Unit.
- Measurement stage.
- Classification.
- Source report or calculation.
- Tool and version, where applicable.
- Configuration.
- Relevant operating conditions.
- Timestamp or execution attempt.
- Limitations.

The metric provenance must permit an independent reviewer to understand how the value was obtained.

## 3.2 Metric Applicability

Not every experiment requires every PPA metric.

Applicability must be defined by the experiment scope.

For example:

- RTL functional verification does not automatically require standard-cell area.
- A synthesis experiment requires applicable mapped-cell metrics.
- A placement experiment requires applicable placement metrics.
- A routed experiment requires applicable routing and parasitic information.
- A power experiment requires a defined power-analysis method and relevant activity assumptions.
- A vector experiment requires the effective width and workload definition.

A metric that does not apply must be classified with a documented reason.

A metric that applies but has not been obtained must not be classified as NOT_APPLICABLE.

## 3.3 PPA Is Not Architectural Verification

PPA results characterize implementation cost and performance under specified conditions.

They do not prove:

- ISA correctness.
- Instruction semantic correctness.
- Register architectural correctness.
- Complete 512-bit behavior.
- Correct masking.
- Correct tail handling.
- Memory correctness.
- Tensor correctness.
- Systolic functional correctness.
- Runtime compatibility.
- Compiler compatibility.

Those properties require separate verification evidence.

PPA results must be associated with an implementation whose functional and structural verification status is independently documented.

# 4. Measurement Stages

Every reported PPA result must identify its implementation stage.

The following stage model is used throughout the N200 research program.

| Stage | Name | Measurement scope |
|---|---|---|
| S0 | RTL Analysis | RTL-level structural and logical analysis |
| S1 | Post-Synthesis | Technology-mapped standard-cell netlist |
| S2 | Post-Placement | Placed cells and available physical estimates |
| S3 | Post-Clock-Tree Synthesis | Clock distribution and associated implementation effects |
| S4 | Post-Routing | Routed implementation and available parasitic information |
| S5 | Post-Layout Analysis | Final available timing, area, power, and physical analysis |

These stages describe implementation maturity, not experiment validation status.

A stage result must not be reported as evidence from a later stage.

## 4.1 Stage Reporting Requirements

- S0 results must be identified as RTL-level analysis.
- S1 area must not be presented as final core area.
- S1 timing must not be presented as post-route timing.
- S2 timing must identify whether parasitics are estimated.
- S3 timing must identify the clock-tree implementation included.
- S4 timing must identify the routing and parasitic extraction methodology.
- S5 results must identify the exact analyses completed.

A metric must never be reported without its applicable stage.

## 4.2 Stage Completion

The following stage execution values may be used:

- `NOT_STARTED`
- `IN_PROGRESS`
- `COMPLETED`
- `BLOCKED`
- `NOT_APPLICABLE`

These values describe stage execution only.

They do not replace:

- Execution Status.
- Engineering Validation Result.
- Reproducibility Classification.
- Authorization Status.

A completed stage does not automatically establish successful engineering validation.

## 4.3 Stage Evidence

Each stage must preserve its own evidence.

| Stage | Typical evidence |
|---|---|
| S0 | RTL analysis, elaboration, structural reports |
| S1 | Mapped netlist, synthesis logs, area and timing reports |
| S2 | Placement reports, utilization, estimated timing |
| S3 | Clock-tree reports, skew, insertion delay, timing |
| S4 | Routing reports, congestion, parasitic information |
| S5 | Final available timing, area, power, DRC, LVS, and physical reports |

Evidence availability depends on the executed flow.

Do not assume that a report exists merely because a stage is named in the experiment plan.

## 4.4 Cross-Stage Comparison

When comparing results from different stages, identify the comparison as a stage-transition analysis.

For example:

- S1 versus S2: synthesis-to-placement comparison.
- S2 versus S3: placement-to-clock-tree comparison.
- S3 versus S4: clock-tree-to-routing comparison.
- S4 versus S5: routed-to-final-analysis comparison.

A stage-transition comparison must explain which implementation effects changed.

Do not describe differences between stages as an optimization improvement unless the experiment demonstrates that interpretation.

# 5. Area Metrics

Area measurements must identify:

- Library.
- Cell categories.
- Implementation stage.
- Tool reporting convention.
- Relevant floorplan configuration.
- Macro inclusion or exclusion.
- Physical region definition.

## 5.1 Standard Cell Area

Metric: Standard Cell Area

Unit: µm²

Standard cell area is the sum of the physical areas of mapped standard cells.

\[
A_{\mathrm{cells}}=\sum_{i=1}^{N}A_i
\]

Where:

- \(N\) is the number of included standard cells.
- \(A_i\) is the library area of cell \(i\).

Report the area according to the implementation tool.

Identify whether the result includes:

- Combinational cells.
- Sequential cells.
- Clock buffers.
- Timing buffers.
- Tie cells.
- Hold-fix cells.
- Inverters.
- Other implementation cells.

Do not assume that different tools include identical cell categories.

## 5.2 Core Area

Metric: Core Area

Unit: µm²

Core area represents the floorplanned implementation region.

\[
A_{\mathrm{core}}=W_{\mathrm{core}}\times H_{\mathrm{core}}
\]

Where:

- \(W_{\mathrm{core}}\) is the core width.
- \(H_{\mathrm{core}}\) is the core height.

Standard cell area and core area must always be reported separately.

Core area must identify:

- Floorplan dimensions.
- Utilization target.
- Placement blockages.
- Reserved regions.
- Macro regions.
- Applicable tool conventions.

## 5.3 Die Area

Metric: Die Area

Unit: µm²

When a die boundary is defined, report:

\[
A_{\mathrm{die}}=W_{\mathrm{die}}\times H_{\mathrm{die}}
\]

Die area must not be inferred from core area without documented floorplan information.

The report must identify whether the result includes:

- Core region.
- I/O region.
- Peripheral region.
- Other defined die regions.

## 5.4 Cell Utilization

Metric: Standard Cell Utilization

Unit: %

The nominal utilization calculation is:

\[
U_{\mathrm{cells}}=
\frac{A_{\mathrm{cells}}}{A_{\mathrm{core}}}\times100
\]

The report must identify the denominator and utilization definition used by the implementation tool.

If the tool excludes blockages, reserved regions, macros, or other areas, document its exact convention.

Do not compare utilization values without confirming that their denominators and reporting conventions are compatible.

## 5.5 Cell Count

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

A cell count is not an area measurement.

Both metrics should be reported when they are relevant and available.

## 5.6 Macro Area

Metric: Macro Area

Unit: µm²

When memory macros or other hard macros are present, report their area separately.

Identify:

- Macro count.
- Macro type.
- Macro dimensions.
- Macro area.
- Library or abstract source.
- Placement status.
- Whether macro area is included in the reported core or die area.

Do not silently include or exclude macro area in a standard-cell area comparison.

## 5.7 Area Comparison

For a new implementation and a reference implementation:

\[
\Delta A(\%)=
\frac{A_{\mathrm{new}}-A_{\mathrm{reference}}}
{A_{\mathrm{reference}}}\times100
\]

Report:

- Reference area.
- New area.
- Absolute difference.
- Percentage difference.
- Measurement stage.
- Cell categories included.
- Macro inclusion.
- Configuration differences.

A percentage comparison is invalid when the reference area is zero or unavailable.

A lower area result is not automatically an engineering improvement if the implementation has reduced functionality, narrower datapaths, missing features, or different constraints.

# 6. Timing and Performance Metrics

Timing results must identify:

- Clock constraints.
- Timing libraries.
- Process corner.
- Voltage.
- Temperature.
- Implementation stage.
- Analyzed path.
- Clock domain.
- Parasitic assumptions.
- Tool and version.

The N200 target frequency is 300 MHz.

The nominal corresponding clock period is 3.333333 ns.

The target is an engineering objective, not an assumed achieved operating frequency.

## 6.1 Clock Period

Metric: Clock Period

Unit: ns

The clock period is the timing constraint applied to the design.

\[
T_{\mathrm{clock}}=\frac{1}{f_{\mathrm{clock}}}
\]

When frequency is expressed in MHz:

\[
T_{\mathrm{ns}}=\frac{1000}{f_{\mathrm{MHz}}}
\]

For the N200 target:

\[
T_{\mathrm{ns}}=\frac{1000}{300}=3.333333\ \mathrm{ns}
\]

Record the exact applied clock period for every frequency experiment.

The clock period is a constraint.

It is not itself a measured circuit delay.

## 6.2 Critical Path Delay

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
- Parasitic assumptions.

Where available, distinguish:

- Register-to-register paths.
- Input-to-register paths.
- Register-to-output paths.
- Input-to-output paths.
- Clock-related paths.
- Memory interface paths.
- Vector datapath paths.
- Tensor execution paths.
- Systolic interconnect paths.

Do not compare critical paths from different constraint configurations without explicitly documenting the differences.

## 6.3 Setup Slack

Metric: Setup Slack

Unit: ns

Setup slack represents the difference between required time and arrival time under the timing tool's reporting convention.

\[
Slack_{\mathrm{setup}}=
T_{\mathrm{required}}-T_{\mathrm{arrival}}
\]

Positive setup slack indicates that the analyzed path meets its setup requirement.

Negative setup slack indicates a setup violation.

Report:

- Worst setup slack.
- Total negative slack (TNS).
- Number of setup-violating endpoints.
- Relevant clock domain.
- Timing stage.
- Applicable clock uncertainty.
- Applicable clock skew.

## 6.4 Hold Slack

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

A positive setup slack does not establish that hold requirements are satisfied.

## 6.5 Timing Violation Count

Report, where applicable:

- Setup violations.
- Hold violations.
- Unconstrained paths.
- Recovery violations.
- Removal violations.
- Maximum transition violations.
- Maximum capacitance violations.
- Maximum fanout violations.
- Other relevant timing violations.

Unconstrained paths must be identified and investigated.

A zero violation count is meaningful only when timing constraints adequately cover the intended design scope.

## 6.6 Maximum Estimated Frequency

Metric: Maximum Estimated Clock Frequency

Unit: MHz

For a simplified register-to-register timing relationship:

\[
f_{\mathrm{max,est}}=
\frac{1000}{T_{\mathrm{required,ns}}}
\]

The required period must account for applicable timing requirements, including:

- Data path delay.
- Setup time.
- Clock uncertainty.
- Clock skew.
- Clock-to-Q delay.
- Other relevant timing effects.

For a complete design, the reported maximum estimated frequency must be derived from the actual timing constraints and the worst relevant analyzed path.

Do not derive a guaranteed operating frequency from an isolated combinational delay.

Every maximum frequency result must be identified as an estimate under its documented analysis conditions.

## 6.7 Timing Comparison

For a new and reference implementation:

\[
\Delta T(\%)=
\frac{T_{\mathrm{new}}-T_{\mathrm{reference}}}
{T_{\mathrm{reference}}}\times100
\]

Report:

- Reference delay.
- New delay.
- Absolute delay difference.
- Percentage difference.
- Setup slack difference.
- Hold slack difference.
- Estimated frequency difference.
- Timing violation counts.
- Implementation stage.
- Relevant constraints.

Lower delay does not automatically establish a valid timing improvement if constraints, analyzed paths, functionality, or implementation stages differ.

## 6.8 Timing Closure Classification

Timing closure must be reported as a separate engineering conclusion.

Use the applicable experiment validation classifications.

A timing closure claim requires:

1. Identified clock constraints.
2. Complete relevant timing analysis.
3. Applicable setup analysis.
4. Applicable hold analysis.
5. Identified process, voltage, and temperature conditions.
6. Documented implementation stage.
7. Required parasitic assumptions or extraction evidence.
8. No unresolved violations within the declared timing scope.
9. Engineering review.

A 300 MHz clock constraint alone does not demonstrate 300 MHz timing closure.

Pre-layout timing feasibility must not be described as post-route timing closure.


# 7. N200 Frequency Evaluation

The N200 design target frequency is:

`300 MHz`

The corresponding nominal clock period is:

`3.333333 ns`

The frequency target applies to the redesigned N200 architecture.

The historical 75 MHz reference frequency is retained only as historical implementation information.

It is not the active N200 redesign target.

## 7.1 Frequency Evaluation Points

The principal N200 frequency evaluation point is:

| Frequency | Clock period | Classification |
|---|---:|---|
| 300 MHz | 3.333333 ns | Primary design target |

Additional frequency points may be evaluated when useful for characterization, timing-margin analysis, or design exploration.

Every additional point must be identified as an experimental configuration.

The existence of an evaluation point does not imply that the design has achieved that frequency.

## 7.2 Independent Frequency Experiments

Every frequency experiment must record:

- Applied clock period.
- Worst setup slack.
- Worst hold slack.
- Critical path.
- Timing violation counts.
- Implementation stage.
- Process corner.
- Voltage assumptions.
- Temperature assumptions.
- Clock uncertainty.
- Clock skew assumptions.
- Timing constraints.
- Tool and library versions.
- Parasitic assumptions.

The experiment must identify whether the result is:

- RTL-level estimate.
- Post-synthesis timing.
- Post-placement timing.
- Post-clock-tree timing.
- Post-route timing.
- Post-layout timing analysis.

## 7.3 Frequency Calculation

Clock period and frequency are related by:

\[
T_{\mathrm{ns}}=\frac{1000}{f_{\mathrm{MHz}}}
\]

For the 300 MHz target:

\[
T_{\mathrm{ns}}=\frac{1000}{300}
=3.333333\ \mathrm{ns}
\]

When deriving frequency from an analyzed period:

\[
f_{\mathrm{MHz}}=\frac{1000}{T_{\mathrm{ns}}}
\]

The period used in the calculation must be the actual relevant timing result, not merely the applied clock constraint.

## 7.4 Timing Margin

Where applicable, report timing margin relative to the target clock period.

The report must identify:

- Target period.
- Analyzed critical path.
- Required time.
- Arrival time.
- Setup slack.
- Clock uncertainty.
- Clock skew.
- Implementation stage.

A positive slack result must be interpreted within the analyzed timing scope.

Unconstrained paths and unmodeled interfaces must not be silently excluded from a full-design timing claim.

## 7.5 Official Frequency Policy

The active N200 redesign objective is 300 MHz.

No 300 MHz achievement claim may be made without the applicable timing evidence.

The final research report must distinguish:

- 300 MHz design target.
- Applied clock constraint.
- Estimated maximum frequency.
- Timing feasibility.
- Timing closure.
- Validated operating frequency.

A design that satisfies pre-layout timing but fails post-route timing must not be reported as having achieved the target.

A change to the design target requires documented engineering review and approval.

# 8. Power Metrics

Power measurements must identify:

- Activity source.
- Supply voltage.
- Frequency.
- Process corner.
- Temperature.
- Library models.
- Implementation stage.
- Analysis methodology.
- Workload.
- Power accounting convention.

Power values derived from predictive libraries and tools must be identified as estimates.

They must not be represented as actual fabricated-silicon measurements.

## 8.1 Dynamic Power

Metric: Dynamic Power

Unit: mW

Dynamic power is associated with circuit switching activity.

The simplified CMOS relationship is:

\[
P_{\mathrm{dynamic}}=\alpha C V^2 f
\]

Where:

- \(\alpha\) is the switching activity factor.
- \(C\) is effective switched capacitance.
- \(V\) is supply voltage.
- \(f\) is operating frequency.

This equation describes a simplified physical relationship.

It is not a replacement for tool-based power analysis.

Record:

- Activity source.
- Switching activity assumptions.
- Supply voltage.
- Operating frequency.
- Library models.
- Power-analysis stage.
- Tool methodology.
- Workload conditions.
- Clock activity.
- Memory activity.
- Vector and tensor activity, where applicable.

Identify whether activity comes from:

- Simulation-derived switching activity.
- Vectorless estimation.
- Statistical activity assumptions.
- Another documented source.

Do not compare dynamic power results obtained from incompatible activity assumptions without explicit normalization.

## 8.2 Leakage Power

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
- Included cell categories.

Do not compare leakage values across different corners without identifying the differences.

## 8.3 Clock Power

Metric: Clock Power

Unit: mW

When available, report clock-network power separately.

Identify:

- Whether clock-tree synthesis was completed.
- Clock buffer and inverter contributions.
- Clock network assumptions.
- Clock activity.
- Clock frequency.
- Clock insertion characteristics.
- Analysis stage.

Clock power must not be added again to a total that already includes it.

Before clock-tree synthesis, any clock-power result must be identified as an estimate or a pre-CTS model.

## 8.4 SRAM and Memory Power

Metric: SRAM and Memory Power

Unit: mW

Report memory power separately when applicable memory implementation and characterization models are available.

Distinguish:

- Read power.
- Write power.
- Standby power.
- Leakage power.
- Access frequency.
- Banking activity.
- Port activity.
- Memory capacity.
- Operating voltage.
- Temperature.

Identify the memory model:

- Characterized SRAM macro.
- Predictive memory model.
- Standard-cell-based memory implementation.
- RTL-level estimate.
- Other documented implementation.

If no validated SRAM macro model is available, classify the measurement according to the experiment protocol and explain the limitation.

Do not substitute standard-cell estimates for an unavailable SRAM macro model without explicitly identifying the approximation.

## 8.5 Register File Power

Report applicable register-file power separately when the analysis methodology supports it.

For scalar and vector register structures, identify:

- Register count.
- Register width.
- Read activity.
- Write activity.
- Port count.
- Clock activity.
- Data switching assumptions.
- Access frequency.
- Implementation model.
- Analysis stage.

For the N200 vector register architecture, the target configuration is 32 registers of 512 bits each.

The power analysis must identify whether the complete architectural width is represented in the evaluated implementation.

A reduced-width model must not be presented as the power of the full 512-bit architecture.

## 8.6 Total Power

Metric: Total Power

Unit: mW

Total power must follow the power-analysis tool's accounting methodology.

Where dynamic and leakage components are independently reported and non-overlapping:

\[
P_{\mathrm{total}}=
P_{\mathrm{dynamic}}+P_{\mathrm{leakage}}
\]

Clock and memory power must not be added again if they are already included in the dynamic or leakage totals.

Document:

- Accounting methodology.
- Included components.
- Excluded components.
- Whether clock power is included.
- Whether memory power is included.
- Whether leakage is included.
- Whether the result is estimated or measured.

Double counting must be avoided.

## 8.7 Power Density

Metric: Power Density

Unit: mW/mm²

When meaningful physical area is available:

\[
D_{\mathrm{power}}=
\frac{P_{\mathrm{total}}}{A_{\mathrm{reference}}}
\]

Where \(A_{\mathrm{reference}}\) must be explicitly defined.

Possible reference areas include:

- Standard-cell area.
- Core area.
- Die area.

The selected denominator must be identified.

Power density values calculated with different area definitions are not directly comparable.

## 8.8 Power Comparison

For equivalent configurations:

\[
\Delta P(\%)=
\frac{P_{\mathrm{new}}-P_{\mathrm{reference}}}
{P_{\mathrm{reference}}}\times100
\]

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
- Area and configuration differences.

A lower power value does not automatically indicate a better implementation if useful throughput, precision, or functionality has been reduced.

# 9. Energy Metrics

Energy measurements must define:

- Operation.
- Workload.
- Measurement interval.
- Power type.
- Execution boundary.
- Number of completed operations.
- Operating conditions.
- Calculation method.

## 9.1 Energy

Metric: Energy

Unit: pJ

Energy is calculated from power and elapsed time:

\[
E=P\times t
\]

When power is expressed in mW and time in ns:

\[
E_{\mathrm{pJ}}=
P_{\mathrm{mW}}\times t_{\mathrm{ns}}
\]

The calculation is valid only when the power value represents the relevant measurement interval and workload.

If power varies over time, use an appropriate integration or averaging methodology and document it.

## 9.2 Energy per Operation

Metric: Energy per Operation

Unit: pJ/op

For an execution containing multiple defined operations:

\[
E_{\mathrm{op}}=
\frac{P_{\mathrm{average}}\times t_{\mathrm{execution}}}
{N_{\mathrm{operations}}}
\]

When using mW, ns, and a dimensionless operation count, the result is pJ/op.

Report whether the power value represents:

- Dynamic power.
- Leakage power.
- Total power.

Do not mix power definitions between compared experiments.

## 9.3 Operation Definition

Every energy experiment must define exactly what constitutes one operation.

Examples include:

- One scalar integer ADD.
- One scalar multiplication.
- One MAC instruction.
- One vector instruction.
- One vector element operation.
- One tensor instruction.
- One systolic processing operation.
- One completed matrix workload.
- One completed inference workload.

An instruction, an arithmetic operation, a MAC, and a completed workload are not necessarily equivalent units.

The operation-counting convention must be explicit.

For MAC-based workloads, identify whether one MAC is counted as:

- One MAC operation.
- One multiplication plus one addition.
- Another explicitly defined convention.

The same convention must be used across compared results.

## 9.4 Workload Conditions

Record:

- Input dimensions.
- Output dimensions.
- Data format.
- Precision.
- Number of instructions, if relevant.
- Number of arithmetic operations.
- Number of completed workloads.
- Execution cycles.
- Operating frequency.
- Activity assumptions.
- Memory traffic.
- Measurement interval.
- Power-analysis stage.
- Initialization overhead.
- Data movement overhead.
- Synchronization overhead, where applicable.

Comparisons are valid only when workloads and measurement boundaries are equivalent or appropriately normalized.

## 9.5 Energy Efficiency

Energy efficiency must be reported using an explicitly defined useful-work metric.

Possible units include:

- Operations/J.
- GOPS/W.
- TOPS/W.
- Inferences/J.
- Completed workloads/J.

The report must define the operation count, precision, and workload.

A higher throughput or lower energy figure must not be interpreted as an improvement unless useful work and measurement conditions are comparable.

## 9.6 Energy Boundary

Every energy experiment must define what is included in the measurement boundary.

Possible boundaries include:

- Compute unit only.
- Compute unit plus local register files.
- Compute unit plus local memory.
- Full accelerator subsystem.
- Complete N200 implementation scope.

A compute-only estimate must not be presented as total-system energy.

If data movement, memory, clock distribution, or control logic is excluded, identify the exclusion.

# 10. Systolic Array Metrics

The N200 research program evaluates systolic architecture configurations as part of the redesigned compute system.

Each configuration must be evaluated and documented independently.

Representative configurations include:

- 2×2.
- 4×4.
- 8×8.
- 16×16.
- 32×32.

These configurations are experimental structures, not automatic proof of equivalent implementation completeness.

## 10.1 Processing Element Count

For an \(M\times N\) array:

\[
N_{\mathrm{PE}}=M\times N
\]

For a square array:

\[
N_{\mathrm{PE}}=N^2
\]

The number of processing elements must correspond to the implemented configuration, not merely the intended configuration.

Report:

- Configured PE count.
- Implemented PE count.
- Active PE count.
- Disabled or unused PE count.
- PE architecture.
- Numeric precision.
- Data width.
- Interconnect organization.

## 10.2 Required Systolic Metrics

| Metric | Unit |
|---|---|
| Processing element count | PE |
| Standard cell area | µm² |
| Core area | µm² |
| Critical path delay | ns |
| Estimated maximum frequency | MHz |
| Dynamic power | mW |
| Leakage power | mW |
| Total power | mW |
| Clock power | mW, when available |
| Energy per workload | pJ |
| Throughput | Operations/s |
| Cell utilization | % |
| Routing congestion | Tool-defined metric |
| Interconnect delay | ns, when available |
| Memory bandwidth | GB/s |

## 10.3 Throughput

Throughput must be calculated using the actual verified workload and implementation schedule.

\[
Throughput=
\frac{N_{\mathrm{completed\ operations}}}
{t_{\mathrm{execution}}}
\]

Report the result in operations/s, GOPS, or TOPS with an explicit definition of the counted operation.

Do not assume that every PE completes one operation per cycle unless the implemented architecture and workload demonstrate that behavior.

The report must identify:

- Precision.
- PE count.
- Active PE count.
- Clock frequency.
- Pipeline latency.
- Initiation interval.
- Data availability.
- Memory bandwidth.
- Workload dimensions.
- Operation-counting convention.

## 10.4 Systolic Scaling Comparisons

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
- Utilization.

For area per PE:

\[
A_{\mathrm{PE}}=
\frac{A_{\mathrm{cells}}}{N_{\mathrm{PE}}}
\]

The report must identify the area measurement stage and cell categories used.

An increase in PE count does not automatically imply a proportional increase in useful throughput.

Scaling may be limited by memory bandwidth, routing congestion, clock distribution, data availability, or timing.

## 10.5 Systolic Workload Comparability

Comparisons must identify:

- Matrix dimensions.
- Input and output formats.
- Accumulator format.
- Workload size.
- Operation count.
- Data reuse.
- Memory traffic.
- Number of active PEs.
- Execution schedule.
- Initialization overhead.
- Completion criteria.

Do not compare theoretical peak throughput against measured sustained throughput without explicitly distinguishing the two.

# 11. Memory and Register Metrics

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
- Memory technology or implementation model.

## 11.1 Scalar Register File

For scalar register file (SRF) experiments, report:

- Architectural register count.
- Register width.
- Total logical storage capacity.
- Read-port count.
- Write-port count.
- Access latency.
- Read and write timing.
- Area.
- Clock load.
- Power.
- Timing-critical paths.
- Implementation model.

Distinguish architectural state capacity from physical implementation area.

## 11.2 Vector Register File

For vector register file (VRF) experiments, the N200 architectural target is:

- 32 vector registers.
- 512 bits per register.
- 64 bytes per register.
- 16,384 total architectural storage bits.
- 2,048 bytes of aggregate vector register capacity.

The following identity must hold for the target configuration:

\[
32\times512=16,384\ \mathrm{bits}
\]

Report:

- Register count.
- Register width.
- Total logical storage capacity.
- Read-port count.
- Write-port count.
- Access latency.
- Read and write bandwidth.
- Area.
- Clock load.
- Power.
- Timing-critical paths.
- Physical implementation model.
- Implementation stage.

The 512-bit architectural width must be preserved during characterization.

A reduced-width implementation must be identified as a partial or experimental configuration.

It must not be reported as the PPA of the complete N200 vector register architecture.

## 11.3 Vector Register Access and Bandwidth

A full-width vector register contains 64 bytes.

When one complete register is transferred per access, the nominal data quantity is:

\[
D_{\mathrm{vector}}=64\ \mathrm{bytes}
\]

For \(R\) complete vector transfers per second:

\[
BW_{\mathrm{vector}}=64\times R
\]

Report whether the actual implementation supports:

- One full-width read per cycle.
- Multiple full-width reads per cycle.
- One full-width write per cycle.
- Multiple full-width writes per cycle.
- Partial-width access.
- Banked access.
- Multi-cycle access.

These are implementation properties and must be supported by the actual design evidence.

Do not infer port bandwidth solely from the architectural register width.

## 11.4 Mask Registers and VLEN

When applicable, report:

- Mask register count.
- Mask register width.
- Masking logic area.
- Masking logic delay.
- Mask-related power.
- VLEN width.
- VLEN control logic.
- VLEN-dependent timing.
- Active-lane control.
- Data-path and control-path effects.

Measurements must preserve the applicable N200 architectural behavior.

## 11.5 Memory Capacity and Banking

For memory experiments, report:

- Total capacity.
- Bank count.
- Capacity per bank.
- Word width.
- Depth.
- Port organization.
- Access latency.
- Banking conflicts.
- Inter-bank interconnect.
- Address mapping.
- Memory model.
- Physical implementation.

If memory is implemented using standard cells instead of a characterized memory macro, identify that implementation explicitly.

## 11.6 Memory Bandwidth

For an interface transferring \(D\) bits per transfer at a rate of \(f\) transfers per second:

\[
BW_{\mathrm{bytes/s}}=
\frac{D\times f}{8}
\]

For reporting in GB/s:

\[
BW_{\mathrm{GB/s}}=
\frac{D\times f}{8\times10^9}
\]

The report must state whether the transfer rate assumes:

- One transfer per cycle.
- Multiple transfers per cycle.
- A particular bus protocol.
- Burst operation.
- A particular number of active channels.
- Another documented interface behavior.

Distinguish theoretical interface bandwidth from demonstrated sustained bandwidth.

## 11.7 Memory Energy

Where available, report:

- Energy per read.
- Energy per write.
- Energy per transferred byte.
- Energy per vector load.
- Energy per vector store.
- Energy per completed workload.

Identify whether the energy includes:

- Memory array.
- Address generation.
- Control logic.
- Interconnect.
- Register staging.
- Clock distribution.

Do not combine memory energy with compute energy without defining the measurement boundary.

# 12. Arithmetic and Numeric Metrics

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
- Implementation stage.

## 12.1 Integer Arithmetic

For integer ADD, SUB, MUL, and related experiments, identify:

- Operand width.
- Result width.
- Signed or unsigned interpretation.
- Overflow behavior.
- Pipeline characteristics.
- Latency.
- Initiation interval.
- Implementation stage.

The measured configuration must identify whether the operation is scalar or vector.

A vector operation must identify the element width and number of active lanes.

## 12.2 Multiply-Accumulate

For MAC experiments, report:

- Operand formats.
- Operand widths.
- Accumulator width.
- Number of arithmetic operations counted.
- Pipeline latency.
- Initiation interval.
- Critical path.
- Area.
- Power.
- Energy per MAC.
- Saturation or overflow behavior, where applicable.

The operation-counting convention must distinguish one MAC instruction from its constituent arithmetic operations where relevant.

## 12.3 Floating-Point and Reduced-Precision Arithmetic

Applicable N200 numeric formats must be identified by the actual architecture and implementation revision.

Potential formats include:

- FP8.
- FP16.
- BF16.
- FP32.

For each applicable format, report:

- Input format.
- Output format.
- Element width.
- Conversion behavior.
- Rounding assumptions.
- Supported operations.
- Pipeline depth.
- Latency.
- Initiation interval.
- Throughput.
- Area.
- Timing.
- Power.
- Energy.

Results from different precision formats must not be compared without explicitly identifying precision and workload differences.

## 12.4 Arithmetic Throughput

Report:

- Operations per cycle.
- Active lanes.
- Number of execution units.
- Pipeline initiation interval.
- Clock frequency.
- Sustained operations per second.
- Workload completion time.

The theoretical peak and demonstrated throughput must be reported separately.

## 12.5 Vector Arithmetic Scaling

For a vector operation, report:

- Architectural vector width.
- Element width.
- Maximum lane count.
- Active lane count.
- Number of vector instructions.
- Total element operations.
- Execution cycles.
- Memory traffic.
- Pipeline behavior.
- Measured or estimated throughput.

The lane count must be consistent with the declared element width and actual implementation.

A 512-bit architectural register does not prove that all lanes are executed in one cycle.


# 13. Tensor Execution Metrics

Tensor execution must be evaluated using metrics that distinguish architectural capability, implemented resources, workload behavior, and physical implementation cost.

A tensor instruction or tensor workload must not be treated as equivalent to a scalar or vector operation without an explicit operation-counting definition.

## 13.1 Tensor Configuration

Record:

- Tensor execution architecture.
- Tensor dimensions.
- Input dimensions.
- Output dimensions.
- Input format.
- Accumulator format.
- Output format.
- Number of tensor execution units.
- Number of processing elements.
- Data reuse strategy.
- Memory organization.
- Interconnect organization.
- Pipeline structure.
- Clock configuration.
- Implementation stage.

## 13.2 Tensor Performance

Report, where applicable:

- Operations per cycle.
- Completed tensor operations.
- Workload execution cycles.
- Workload execution time.
- Sustained throughput.
- Peak theoretical throughput.
- Pipeline latency.
- Initiation interval.
- Data loading overhead.
- Data movement overhead.
- Memory bandwidth.
- Synchronization overhead.

The report must identify the exact tensor workload.

## 13.3 Tensor Area

Report:

- Tensor execution unit area.
- Arithmetic unit area.
- Accumulator area.
- Register storage area.
- Control logic area.
- Interconnect area.
- Buffer area.
- Total standard-cell area.
- Macro area, when applicable.

The area accounting must avoid double counting shared resources.

## 13.4 Tensor Power and Energy

Report:

- Dynamic power.
- Leakage power.
- Clock power.
- Memory power.
- Total power.
- Energy per tensor instruction, where defined.
- Energy per completed tensor workload.
- Energy per useful arithmetic operation.

Identify the measurement boundary and power accounting convention.

## 13.5 Tensor Comparability

Tensor comparisons must use equivalent:

- Tensor dimensions.
- Numeric precision.
- Accumulation behavior.
- Operation-counting conventions.
- Workload completion criteria.
- Memory assumptions.
- Clock conditions.
- Implementation stages.

A peak theoretical tensor throughput must not be compared directly against a measured workload result without explicit distinction.

# 14. Physical Design Metrics

Physical design metrics must identify the implementation stage and the actual available physical reports.

All physical implementation results derived from synthesis or downstream implementation must be associated with the required synthesis authorization.

A physical metric must not be presented as measured when the corresponding implementation stage has not been executed.

## 14.1 Floorplanning

Record:

- Floorplan completion status.
- Core dimensions.
- Die dimensions, when defined.
- Core area.
- Die area.
- Utilization target.
- Macro placement.
- Placement blockages.
- Reserved regions.
- Power planning assumptions.
- Clock planning assumptions.
- Floorplan constraints.

Distinguish target utilization from achieved utilization.

## 14.2 Placement

Record:

- Placed cell area.
- Core area.
- Cell utilization.
- Placement density.
- Timing estimates.
- Congestion estimates.
- Buffer insertion.
- Placement completion status.
- Unplaced cells.
- Placement violations.
- Macro placement status.

A placement result must identify the placement tool and configuration.

## 14.3 Clock Tree

When clock-tree synthesis is applicable, record:

- Clock-tree completion status.
- Clock buffer count.
- Clock inverter count.
- Clock cell area.
- Clock power.
- Clock insertion delay.
- Clock skew.
- Clock latency.
- Clock transition.
- Clock capacitance.
- Timing effects.
- Clock-tree violations.

Clock-tree results must not be presented as available before the corresponding implementation stage has been executed.

The report must identify the clock domains included.

## 14.4 Routing

Record:

- Routing completion status.
- Metal layer usage.
- Wire length, when available.
- Routing congestion.
- DRC violations.
- Routing-related timing changes.
- Buffer insertion.
- Unrouted nets.
- Antenna violations, where applicable.
- Routing warnings and errors.
- Signal and clock routing distinctions.

Identify the routing stage:

- Global routing.
- Detailed routing.
- Another explicitly documented stage.

Do not describe global-route estimates as detailed-route results.

## 14.5 Parasitic Extraction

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

Identify:

- Extraction tool.
- Tool version.
- Technology files.
- Extraction corner.
- RC assumptions.
- Extraction configuration.
- Source layout revision.

## 14.6 Design Rule Check

Metric: DRC Status

Report:

- Total violations.
- Violation categories.
- Rule identifiers.
- Unresolved violations.
- Tool version.
- Rule-deck version.
- Verification configuration.
- Layout revision.
- Verification stage.

A DRC PASS must be supported by the applicable rule deck and complete verification report.

A partial or interrupted DRC execution must not be reported as a successful physical verification.

## 14.7 Layout Versus Schematic

Metric: LVS Status

Report:

- LVS status.
- Compared netlists.
- Reference schematic or source netlist.
- Layout source.
- Tool version.
- Rule configuration.
- Unmatched elements, if any.
- Unresolved discrepancies.
- Verification stage.

A successful LVS result must identify the exact design artifacts compared.

A tool invocation without a complete verification result does not establish DRC or LVS success.

## 14.8 Physical Verification Scope

Every physical verification claim must identify:

- Design boundary.
- Layout revision.
- Rule deck.
- Technology assumptions.
- Verification tool.
- Verification configuration.
- Complete or partial verification scope.
- Final report.

A result for one block must not be presented as full-chip verification.

# 15. Clock, Interconnect, and 3D Integration Metrics

Clock and interconnect architecture can materially affect N200 performance, area, and power.

Where these structures are evaluated, their metrics must be reported independently and associated with the relevant implementation stage.

## 15.1 Clock Architecture

Report:

- Clock domain count.
- Clock source assumptions.
- Clock frequency.
- Clock period.
- Clock uncertainty.
- Clock skew.
- Clock latency.
- Clock insertion delay.
- Clock buffer count.
- Clock network area.
- Clock network power.
- Clock transition.
- Clock load.

Identify whether the result is:

- Pre-CTS.
- Post-CTS.
- Post-route.
- Extracted post-layout analysis.

## 15.2 Interconnect Metrics

Where applicable, report:

- Interconnect topology.
- Number of links.
- Link width.
- Link frequency.
- Data transfer rate.
- Link latency.
- Hop count.
- Arbitration overhead.
- Buffer count.
- Interconnect area.
- Interconnect power.
- Routing congestion.
- Wire delay.
- Network utilization.

Distinguish theoretical link bandwidth from demonstrated sustained bandwidth.

## 15.3 Interconnect Bandwidth

For a link transferring \(W\) bits per cycle at frequency \(f\):

\[
BW_{\mathrm{bytes/s}}=
\frac{W\times f}{8}
\]

For reporting in GB/s:

\[
BW_{\mathrm{GB/s}}=
\frac{W\times f}{8\times10^9}
\]

The report must identify:

- Link width.
- Clock frequency.
- Transfers per cycle.
- Directionality.
- Encoding or protocol overhead.
- Whether the value is theoretical or demonstrated.

## 15.4 3D Compute and Integration Metrics

For experiments involving 3D compute structures, report:

- Number of compute nodes.
- Nodes per dimension.
- Node configuration.
- Inter-node links.
- Data width per link.
- Inter-node bandwidth.
- Inter-node latency.
- Routing resources.
- Buffering.
- Clock distribution.
- Synchronization overhead.
- Area.
- Power.
- Timing.
- Congestion.

For a three-dimensional grid with dimensions \(X\), \(Y\), and \(Z\), the nominal node count is:

\[
N_{\mathrm{nodes}}=X\times Y\times Z
\]

This calculation describes the configured topology.

The implemented node count must be confirmed independently.

## 15.5 3D Scaling

Compare 3D configurations using:

- Total node count.
- Active node count.
- Useful operations per cycle.
- Inter-node communication volume.
- Aggregate bandwidth.
- Critical path delay.
- Clock distribution cost.
- Standard-cell area.
- Core area.
- Power.
- Energy per completed workload.
- Routing congestion.
- Resource utilization.

Do not infer 3D scaling efficiency from node count alone.

Communication, synchronization, routing, and memory overhead must be considered.

## 15.6 Thermal and Packaging Limitations

ASAP7 PPA estimates do not independently establish final package-level or thermal behavior.

If thermal or packaging metrics are unavailable, identify them as NOT_AVAILABLE or NOT_MEASURED according to the applicable experiment protocol.

Do not invent thermal or package measurements from standard-cell power estimates.

# 16. Measurement Environment

Every PPA experiment must record the relevant measurement environment.

| Parameter | Required information |
|---|---|
| Architecture | N200 AI-NATIVE redesign |
| Architecture baseline | Exact version or revision |
| ISA version | Exact N200 specification revision |
| RTL revision | Git commit hash |
| Vector width | Actual evaluated width |
| Vector register count | Actual evaluated count |
| Numeric formats | Actual evaluated formats |
| PDK | Exact ASAP7 revision |
| Library | Exact library identification |
| Library revision | Version or source identifier |
| Process corner | Exact corner name |
| Voltage | Applied voltage |
| Temperature | Applied temperature |
| Frequency | Applied clock frequency |
| Clock constraints | Exact constraint configuration |
| Tool | Name and version |
| Scripts | Revision or content hash |
| Dependencies | Versions and configuration |
| Measurement stage | S0–S5 |
| Workload | Exact workload identifier |
| Activity source | Simulation, vectorless, or other |
| Power methodology | Exact analysis method |
| Authorization | Applicable authorization record |

Missing information must be documented rather than inferred.

## 16.1 ASAP7 PDK Identification

Every experiment using ASAP7 must identify:

- PDK version.
- Upstream repository.
- Pinned source commit.
- Submodule revisions.
- Acquisition manifest.
- Acquisition audit version.
- Library revision.
- Relevant process corner.
- Relevant technology files.

A version label alone is insufficient when exact provenance is available.

## 16.2 Standard-Cell Library Identification

Record:

- Library name.
- Library revision.
- Cell family.
- Timing model.
- Power model.
- Physical abstract revision.
- Supported process corner.
- Supported voltage.
- Supported temperature.
- Technology mapping configuration.

Do not assume that all library variants support identical operating conditions.

## 16.3 Tool Identification

Record applicable tools and versions for:

- RTL elaboration.
- Simulation.
- Synthesis.
- Static timing analysis.
- Floorplanning.
- Placement.
- Clock-tree synthesis.
- Routing.
- Parasitic extraction.
- Power estimation.
- DRC.
- LVS.
- Formal verification.

Record the exact tool configuration used.

## 16.4 Operating Conditions

Every timing and power experiment must identify:

- Process corner.
- Supply voltage.
- Temperature.
- Clock frequency.
- Clock period.
- Clock uncertainty.
- Activity assumptions.
- Relevant timing models.
- Relevant power models.

Do not compare results from different operating conditions without documenting the differences.

## 16.5 Synthesis and Physical Implementation Authorization

Before reporting synthesis-derived or physical-design PPA results, verify that the applicable execution was authorized.

The current program state is:

`SYNTHESIS AUTHORIZATION: NOT APPROVED`

A synthesis or physical-design result must identify its authorization record.

A PDK acquisition audit or successful tool installation does not independently authorize synthesis.

## 16.6 Environment Integrity

Where possible, preserve:

- Configuration file hashes.
- Script hashes.
- Tool version output.
- Library integrity information.
- Environment manifest.
- Source commit.
- Experiment identifier.
- Execution attempt identifier.

The environment record must allow another engineer to identify the exact conditions under which the result was obtained.

# 17. Result Comparison Rules

Two PPA results may be compared directly only when their relevant assumptions are equivalent.

Check:

1. Same architecture baseline, or explicitly intended architecture comparison.
2. Same ISA baseline, or explicitly intended ISA comparison.
3. Identifiable RTL revisions.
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
14. Same precision, where relevant.
15. Same vector width, where relevant.
16. Equivalent memory and interconnect assumptions.
17. Same operation-counting convention.

When conditions differ, classify the comparison as a configuration comparison and explicitly explain the differences.

## 17.1 Area Comparison

Report:

- Absolute area difference.
- Percentage area difference.
- Relevant implementation stage.
- Cell categories included.
- Macro inclusion or exclusion.
- Architecture and functionality differences.

\[
\Delta A(\%)=
\frac{A_{\mathrm{new}}-A_{\mathrm{reference}}}
{A_{\mathrm{reference}}}\times100
\]

A smaller area must not be described as an improvement if the new implementation omits required functionality or uses a reduced datapath.

## 17.2 Timing Comparison

Report:

- Critical path delay difference.
- Setup slack difference.
- Hold slack difference.
- Estimated frequency difference.
- Timing violation counts.
- Implementation stage.
- Clock constraints.
- Operating conditions.

\[
\Delta T(\%)=
\frac{T_{\mathrm{new}}-T_{\mathrm{reference}}}
{T_{\mathrm{reference}}}\times100
\]

A timing comparison must identify whether the paths and constraints are equivalent.

## 17.3 Power Comparison

Report:

- Absolute power difference.
- Percentage power difference.
- Power type.
- Accounting methodology.
- Workload and activity assumptions.
- Voltage.
- Frequency.
- Temperature.
- Process corner.
- Implementation stage.

\[
\Delta P(\%)=
\frac{P_{\mathrm{new}}-P_{\mathrm{reference}}}
{P_{\mathrm{reference}}}\times100
\]

A power reduction must be evaluated against equivalent useful work.

## 17.4 Energy Comparison

Report energy differences only for equivalent workloads and operation definitions.

A lower energy result must not be interpreted as improved efficiency if the compared workloads perform different amounts of useful work.

Report:

- Energy boundary.
- Power type.
- Operation count.
- Precision.
- Workload dimensions.
- Execution time.
- Measurement stage.
- Activity assumptions.

## 17.5 Throughput Comparison

Report:

- Workload.
- Precision.
- Operation count.
- Execution time.
- Clock frequency.
- Active resources.
- Memory traffic.
- Theoretical peak throughput.
- Demonstrated throughput.

A theoretical peak result must not be compared directly against measured sustained throughput without clearly distinguishing them.

## 17.6 Full-Width Comparison

When comparing a redesigned 512-bit datapath against a historical or reduced-width implementation, identify:

- Architectural vector width.
- Implemented datapath width.
- Register storage width.
- Number of active lanes.
- Number of execution cycles.
- Number of operations completed.
- Memory transfer width.
- Precision.
- Functional coverage.

A narrower implementation must not be presented as an equivalent 512-bit implementation.

If the comparison is intended to evaluate the cost of architectural expansion, identify it as an architectural scaling comparison.

## 17.7 Missing and Invalid Reference Values

If the reference value is zero, unavailable, or invalid, do not calculate a percentage difference.

Report the absolute difference when mathematically valid and document why the percentage comparison cannot be performed.

## 17.8 Historical Baseline Comparisons

Historical N200 results may be used for contextual comparison.

They must be identified as historical and associated with their original:

- ISA.
- RTL revision.
- Clock target.
- PDK or technology assumptions.
- Tool versions.
- Measurement stage.
- Workload.
- Functional scope.

A historical result must not be represented as a directly comparable redesigned implementation result when the configurations differ materially.

# 18. Measurement Quality and Uncertainty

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
- Differences between pre-layout and post-layout estimates.

Do not add unsupported precision to reported values.

A value classified as estimated must retain that classification in tables, charts, summaries, and conclusions.

A missing result must never be represented as zero.

## 18.1 Measurement Classification

Use the following measurement classifications:

| Classification | Definition |
|---|---|
| MEASURED | Directly reported by the applicable measurement or analysis tool. |
| CALCULATED | Derived from identified input values using a documented formula. |
| ESTIMATED | Produced through a documented estimation methodology. |
| NOT_MEASURED | The measurement was not obtained. |
| NOT_AVAILABLE | Required data, model, tool capability, or measurement capability is unavailable. |
| NOT_APPLICABLE | The metric does not apply to the experiment, with technical justification. |
| INVALID | A result exists but cannot be used because its inputs, configuration, or methodology are invalid. |

These classifications describe measurement provenance and availability.

They do not replace experiment-level engineering validation or reproducibility classifications.

## 18.2 Measurement Precision

Report values using precision supported by the source.

For calculated values:

- Preserve sufficient intermediate precision.
- Identify the formula.
- Identify input precision.
- State the final rounding convention.

Do not report more decimal places than the measurement methodology supports.

## 18.3 Uncertainty and Variation

When repeated measurements are available, report:

- Number of runs.
- Individual results or summary statistics.
- Mean, where appropriate.
- Minimum and maximum.
- Standard deviation, where appropriate.
- Configuration consistency.
- Known sources of variation.

Statistical summaries must not conceal outliers or failed executions.

## 18.4 Estimated Versus Extracted Results

Estimated parasitics, estimated power, and pre-layout timing must remain distinguishable from extracted or post-layout results.

A later analysis stage may change the result.

Such differences must be documented rather than treated as measurement errors by default.

## 18.5 Invalid Measurement Handling

An invalid measurement must not be included in a valid PPA comparison.

Record:

- Original result.
- Reason for invalidation.
- Affected metric.
- Affected experiment.
- Corrective action.
- Whether a replacement measurement was obtained.

Preserve the original evidence.


# 19. Standard PPA Result Template

Every applicable experiment must include a result summary using the following structure.

## 19.1 General PPA Summary

| Metric | Result | Unit | Stage | Classification |
|---|---|---|---|---|
| Standard cell area | TBD | µm² | TBD | TBD |
| Macro area | TBD | µm² | TBD | TBD |
| Core area | TBD | µm² | TBD | TBD |
| Die area | TBD | µm² | TBD | TBD |
| Cell utilization | TBD | % | TBD | TBD |
| Cell count | TBD | cells | TBD | TBD |
| Critical path delay | TBD | ns | TBD | TBD |
| Maximum estimated frequency | TBD | MHz | TBD | TBD |
| Setup slack | TBD | ns | TBD | TBD |
| Hold slack | TBD | ns | TBD | TBD |
| Dynamic power | TBD | mW | TBD | TBD |
| Leakage power | TBD | mW | TBD | TBD |
| Clock power | TBD | mW | TBD | TBD |
| SRAM power | TBD | mW | TBD | TBD |
| Total power | TBD | mW | TBD | TBD |
| Energy per operation | TBD | pJ/op | TBD | TBD |
| Throughput | TBD | Operations/s | TBD | TBD |
| Routing congestion | TBD | Tool-defined | TBD | TBD |
| DRC | TBD | Status | TBD | TBD |
| LVS | TBD | Status | TBD | TBD |

TBD is a documentation placeholder only.

It must be replaced by an actual result or an explicitly justified measurement classification before final experiment approval.

Not every experiment requires every metric.

Applicability must be established by the experiment scope and documented in its experiment record.

## 19.2 Architecture and Configuration Summary

Every N200 architecture-level PPA report must also identify:

| Parameter | Required result |
|---|---|
| Architecture | N200 AI-NATIVE |
| Architecture baseline | Exact version |
| ISA version | Exact revision |
| RTL commit | Exact Git commit |
| Architectural vector width | 512 bits target |
| Implemented vector width | Actual evaluated width |
| Vector register count | Actual evaluated count |
| Vector register width | Actual evaluated width |
| Numeric format | Actual evaluated format |
| Lane configuration | Actual evaluated configuration |
| Mask implementation | Actual implementation status |
| Memory configuration | Actual evaluated configuration |
| Clock target | 300 MHz |
| Applied clock period | Actual constraint |
| PDK | ASAP7 v1.7 or exact qualified revision |
| Library | Exact library revision |
| Process corner | Exact corner |
| Voltage | Actual value |
| Temperature | Actual value |
| Measurement stage | S0–S5 |

A target value must not be copied into an implemented-value field without evidence.

## 19.3 Vector PPA Summary

For full-width vector experiments, include:

| Metric | Result | Unit |
|---|---|---|
| Architectural vector width | TBD | bits |
| Implemented register width | TBD | bits |
| Implemented datapath width | TBD | bits |
| Vector register count | TBD | registers |
| Total vector storage | TBD | bits |
| Element width | TBD | bits |
| Maximum lane count | TBD | lanes |
| Active lane count | TBD | lanes |
| Vector read bandwidth | TBD | bytes/cycle |
| Vector write bandwidth | TBD | bytes/cycle |
| Vector arithmetic latency | TBD | cycles |
| Vector initiation interval | TBD | cycles |
| Vector throughput | TBD | operations/s |
| Vector area | TBD | µm² |
| Vector power | TBD | mW |
| Vector energy | TBD | pJ/op |

The report must distinguish the architectural target from the actual evaluated implementation.

A partial-width implementation must be identified explicitly.

## 19.4 Timing Summary

Every timing report must include:

- Target frequency.
- Applied clock period.
- Worst setup slack.
- Worst hold slack.
- Critical path.
- Setup violation count.
- Hold violation count.
- Unconstrained path count.
- Process corner.
- Voltage.
- Temperature.
- Clock uncertainty.
- Clock skew.
- Implementation stage.
- Parasitic methodology.
- Timing closure classification.

The 300 MHz target must be identified as a target until the applicable timing evidence demonstrates achievement.

## 19.5 Power and Energy Summary

Every applicable power report must identify:

- Dynamic power.
- Leakage power.
- Clock power, when available.
- Memory power, when available.
- Total power.
- Power accounting methodology.
- Activity source.
- Workload.
- Voltage.
- Frequency.
- Temperature.
- Process corner.
- Implementation stage.
- Energy boundary.
- Energy per operation, where applicable.

Power components must not be double counted.

## 19.6 Experiment-Level Status Summary

Every final PPA experiment record must include separate fields for:

| Field | Required classification |
|---|---|
| Execution Status | Experiment Protocol v3.0.0 |
| Engineering Validation Result | Experiment Protocol v3.0.0 |
| Reproducibility Classification | Experiment Protocol v3.0.0 |
| Authorization Status | Where applicable |
| Metric Availability | For every applicable metric |
| Architecture Implementation Status | Where applicable |

A measurement classification must never replace the experiment validation result.

## 19.7 Report Completeness

Before final approval, verify that:

- Required metrics are present or explicitly classified.
- Units are identified.
- Measurement stages are identified.
- Tool versions are recorded.
- Source revisions are recorded.
- Configuration differences are documented.
- Original evidence is preserved.
- Limitations are stated.
- Conclusions are supported by evidence.

# 20. PPA Acceptance Rules

PPA engineering validation must follow the status model defined in:

`research/asap7/methodology/EXPERIMENT_PROTOCOL.md` v3.0.0

The engineering validation results are:

- `NOT_EVALUATED`
- `PASS`
- `FAIL`
- `BLOCKED`
- `NOT_APPLICABLE`

## 20.1 PASS

A PPA experiment may receive PASS only when:

1. Its measurement configuration is documented.
2. Its implementation stage is identified.
3. Applicable acceptance criteria were defined before execution.
4. Required measurements are available.
5. Original tool reports are preserved.
6. Results are internally consistent.
7. Applicable reproducibility requirements are evaluated.
8. Limitations and deviations are documented.
9. Engineering review is recorded.
10. Results satisfy the experiment's defined acceptance criteria.
11. Required execution authorization was valid.
12. The final conclusion does not exceed the evidence scope.

A successful tool invocation alone does not establish PASS.

A PPA PASS applies only to the evaluated experiment and configuration.

It does not automatically establish full architectural correctness or complete N200 implementation.

## 20.2 FAIL

Use FAIL when completed and sufficiently evaluated evidence demonstrates that one or more required acceptance criteria were not satisfied.

Failed results must remain preserved and traceable.

Document:

- Failed metric.
- Expected result.
- Observed result.
- Applicable measurement stage.
- Configuration.
- Supporting report.
- Engineering interpretation.

## 20.3 BLOCKED

Use BLOCKED when an experiment cannot be completed or evaluated because of an unresolved technical, environmental, tool, library, configuration, authorization, or dependency issue.

The blocking condition must be documented.

An observed failure must not be hidden by assigning BLOCKED.

## 20.4 NOT_APPLICABLE

Use NOT_APPLICABLE only when the metric or experiment does not apply to the defined technical scope.

A technical justification is mandatory.

Unavailable data is not automatically NOT_APPLICABLE.

## 20.5 Separation of Execution, Validation, and Reproducibility

PPA experiment reporting must preserve the independent status dimensions defined in `EXPERIMENT_PROTOCOL.md` v3.0.0.

Every experiment record must report separately:

- Execution Status: whether the experiment was executed, is in progress, remains blocked, or was not started.
- Engineering Validation Result: whether the available evidence satisfies the defined engineering acceptance criteria.
- Reproducibility Classification: whether the experiment can be reproduced under the documented conditions.
- Authorization Status: whether the executed activity was authorized.
- Metric Availability: whether each applicable measurement was obtained.

These dimensions must never be merged into a single status.

A completed execution does not automatically establish successful engineering validation.

A successful engineering validation does not automatically establish reproducibility.

A reproducible experiment does not automatically establish that its engineering result passes the acceptance criteria.

A measurement classification does not replace experiment-level validation.

## 20.6 Limits of PPA Acceptance

A PPA PASS does not automatically establish:

- Architectural correctness.
- ISA conformance.
- Full 512-bit functional execution.
- Commercial manufacturability.
- Production readiness.
- Fabricated silicon performance.
- Guaranteed operating frequency.
- Commercial product readiness.
- Package-level performance.
- Manufacturing yield.
- Thermal qualification.

These require separate evidence and approval.

## 20.7 Synthesis and Physical PPA Acceptance

Synthesis-derived and physical-design PPA results must identify the applicable authorization.

An experiment without valid authorization must not be reported as an approved synthesis or physical implementation result.

A pre-synthesis estimate must be identified as such.

A successful synthesis does not automatically establish physical-design completion.

A completed physical-design stage does not automatically establish timing closure or DRC/LVS PASS.

# 21. Reporting and Repository Organization

PPA results must be stored in the AINeuronX N200 AI-NATIVE research repository.

Recommended organization:

```text
research/
└── asap7/
    ├── methodology/
    │   ├── EXPERIMENT_PROTOCOL.md
    │   ├── PPA_METRICS.md
    │   └── REPRODUCIBILITY.md
    ├── shared/
    │   ├── libraries/
    │   ├── process_corners/
    │   ├── synthesis/
    │   └── verification/
    ├── n200/
    │   ├── architecture/
    │   ├── isa/
    │   ├── rtl/
    │   ├── logic/
    │   ├── registers/
    │   ├── vector/
    │   ├── arithmetic/
    │   ├── tensor/
    │   ├── systolic/
    │   ├── memory/
    │   ├── timing/
    │   ├── power/
    │   ├── interconnect/
    │   └── physical_design/
    └── results/
        └── n200/
```

Each result must be associated with its experiment ID.

Each result record must identify:

- Experiment ID.
- Research line.
- Architecture baseline.
- ISA version.
- RTL revision.
- Configuration.
- Implementation stage.
- Tool versions.
- Measurement date.
- Original report locations.
- Measurement classifications.
- Engineering validation result.
- Reproducibility classification.
- Authorization reference, where applicable.

The final consolidated report must distinguish:

- RTL analysis.
- Synthesis.
- Placement.
- Clock-tree synthesis.
- Routing.
- Parasitic extraction.
- Post-layout analysis.
- Physical verification.

Original evidence must remain preserved and traceable.

## 21.1 PPA Result Naming

Use stable experiment identifiers.

Examples:

- `SH-01`
- `SH-06`
- `N200-01`
- `N200-18`
- `N200-42`

Execution attempts must be independently identifiable.

Examples:

- `N200-18-RUN-001`
- `N200-18-RUN-002`

The result filename should identify the experiment and execution attempt.

A later successful run must not overwrite the report from an earlier failed run.

## 21.2 Result Traceability

Each PPA report must be traceable to:

- Source commit.
- Experiment specification.
- Configuration manifest.
- Execution attempt.
- Tool logs.
- Relevant input files.
- Original output reports.
- Reviewer decision.

When evidence is stored externally, preserve its retrieval location and integrity information.

## 21.3 Git and Document Control

PPA reports and methodology changes must be version-controlled.

Recommended commit message format:

`research(asap7): document N200-XX PPA results`

Methodology updates should identify the document and version.

Example:

`research(asap7): update PPA metrics methodology to v3.0.0`

A Git commit establishes document history and traceability.

It does not independently establish engineering validation.

# 22. N200 PPA Reporting Policy

The following rules are mandatory:

1. The active N200 design frequency target is 300 MHz.
2. The corresponding nominal clock period is 3.333333 ns.
3. The historical 75 MHz reference is retained as historical information, not as the active redesign target.
4. The 300 MHz target must not be represented as achieved without applicable timing evidence.
5. ASAP7 results are predictive and model-dependent.
6. Standard-cell area and core area must remain separate.
7. Die area must be reported separately when available.
8. Pre-layout and post-layout timing must remain separate.
9. Estimated power must be identified as estimated.
10. Extracted parasitics must be distinguished from estimated parasitics.
11. Energy measurements must define their operation and workload.
12. Throughput measurements must use verified operation counts.
13. Physical verification claims require actual verification reports.
14. Missing measurements must never be replaced by zero.
15. No PPA result automatically approves an architectural or ISA change.
16. No N200 result establishes N300 performance.
17. No predictive ASAP7 result proves commercial silicon performance.
18. Full 512-bit PPA claims require identification of the actual evaluated width.
19. Reduced-width experiments must be identified as reduced-width configurations.
20. PPA comparisons must disclose functionality and configuration differences.
21. Synthesis-derived PPA requires explicit synthesis authorization.
22. Physical implementation claims require evidence from the corresponding implementation stage.
23. Timing closure claims require applicable setup and hold evidence.
24. Power comparisons must use equivalent workloads and accounting boundaries.
25. PPA results must preserve the independent execution, validation, reproducibility, and authorization classifications.

# 23. Research Limitations

ASAP7 is a predictive academic and experimental technology platform.

Its results must be interpreted within the capabilities and limitations of the available:

- PDK.
- Standard-cell libraries.
- Timing models.
- Power models.
- Physical abstracts.
- Technology files.
- Toolchain.
- Timing constraints.
- Parasitic methodology.
- Physical-design methodology.
- Operating assumptions.

ASAP7 research alone does not establish:

- Fabricated silicon performance.
- Manufacturing yield.
- Commercial manufacturability.
- Production reliability.
- Complete thermal behavior.
- Package-level performance.
- Final product power consumption.
- Commercial operating guarantees.
- Real-world silicon frequency.
- Commercial production readiness.

A predictive result must remain identified as predictive.

Any conclusion beyond the demonstrated scope of the available evidence is prohibited.

## 23.1 Model and Library Limitations

Library models may differ in accuracy and coverage across:

- Cell types.
- Process corners.
- Voltage conditions.
- Temperature conditions.
- Timing arcs.
- Power states.
- Physical effects.

Document missing or unsupported model coverage.

Do not silently extrapolate a library model beyond its documented conditions.

## 23.2 Physical Implementation Limitations

A physical implementation result is limited by:

- Available technology files.
- Supported routing layers.
- Extraction models.
- Physical verification rules.
- Tool capabilities.
- Design constraints.
- Implementation completeness.

A completed flow does not eliminate limitations in the underlying predictive technology platform.

## 23.3 Power and Thermal Limitations

Tool-based power estimation depends on:

- Activity assumptions.
- Capacitance models.
- Voltage.
- Frequency.
- Temperature.
- Process corner.
- Implementation stage.
- Memory models.

A power estimate must not be presented as a complete thermal or package-level evaluation.

## 23.4 Historical Comparison Limitations

Historical N200 measurements may have been produced using different:

- Architecture versions.
- ISA versions.
- RTL structures.
- Clock targets.
- Technology assumptions.
- Tools.
- Libraries.
- Workloads.
- Measurement stages.

Such results may provide historical context.

They must not be presented as directly comparable unless the differences are explicitly evaluated.

# 24. Final Objective

This methodology establishes a consistent, reproducible, and auditable PPA measurement framework for the AINeuronX N200 AI-NATIVE ASAP7 research program.

The objective is to produce technically defensible evidence for:

- Area.
- Timing.
- Frequency feasibility.
- Power.
- Energy.
- Scalar and vector registers.
- Full 512-bit vector datapath.
- Arithmetic.
- Tensor execution.
- Systolic architecture.
- Memory.
- Interconnect.
- Clock distribution.
- Physical design.

The methodology supports the 70 authorized N200 research lines:

- 12 shared research lines.
- 58 N200-specific research lines.

Every N200 PPA conclusion must be supported by:

- Identifiable architecture and ISA configurations.
- Traceable RTL baselines.
- Original tool reports.
- Correctly classified measurements.
- Reproducible procedures.
- Explicit engineering review.
- Documented technical limitations.
- Applicable authorization.

The N200 redesign is not constrained to preserve obsolete implementation limitations.

It is constrained by engineering correctness, measurable evidence, reproducibility, and explicit authorization.

The historical N200 ISA v2.0.0 and ICS55 V2 implementation remain preserved as historical references.

The proposed N200 ISA v3.0.0 and full 512-bit architecture define the redesign direction, subject to specification control, implementation, verification, and approval.

The 300 MHz target remains an engineering objective until applicable timing evidence demonstrates its achievement.

ASAP7 remains a predictive research platform. Its results must be reported within the limitations of its models, libraries, tools, and assumptions.

Synthesis and downstream physical implementation must not begin until the required qualification gate has been passed and explicit authorization has been recorded.

The final objective is a technically defensible, fully verified, and evidence-driven N200 AI-NATIVE architecture whose PPA characteristics are supported by reproducible engineering evidence.

# 25. Document Maintenance

This methodology must evolve with the N200 research program through controlled, versioned updates.

Every update must identify:

- Document version.
- Previous version.
- New version.
- Update date.
- Reason for change.
- Affected sections.
- Architectural impact.
- Measurement impact.
- Compatibility considerations.
- Review status.

Experiment records must preserve the methodology version used at the time of execution.

A later methodology version does not retroactively change the meaning of historical results.

Changes affecting measurement definitions, acceptance criteria, or comparison methodology must be reviewed before application to new experiments.

Changes affecting synthesis authorization must receive explicit governance review.

The document must remain consistent with:

- `research/asap7/README.md`
- `research/asap7/methodology/EXPERIMENT_PROTOCOL.md`
- `research/asap7/methodology/REPRODUCIBILITY.md`
- `N200-ASAP7/docs/architecture/N200_ASAP7_MASTER_PLAN.md`
- `Docs/architecture/AINeuronX_GLOBAL_ARCHITECTURE_AND_COMPETITIVENESS_REQUIREMENTS.md`

If a governing document becomes inconsistent, the affected activity must be reviewed before proceeding.

---

**End of Document — PPA Metrics and Measurement Methodology v3.0.0**

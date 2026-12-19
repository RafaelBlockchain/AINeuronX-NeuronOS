# SH-04 — TEMPERATURE CORNER EVALUATION

Document ID: SH-04
Title: Temperature Corner Evaluation
Version: 1.1.0
Revision: Cross-Methodology Alignment
Status: PLANNED — EXPERIMENT NOT YET EXECUTED
Classification: Shared ASAP7 Characterization Methodology
Priority: N200 first; independent N300 application after N200 closure
PDK: ASAP7 Predictive PDK v1.7
Upstream: OpenROAD ASAP7
Pinned upstream commit: "d24f8b857ff74cf5b21ab18a7e1b11a3954c449b"

Related Methodologies:
- SH-01 v1.2.1 — Standard Cell Characterization
- SH-02 v1.1.0 — Process Corner Characterization
- SH-03 v1.1.0 — Voltage Scaling
- EXPERIMENT_PROTOCOL.md v2.0.0
- PPA_METRICS.md v2.0.0
- REPRODUCIBILITY.md

Power Convention Reference:
SH-01 v1.2.1, Section 14.3

---

## 1. Purpose

This document defines the methodology for evaluating temperature-dependent behavior in the ASAP7 v1.7 standard-cell libraries and associated technology data.

The objective is to establish a controlled, reproducible, and traceable method for identifying and evaluating temperature-dependent changes in:

- Cell propagation delay.
- Setup and hold timing characteristics.
- Recovery and removal constraints.
- Minimum pulse-width constraints.
- Leakage power.
- Internal power.
- Dynamic power parameters.
- Timing margins.
- Temperature-dependent library coverage.
- Differences between available library operating conditions.

SH-04 is a shared characterization methodology intended to support the N200 and, after formal N200 closure and explicit approval, N300 research programs.

This document defines how temperature-related evidence must be discovered, classified, evaluated, compared, validated, and reported.

It does not claim that any temperature characterization experiment has been executed.

The methodology must distinguish source-declared conditions from extracted values, permitted interpolation, tool-generated estimates, and derived calculations.

A result must never be represented as a physical silicon measurement when it originates from predictive technology models or software analysis.

Temperature-dependent behavior must be evaluated independently from process-dependent and voltage-dependent behavior whenever the source data permits an isolated comparison.

Where independent isolation is not possible, the result must be classified as a combined PVT comparison or as non-comparable.

## 2. Scope

SH-04 covers:

1. Discovery of temperature conditions declared by the acquired PDK.
2. Identification of temperature-dependent timing and power models.
3. Classification of available Liberty libraries and operating conditions.
4. Controlled temperature-only comparisons.
5. Combined PVT comparison rules.
6. Timing characterization methodology.
7. Leakage and internal-power characterization methodology.
8. Dynamic-power analysis conditions.
9. Cell-level and library-level coverage.
10. Source data integrity and provenance.
11. Analysis tool requirements.
12. Reproducibility requirements.
13. Experimental execution procedure.
14. Evidence generation.
15. Reporting and acceptance criteria.
16. N200 protection requirements.
17. Conditions for later N300 application.

### 2.1 Included

- Temperature information present in source technology data.
- Temperature declarations in Liberty files.
- Available process and voltage associations.
- Temperature-dependent cell timing data.
- Temperature-dependent leakage and power information.
- Internal-power tables and associated conditions.
- Tool-reported estimates, when their origin and limitations are documented.
- Controlled comparison of compatible operating conditions.
- Model coverage and source integrity evaluation.
- Metric-specific comparison eligibility.
- Reproducibility and evidence validation.

### 2.2 Excluded

The following activities are outside SH-04:

- Process-corner discovery and characterization: SH-02.
- Voltage-scaling characterization: SH-03.
- General standard-cell characterization: SH-01.
- Full library characterization: SH-05.
- RTL synthesis authorization.
- N200 microarchitecture modification.
- N200 ISA modification.
- Physical implementation authorization.
- Foundry qualification.
- Silicon measurement or silicon validation.
- Thermal package qualification.
- Device reliability qualification.
- Extrapolation beyond source-declared model conditions.
- Creation of unsupported Liberty operating conditions.
- Modification of protected ICS55 V2 assets.

SH-04 does not authorize changes to the N200 architecture, RTL, verification environment, or approved reference behavior.

## 3. Relationship to the Shared Methodology

SH-04 must remain consistent with the following documents:

| Document | Responsibility |
|---|---|
| `SH-01_STANDARD_CELL_CHARACTERIZATION.md` | Standard-cell characterization and switching-power conventions |
| `SH-02_PROCESS_CORNER_CHARACTERIZATION.md` | Process-corner discovery and characterization |
| `SH-03_VOLTAGE_SCALING.md` | Voltage-dependent evaluation |
| `SH-04_TEMPERATURE_CORNER_EVALUATION.md` | Temperature-dependent evaluation |
| `EXPERIMENT_PROTOCOL.md` | Experiment execution and acceptance |
| `PPA_METRICS.md` | PPA metric definitions |
| `REPRODUCIBILITY.md` | Evidence and reproducibility |

SH-04 supplements these documents and does not replace them.

SH-01 provides the standard-cell characterization foundation.

SH-02 establishes the process metadata and process-comparison methodology.

SH-03 establishes the voltage metadata and voltage-comparison methodology.

SH-04 establishes the temperature metadata and temperature-comparison methodology.

The three PVT dimensions must be recorded independently.

Where a result depends on more than one changing PVT dimension, the report must identify every changing dimension.

A temperature-only conclusion must not be derived from a comparison in which process or voltage also changes.

### 3.1 Cross-Methodology Consistency

The following requirements apply:

1. Source provenance must follow the project reproducibility methodology.
2. Liberty metadata must preserve original declarations and units.
3. Table evaluation must respect source-defined index ranges.
4. Interpolation must not exceed the limits declared by the applicable model.
5. Extrapolation must not be introduced as an undocumented substitute for missing data.
6. Power calculations must use the conventions defined by SH-01 Section 14.3.
7. Power components must not be combined in a way that double-counts the same physical contribution.
8. Comparison eligibility must be evaluated separately for each metric.
9. Missing information must remain explicitly classified.
10. CI success must not be interpreted as execution of the SH-04 experiment.

If a conflict exists, the approved master methodology and the applicable specialized methodology must be reviewed before execution.

No interpretation in SH-04 may silently override SH-01, SH-02, or SH-03.

## 4. Research Principles

All SH-04 activities must follow these principles:

1. Source data must be discovered rather than assumed.
2. No temperature value may be introduced as an actual PDK-supported condition without evidence.
3. Process, voltage, and temperature must be tracked independently.
4. Temperature-only comparisons must hold process and voltage constant.
5. Combined PVT comparisons must be explicitly identified.
6. Missing temperature coverage must be reported as missing, not inferred.
7. Source-model values must not be presented as silicon measurements.
8. Tool estimates must be distinguished from direct library data.
9. All results must be traceable to exact source files and tool versions.
10. Original source data must be preserved.
11. Extracted values must retain their original units and precision.
12. Missing table entries must not be replaced with assumed values.
13. Unsupported temperature points must not be generated.
14. Interpolation must follow the applicable source-model constraints.
15. Extrapolation must not be used to manufacture unsupported operating conditions.
16. Every comparison must identify its compatibility classification.
17. Every reported metric must have an explicit data-availability status.
18. Power analysis must follow SH-01 Section 14.3.
19. Tool-generated estimates must retain their assumptions and limitations.
20. No experiment may silently change protected N200 or ICS55 V2 assets.

A technically incomplete result must remain incomplete in the final report.

A missing value must never be interpreted as zero unless the source explicitly defines it as zero.

## 5. Temperature Model Discovery

### 5.1 Discovery Requirement

Before any temperature evaluation, the research environment must identify which temperature conditions are actually declared by the acquired ASAP7 source files.

The experiment must not assume that every library family contains the same temperature coverage.

The discovery phase must establish the relationship between:

- Library identity.
- Process designation.
- Nominal or declared voltage.
- Temperature declaration.
- Timing model.
- Power model.
- Operating-condition metadata.
- Source provenance.

A temperature condition may be considered available only when its declaration and source context have been verified.

The existence of a directory or filename containing a temperature-like label is not sufficient evidence.

### 5.2 Discovery Sources

Inspect, where applicable:

- Liberty `.lib` files.
- Compressed Liberty files.
- Library configuration files.
- PDK technology documentation.
- PDK characterization metadata.
- Library-generation metadata.
- Timing-model documentation.
- Power-model documentation.
- Operating-condition declarations.
- Existing PDK manifests and provenance records.
- Upstream repository metadata.
- Source revision and submodule information.

Every inspected source must be identifiable by its original path and checksum.

### 5.3 Temperature Metadata

For each discovered library, record the following fields whenever available:

| Field | Required Information |
|---|---|
| Library filename | Original filename |
| Library family | Identified library family |
| Library variant | Exact library variant |
| Process designation | Source-declared process |
| Nominal voltage | Source-declared voltage |
| Declared temperature | Source-declared temperature |
| `nom_temperature` | Liberty nominal temperature attribute |
| `nom_voltage` | Liberty nominal voltage attribute |
| `nom_process` | Liberty nominal process attribute |
| Operating conditions | Operating-condition group names |
| Time unit | Source-declared time unit |
| Capacitive-load unit | Source-declared capacitance unit |
| Leakage-power unit | Source-declared leakage-power unit |
| Power unit | Source-declared power unit |
| Voltage unit | Source-declared voltage unit, where applicable |
| Timing data | Availability and model type |
| Leakage data | Availability and model type |
| Internal-power data | Availability and model type |
| Source path | Original source location |
| Source checksum | SHA-256 digest |
| Parser | Extraction tool and version |
| Discovery status | Classification and evidence |

The original numeric representation and precision must be preserved.

A normalized value may be stored as an additional field, but must not replace the original source declaration.

### 5.4 Liberty Metadata Interpretation

The discovery process must inspect relevant Liberty declarations where present, including:

- `nom_temperature`
- `nom_voltage`
- `nom_process`
- `operating_conditions`
- `default_operating_conditions`
- `time_unit`
- `voltage_unit`
- `power_unit`
- `capacitive_load_unit`
- `leakage_power_unit`

The parser must preserve the relationship between a library and its operating-condition groups.

The presence of a top-level nominal attribute must not be assumed to prove that every cell-level timing or power table is available at that condition.

Where multiple operating-condition groups exist, each group must be inventoried independently.

If the source format or parser cannot unambiguously resolve an attribute, the value must be classified as unresolved.

The methodology must not silently substitute a default operating condition for an explicitly declared condition.

### 5.5 Discovery Results

Each candidate temperature condition must receive one of the following classifications:

| Classification | Meaning |
|---|---|
| `DECLARED` | Explicitly declared by source data |
| `CONFIRMED` | Declaration independently checked against its source context |
| `INFERRED` | Derived indirectly and not independently confirmed |
| `NOT_FOUND` | No applicable declaration found |
| `UNSUPPORTED` | Source data explicitly excludes the condition |
| `UNVERIFIED` | Available information is insufficient |
| `INCOMPATIBLE` | Declaration cannot be used with the selected comparison model |

Only `CONFIRMED` conditions may enter a controlled temperature comparison.

`INFERRED`, `NOT_FOUND`, `UNSUPPORTED`, `UNVERIFIED`, and `INCOMPATIBLE` conditions must not be silently promoted to supported operating conditions.

The evidence supporting a `CONFIRMED` classification must be retained.

### 5.6 Discovery Integrity

The discovery procedure must preserve:

- Original source file.
- Original source path.
- Original file checksum.
- Exact declaration.
- Operating-condition group.
- Parser name and version.
- Parser configuration.
- Extraction timestamp.
- Extraction result.
- Parsing warnings.
- Parsing errors.
- Independent verification status.

If a parser cannot interpret a construct, the affected field must remain unresolved.

A parser warning must not be discarded merely because the overall extraction process exits successfully.

## 6. Temperature Coverage Matrix

A temperature coverage matrix must be generated before characterization.

The matrix must contain at least:

| Field | Description |
|---|---|
| Library family | Identified ASAP7 library family |
| Library variant | Exact library variant |
| Process corner | Source-declared process designation |
| Voltage | Source-declared voltage |
| Temperature | Source-declared temperature |
| Operating condition | Exact operating-condition group |
| Timing data | Availability of timing information |
| Leakage data | Availability of leakage information |
| Internal-power data | Availability of internal-power information |
| Dynamic-power data | Availability of applicable power information |
| Source integrity | Checksum and provenance status |
| Coverage classification | Confirmed, partial, missing, or unverified |
| Comparison eligibility | Metric-specific eligibility |
| Evidence reference | Source and extraction evidence |

### 6.1 Coverage Rules

A library must not be classified as temperature-qualified merely because a temperature value appears in its filename.

The actual Liberty content and associated source metadata must be inspected.

A filename, directory name, or informal description is insufficient evidence by itself.

Coverage must be evaluated independently for timing, leakage, internal power, and any other applicable metric.

A library may have confirmed temperature metadata but incomplete timing or power coverage.

Such a library must not be represented as fully characterized.

### 6.2 Missing Conditions

If a library family does not contain the expected temperature coverage:

- Record the missing condition.
- Preserve the original source data.
- Do not generate replacement operating conditions.
- Do not invent missing Liberty tables.
- Do not interpolate missing tables as if they were source data.
- Do not substitute another library family without documenting the substitution.
- Report the limitation in the final characterization record.

A missing condition must remain explicitly missing.

A condition unavailable in the source model cannot be made available by changing a filename, configuration label, or report description.

### 6.3 Coverage Classification

Each library and metric must receive an explicit coverage classification:

- `AVAILABLE`
- `AVAILABLE_PARTIAL`
- `UNAVAILABLE`
- `UNRESOLVED`
- `INCOMPATIBLE`
- `NOT_EVALUATED`

The classification must be supported by retained evidence.

`AVAILABLE_PARTIAL` must identify exactly which cells, arcs, tables, or operating conditions are missing.

### 6.4 Coverage Denominators

Every coverage percentage must identify its denominator.

The report must distinguish:

- Total discovered libraries.
- Libraries with confirmed temperature declarations.
- Libraries with timing data.
- Libraries with leakage data.
- Libraries with internal-power data.
- Libraries eligible for temperature-only comparison.
- Libraries excluded from comparison.

A coverage percentage must not combine incompatible categories.

Missing entries must not be silently excluded from a denominator when doing so would overstate coverage.

## 7. Temperature-Only Comparison Requirements

A valid temperature-only comparison must keep the following variables constant whenever compatible source models permit:

- Process corner.
- Supply voltage.
- Library family.
- Library variant.
- Cell identity.
- Timing-model type.
- Operating-condition semantics.
- Characterization methodology.
- Analysis tool and version, where applicable.
- Analysis configuration.
- Input transition.
- Output load.
- Timing arc.
- Transition direction.
- Applicable table-index ranges.
- Calculation precision.
- Comparison method.

Only the temperature condition may change.

Any variable that cannot be held constant must be identified and documented.

### 7.1 Valid Comparison

A comparison between two temperature conditions is valid as a temperature-only comparison when:

1. Both temperature conditions are independently confirmed.
2. Their source provenance is established.
3. Process conditions are equivalent.
4. Voltage conditions are equivalent.
5. Library family and variant are compatible.
6. Cell identity is preserved.
7. The selected metric is supported by both models.
8. Analysis conditions are equivalent or explicitly controlled.
9. Units and table semantics are compatible.
10. Required evidence is retained.

The comparison must preserve the exact source condition for each temperature.

### 7.2 Invalid Comparison

A comparison must not be classified as temperature-only if:

- Process corners differ.
- Supply voltages differ.
- Library families are incompatible.
- Cell definitions differ.
- Characterization configurations are not comparable.
- Source data provenance is incomplete.
- Operating-condition declarations are ambiguous.
- Metric-specific model structures are incompatible.
- Required table coverage is missing.

Such comparisons must be classified as combined PVT or non-comparable, depending on the available evidence.

### 7.3 Comparison Classification

Use the following comparison classes:

**CLASS A — ISOLATED TEMPERATURE COMPARISON**

Process, voltage, library family, cell identity, and applicable analysis conditions are equivalent. Temperature is the controlled independent variable.

**CLASS B — PARTIALLY CONTROLLED TEMPERATURE COMPARISON**

Temperature is compared across models with one or more additional differences that cannot be eliminated. Every additional difference must be identified.

**CLASS C — COMBINED PVT COMPARISON**

Temperature, process, and/or voltage differ simultaneously. Results must not be represented as isolated temperature effects.

**CLASS D — INCOMPATIBLE COMPARISON**

The models do not provide a technically valid basis for direct comparison.

CLASS D comparisons must not contribute to quantitative temperature-dependent conclusions.

The comparison class must be included in every result record.

### 7.4 Metric-Specific Eligibility

Comparison eligibility must be evaluated separately for each metric.

At minimum, the experiment must distinguish:

- Cell delay compatibility.
- Transition-time compatibility.
- Setup and hold compatibility.
- Leakage-power compatibility.
- Internal-power compatibility.
- External capacitive switching-power compatibility.

A model pair may be eligible for timing comparison but ineligible for leakage or internal-power comparison.

A single general-purpose compatibility flag must not conceal metric-specific incompatibility.

## 8. Temperature Conditions and Operating Range

### 8.1 Source-Declared Conditions

The experiment must use only temperature conditions supported by the actual acquired PDK data.

No fixed temperature range is prescribed by this document.

No temperature point is presumed to exist until it has been identified and confirmed.

The exact source declaration and operating-condition context must be retained.

### 8.2 Supported Range

The supported temperature range must be derived from confirmed source data.

The report must distinguish:

- Lowest confirmed temperature.
- Highest confirmed temperature.
- Intermediate confirmed conditions.
- Missing intermediate conditions.
- Conditions with incomplete timing coverage.
- Conditions with incomplete leakage coverage.
- Conditions with incomplete internal-power coverage.
- Conditions excluded from comparison.

A minimum and maximum value alone must not imply continuous coverage between those values.

If only discrete conditions are available, the report must preserve their discrete nature.

### 8.3 No Extrapolation

Results must not be extrapolated beyond the source-declared temperature conditions.

If the PDK provides only discrete temperature points, the report must preserve that discrete nature.

Interpolation may be used only when the applicable source model and approved methodology permit it.

Any permitted interpolation must:

- Identify the source table.
- Identify the original index values.
- Identify the requested evaluation point.
- Preserve the interpolation method.
- Preserve the original source values.
- Record the calculation precision.
- Identify the tool or calculation implementation.
- Identify the interpolation result as derived rather than source-declared.

Extrapolation beyond the declared model range is prohibited.

A fitted curve or derived model must not be presented as original PDK characterization data.

### 8.4 No Assumed Temperature Sweep

SH-04 does not prescribe a fabricated temperature sweep or a set of temperature points that the acquired PDK must support.

The experiment must first discover the actual characterized temperature conditions.

Only source-supported conditions may be included in a direct model comparison.

A requested temperature point absent from the source models must be reported as unavailable, not generated through undocumented extrapolation.

### 8.5 Operating-Condition Integrity

Every evaluated temperature must remain associated with its exact source operating condition.

The experiment must not combine temperature metadata from one library with timing or power data from another library unless a documented compatibility methodology establishes that the combination is valid.

Default operating conditions must be recorded separately from explicitly selected operating conditions.

If the selected condition differs from the source default, the reason must be documented.

## 9. Timing Characterization

### 9.1 Objective

Evaluate how the available temperature conditions affect cell timing parameters.

The characterization must inspect applicable timing information, including:

- Cell rise delay.
- Cell fall delay.
- Rise transition.
- Fall transition.
- Setup constraints.
- Hold constraints.
- Recovery constraints.
- Removal constraints.
- Minimum pulse-width constraints.
- Timing-table coverage.
- Applicable timing sense and timing type.

Only parameters actually present in the relevant source libraries may be extracted or reported.

### 9.2 Cell-Level Evaluation


For each compatible cell, record:

- Cell name.
- Library family.
- Library variant.
- Timing arc.
- Input pin.
- Output pin.
- Timing sense.
- Timing type.
- Related timing condition.
- Input transition.
- Output capacitance.
- Temperature condition.
- Process condition.
- Voltage condition.
- Extracted timing value.
- Timing unit.
- Source library.
- Source checksum.
- Extraction method.
- Extraction status.

The identity of the cell and timing arc must be preserved across all compared conditions.

### 9.3 Timing Comparison

For two confirmed temperature conditions, calculate the absolute difference:

\[
\Delta D = D_{T_2} - D_{T_1}
\]

Where:

- \(D_{T_1}\) is the applicable delay at the first temperature.
- \(D_{T_2}\) is the applicable delay at the second temperature.

When the reference value is nonzero, calculate the relative change:

\[
\Delta D_{\%} =
\frac{D_{T_2}-D_{T_1}}{D_{T_1}}\times100
\]

The report must preserve the original values and units.

The comparison must use compatible timing arcs and equivalent table evaluation conditions.

If the reference value is zero or unavailable, the relative percentage must be classified as undefined.

### 9.4 Timing Interpretation

Temperature-related timing behavior must be interpreted from the actual source data.

The methodology must not assume that every cell or every timing arc changes monotonically with temperature.

Different cells, arcs, and operating conditions may exhibit different behavior.

A trend observed in one cell must not be generalized to an entire library without sufficient coverage and evidence.

### 9.5 Timing Limitations

The report must explicitly state whether timing results represent:

- Direct Liberty table extraction.
- Permitted Liberty table interpolation.
- Static timing analysis.
- Tool-generated estimates.
- Derived calculations.
- Incomplete source data.

These categories must never be conflated.

A timing value extracted from a predictive Liberty model is not a measured silicon delay.

### 9.6 Timing Table Integrity

For every evaluated timing table, preserve:

- Table template.
- Index variables.
- Original index values.
- Original table values.
- Units.
- Transition direction.
- Timing arc identity.
- Operating condition.
- Source file and checksum.

Interpolation must remain within the applicable declared table-index range.

Missing table entries must not be replaced by assumed values.

If the source table does not support the requested evaluation point, the result must be classified as unavailable or not evaluated.

## 10. Leakage Power Characterization

### 10.1 Objective

Evaluate temperature-dependent leakage information available in the source libraries.

The characterization must identify whether leakage information is:

- Explicitly provided by the Liberty source.
- Associated with a defined input state.
- Associated with an operating condition.
- Derived from a tool analysis.
- Unavailable.

### 10.2 Required Data

Where available, record:

- Cell name.
- Library family.
- Library variant.
- Leakage-power value.
- Leakage-power unit.
- Related input-state information.
- Related operating condition.
- Temperature.
- Process corner.
- Supply voltage.
- Source library.
- Source checksum.
- Extraction method.
- Extraction status.

The original Liberty value and its unit must be preserved.

### 10.3 Leakage Comparison

For compatible conditions, calculate:

\[
\Delta P_{\text{leak}} =
P_{\text{leak},T_2} - P_{\text{leak},T_1}
\]

Relative change:

\[
\Delta P_{\text{leak},\%} =
\frac{P_{\text{leak},T_2}-P_{\text{leak},T_1}}
{P_{\text{leak},T_1}}\times100
\]

If the reference value is zero or unavailable, the percentage must be marked undefined rather than calculated.

Both absolute and relative comparisons must retain the source values and units.

### 10.4 Interpretation

Leakage behavior must be reported using the actual model values.

No general temperature-to-leakage relationship may be substituted for source evidence.

A leakage value from a Liberty model is a model value, not a direct physical measurement.

If the source provides state-dependent leakage values, the report must preserve the corresponding state conditions.

Values from different input states must not be compared as if they represented the same leakage condition.

## 11. Internal and Dynamic Power

### 11.1 Internal Power

Where available, inspect internal-power tables and their related conditions.

Record:

- Cell.
- Library family.
- Library variant.
- Related pin.
- Power or energy table.
- Transition direction.
- Input transition.
- Output load.
- Temperature.
- Process.
- Voltage.
- Unit.
- Operating condition.
- Source reference.
- Source checksum.
- Extraction method.

The original Liberty table values and units must be preserved.

The experiment must identify whether the source represents power, energy, or another explicitly defined quantity.

A table value must not be interpreted as a different physical quantity without a documented conversion supported by the source model.

### 11.2 Dynamic Power

Dynamic power analysis must distinguish:

- Internal cell power.
- External capacitive switching power.
- Net capacitance.
- Switching activity.
- Frequency.
- Voltage.
- Temperature-dependent model information.
- Analysis assumptions.
- Tool-generated estimates.

For a controlled temperature comparison, switching activity and all other analysis parameters must remain constant whenever the selected model permits.

The report must distinguish the contribution of internal cell power from the contribution associated with external capacitive switching.

A single combined dynamic-power result must not conceal the origin of its individual components.

### 11.3 Dynamic Power Equation

When the required variables are available, the conventional capacitive switching relationship may be used:

\[
P_{\text{switching}} = \alpha_{01} C_{\text{eff}} V^2 f
\]

Where:

- \(\alpha_{01}\) is the number of low-to-high charging events per cycle.
- \(C_{\text{eff}}\) is the effective switched capacitance.
- \(V\) is the supply voltage.
- \(f\) is the operating frequency.

This convention follows SH-01 v1.2.1, Section 14.3, Convention A: `RISING_TRANSITION`.

When activity is defined as the total number of transitions, including both rising and falling transitions, the corresponding convention is:

\[
P_{\text{switching}} =
\frac{1}{2}\alpha_T C_{\text{eff}} V^2 f
\]

Where:

- \(\alpha_T\) is the total number of transitions per cycle.
- The factor \(1/2\) represents the average energy contribution per transition under this convention.

Under balanced stationary binary activity:

\[
\alpha_{01} = \frac{\alpha_T}{2}
\]

The two expressions are equivalent under that condition.

The experiment must not assume balanced activity when the workload or observed trace does not support that assumption.

The selected convention must be explicitly recorded for every switching-power result.

### 11.4 Temperature-Only Power Comparison

For an isolated temperature comparison, the following variables must remain constant whenever applicable:

- Switching activity.
- Activity definition.
- Effective capacitance.
- Supply voltage.
- Frequency.
- Input vector or workload.
- Cell identity.
- Process condition.
- Analysis tool.
- Analysis configuration.
- Measurement or observation window.
- Calculation precision.

If a variable changes, the comparison must identify the additional change and must not attribute the complete result exclusively to temperature.

Temperature-dependent capacitance must not be assumed unless the applicable source model or analysis methodology explicitly supports it.

### 11.5 Power Component Separation

The experiment must distinguish:

1. Liberty internal power.
2. Liberty leakage power.
3. External capacitive switching power.
4. Tool-reported power estimates.
5. Derived power calculations.

The report must identify the source and calculation method for each component.

A combined result may be reported only when the component definitions are compatible and their contributions do not overlap.

If overlap or double counting cannot be ruled out, the combined result must be classified as `BLOCKED` or `NOT_EVALUATED`.

### 11.6 Double-Counting Prevention

The methodology must prevent the same power contribution from being counted more than once.

In particular:

- Liberty internal power must not automatically be treated as external net switching power.
- External capacitive switching power must not be added twice through overlapping tool reports.
- Leakage power must remain separate from dynamic power unless a clearly defined total-power calculation is performed.
- A tool-generated total must not be combined with its own reported components without verifying their relationship.
- A derived calculation must identify whether any input component is already included in another reported quantity.

When the relationship between power components is unknown, the combined result is not eligible for unconditional acceptance.

### 11.7 Power Data Classification

Every power result must be identified as one of:

- `LIBERTY_SOURCE_VALUE`
- `TOOL_ESTIMATE`
- `DERIVED_CALCULATION`
- `NOT_AVAILABLE`
- `NOT_EVALUATED`
- `BLOCKED`

The classification must identify the metric and the source of its data.

A result classified as `TOOL_ESTIMATE` must include the assumptions and limitations of the tool.

### 11.8 Power Unit Integrity

All power values must preserve the original source unit.

Any conversion must record:

- Original value.
- Original unit.
- Conversion factor.
- Converted value.
- Converted unit.
- Calculation precision.
- Conversion implementation.

The methodology must not infer a power unit from a filename or a tool's default configuration.

A missing or ambiguous unit must cause the affected result to remain unresolved.

## 12. Cell and Library Coverage

Temperature characterization must report coverage at both cell and library levels.

Coverage must be metric-specific.

### 12.1 Cell-Level Coverage

Report:

- Number of cells discovered.
- Number of cells with timing data.
- Number of cells with leakage data.
- Number of cells with internal-power data.
- Number of cells with comparable temperature conditions.
- Number of cells with incomplete data.
- Number of cells excluded from comparison.
- Number of cells with unresolved metadata.

The report must identify the exact inventory used to calculate each count.

### 12.2 Library-Level Coverage

Report:

- Number of library files inspected.
- Number of confirmed temperature conditions.
- Number of process/voltage combinations.
- Number of comparable temperature pairs.
- Number of libraries with timing coverage.
- Number of libraries with leakage coverage.
- Number of libraries with internal-power coverage.
- Number of libraries with incomplete coverage.
- Number of libraries excluded from comparison.
- Number of libraries with unresolved provenance.

### 12.3 Coverage Integrity

Coverage percentages must use clearly defined denominators.

A missing cell or missing temperature table must not be treated as a zero value.

A library with incomplete timing data must not be reported as fully timing-characterized.

A library with temperature metadata but no compatible power data must not be classified as power-characterized.

The report must distinguish:

- Discovered coverage.
- Confirmed coverage.
- Comparable coverage.
- Evaluated coverage.
- Accepted coverage.

These categories are not interchangeable.

### 12.4 Metric-Specific Coverage

Coverage must be calculated independently for:

- Propagation delay.
- Transition time.
- Setup constraints.
- Hold constraints.
- Recovery constraints.
- Removal constraints.
- Minimum pulse-width constraints.
- Leakage power.
- Internal power.
- External capacitive switching power.

The absence of one metric must not invalidate or conceal the availability of another metric.

### 12.5 Coverage Reporting

Every coverage table must identify:

- Inventory revision.
- Source revision.
- Library selection.
- Metric.
- Numerator.
- Denominator.
- Excluded items.
- Missing items.
- Unresolved items.
- Calculation method.

The report must not present a single aggregate percentage as a substitute for metric-specific coverage.

## 13. Process and Voltage Dependencies

Temperature must be evaluated in the context of process and voltage.

SH-04 relies on the discovery and classification methodologies in SH-02 and SH-03.

### 13.1 Process Control

The process designation must be confirmed before comparing temperature conditions.

A comparison across different process designations must not be called temperature-only.

The exact process declaration and its source must be retained.

A process label inferred from a directory or filename is not sufficient evidence of equivalence.

### 13.2 Voltage Control

The voltage must be confirmed before comparing temperature conditions.

A comparison involving different voltage conditions must not be called temperature-only.

The exact voltage declaration and its source must be retained.

A nominal voltage value must not be silently substituted for a different operating-condition value.

### 13.3 Combined PVT Analysis

When the available source libraries differ in more than one PVT dimension, report the comparison using the applicable combined classification.

The report must list every changed dimension:

- Process.
- Voltage.
- Temperature.

A combined PVT result cannot be used to attribute the observed difference exclusively to temperature.

### 13.4 PVT Metadata Consistency

The process, voltage, and temperature metadata used in a comparison must refer to the same selected library and operating-condition context.

If metadata is obtained from different source files, the relationship between those files must be documented.

Conflicting declarations must remain unresolved until the source context is verified.

### 13.5 Dependency Classification

Each comparison must record:

- Process compatibility.
- Voltage compatibility.
- Temperature compatibility.
- Library compatibility.
- Cell compatibility.
- Metric compatibility.
- Overall comparison class.

The overall classification must not conceal a metric-specific incompatibility.

## 14. Analysis Tool Requirements

Any tool used to inspect or evaluate temperature-dependent data must be identified and versioned.

The execution record must include:

- Tool name.
- Tool version.
- Tool installation source.
- Tool configuration.
- Operating environment.
- Command-line arguments or equivalent configuration.
- Input file checksums.
- Output file checksums.
- Execution date.
- Execution status.
- Warnings.
- Errors.
- Exit status.

### 14.1 Source Extraction

A parser used to extract Liberty information must preserve the source relationship for every extracted value.

Parsing failures must be recorded.

Unsupported Liberty constructs must not be silently ignored.

The extraction process must preserve:

- Original source path.
- Source checksum.
- Library identity.
- Operating-condition group.
- Attribute name.
- Original attribute value.
- Original unit.
- Parser version.
- Extraction status.

A parser that successfully reads a file does not necessarily establish that every relevant Liberty construct was interpreted correctly.

### 14.2 Static Timing Analysis

If static timing analysis is performed, record:

- Timing libraries.
- Operating conditions.
- Constraints.
- Clock definitions.
- Input and output delays.
- Clock uncertainty.
- Parasitic assumptions.
- Tool version.
- Analysis mode.
- Analysis configuration.
- Timing report paths.
- Input checksums.
- Output checksums.

The report must distinguish direct library extraction from static timing analysis results.

A timing result generated by static timing analysis is an analysis result under the recorded constraints and assumptions.

It is not a silicon measurement.

### 14.3 Tool Estimates

Tool-generated values must be labeled as estimates when they depend on assumptions or incomplete physical information.

A tool-generated result must not be presented as a measured physical result.

The report must preserve the tool's assumptions, warnings, configuration, and limitations.

### 14.4 Tool Version Compatibility

A tool version change between temperature conditions must be documented.

Where possible, the same tool version and configuration must be used for all conditions in an isolated comparison.

If different versions are required, the comparison must identify the change and assess its effect on eligibility.

### 14.5 Deterministic Extraction

Where extraction is expected to be deterministic, repeated execution with identical inputs and configuration should produce equivalent extracted data.

Any difference must be investigated and documented.

The methodology must not assume determinism without evidence.

## 15. Data Integrity and Provenance

Every SH-04 source and result must be traceable.

Required provenance includes:

1. Repository and revision.
2. PDK upstream repository.
3. Pinned upstream commit.
4. Submodule revisions, where applicable.
5. Source library paths.
6. Source checksums.
7. Tool versions.
8. Configuration files.
9. Execution records.
10. Output checksums.
11. Extraction status.
12. Warnings and errors.
13. Evidence references.

### 15.1 Source Preservation

Original PDK source files must not be modified as part of temperature characterization.

Any derived or converted files must be stored separately.

The original source must remain available for independent verification.

A generated file must not overwrite the original library file.

### 15.2 Checksums

SHA-256 must be used for source and result integrity verification.

The report must distinguish between:

- Checksum generated.
- Checksum independently verified.
- Source integrity confirmed.
- Source integrity not verified.
- Checksum mismatch.
- Source unavailable.

A checksum alone does not prove that a source file is technically correct.

It establishes file identity and integrity relative to the recorded digest.

### 15.3 Inventory Integrity

The temperature inventory must preserve:

- Original source paths.
- Original file names.
- Source-file hashes.
- Source library names.
- Operating-condition group names.
- Original numeric precision.
- Original units.
- Extraction tool and version.
- Extraction timestamp.
- Extraction status.
- Warnings and parsing errors.

An inventory generated from an incomplete source directory must be explicitly identified as incomplete.

### 15.4 Evidence Integrity

Every reported result must be traceable to:

- The source library.
- The exact operating condition.
- The extracted source value or table.
- The analysis configuration.
- The calculation or tool execution.
- The resulting evidence artifact.

If any link in this chain is missing, the result must be classified accordingly.

### 15.5 Source and Result Separation

Source files, extracted data, derived calculations, and final reports must be stored as distinct evidence categories.

The experiment must not modify original source data to simplify extraction or reporting.

Any transformation must be reproducible from the preserved original source.

## 16. Reproducibility

SH-04 must comply with:

`research/asap7/methodology/REPRODUCIBILITY.md`

A reproducible characterization record must preserve:

- Exact source data.
- Exact library selection.
- Exact temperature conditions.
- Exact process and voltage conditions.
- Exact tool versions.
- Exact commands or configuration.
- Exact input checksums.
- Exact output checksums.
- Analysis assumptions.
- Calculation methods.
- Known limitations.
- Comparison classifications.
- Evidence references.

A result must not be classified as reproducible merely because the same tool was used.

Independent repetition, where performed, must be separately recorded.

The following statuses must remain distinct:

- Execution status.
- Engineering validation.
- Reproducibility status.
- Metric availability.
- Source integrity.
- Comparison eligibility.

`COMPLETED` does not automatically mean `PASS`.

`PASS` does not automatically mean `REPRODUCIBLE`.

`NOT_TESTED` does not mean `NOT_REPRODUCIBLE`.

A result may be technically completed but remain blocked from engineering acceptance because of incomplete evidence.

### 16.1 Reproduction Inputs

The reproduction package must identify all inputs required to repeat the extraction or analysis.

These inputs include, where applicable:

- Source libraries.
- PDK revision.
- Operating-condition selection.
- Parser or analysis tool.
- Tool version.
- Configuration files.
- Constraints.
- Calculation scripts.
- Environment details.

### 16.2 Reproduction Outputs

The reproduction package must identify:

- Expected output artifacts.
- Output format.
- Output checksums.
- Comparison tolerances, if applicable.
- Known nondeterministic fields.
- Validation procedure.
- Acceptance criteria.

### 16.3 Reproduction Status

Use explicit statuses:

- `REPRODUCIBLE`
- `PARTIALLY_REPRODUCIBLE`
- `NOT_REPRODUCIBLE`
- `NOT_TESTED`
- `BLOCKED`

The status must be supported by evidence.

## 17. Experimental Procedure

The following sequence defines the SH-04 execution methodology.

### Phase 1 — Source Verification

1. Confirm the acquired ASAP7 version.
2. Confirm the pinned upstream commit.
3. Confirm source integrity records.
4. Confirm submodule revisions.
5. Confirm that the source tree is clean.
6. Verify that the SH-04 input data is traceable.
7. Record all source paths and checksums.
8. Record unresolved source integrity issues.

### Phase 2 — Temperature Discovery

1. Enumerate candidate library files.
2. Inspect Liberty operating conditions.
3. Extract declared temperature information.
4. Inspect associated process and voltage definitions.
5. Identify timing and power data coverage.
6. Record missing and unsupported conditions.
7. Verify source declarations.
8. Generate the temperature coverage matrix.
9. Preserve extraction logs and warnings.

### Phase 3 — Compatibility Classification

1. Group libraries by family and variant.
2. Confirm process compatibility.
3. Confirm voltage compatibility.
4. Confirm temperature declarations.
5. Confirm cell compatibility.
6. Confirm timing-model compatibility.
7. Confirm power-model compatibility.
8. Identify valid temperature-only comparison pairs.
9. Classify all other pairs as combined PVT or non-comparable.
10. Preserve the evidence supporting each classification.

### Phase 4 — Timing Evaluation

1. Select confirmed compatible temperature conditions.
2. Identify common cells and timing arcs.
3. Extract corresponding timing data.
4. Preserve input transition and output load conditions.
5. Verify table-index compatibility.
6. Calculate absolute differences.
7. Calculate relative differences where valid.
8. Record incomplete timing coverage.
9. Validate units and source values.
10. Archive the timing evidence.

### Phase 5 — Power Evaluation

1. Identify leakage information.
2. Identify internal-power information.
3. Identify dynamic-power model information.
4. Confirm units and operating conditions.
5. Confirm switching-activity conventions.
6. Extract compatible values.
7. Calculate differences where valid.
8. Check for overlapping power components.
9. Record missing or incompatible data.
10. Archive the power evidence.

### Phase 6 — Validation

1. Verify input checksums.
2. Verify extracted values against source files.
3. Validate units.
4. Verify comparison classifications.
5. Review missing data.
6. Review tool assumptions.
7. Check power component separation.
8. Check for double counting.
9. Verify reproducibility records.
10. Record all unresolved issues.

### Phase 7 — Reporting

1. Generate the temperature coverage matrix.
2. Generate timing comparison tables.
3. Generate leakage comparison tables.
4. Generate internal-power comparison tables.
5. Generate dynamic-power comparison tables, where eligible.
6. Document limitations.
7. Record tool and source provenance.
8. Classify the experiment.
9. Archive evidence.
10. Complete the acceptance review.

### 17.1 Phase Gate Requirements

A phase must not be considered complete solely because its commands returned a successful exit status.

Each phase must have:

- Defined inputs.
- Recorded execution.
- Expected outputs.
- Validation evidence.
- Explicit status.
- Unresolved issue record.

A failed mandatory validation must prevent unconditional acceptance.

### 17.2 Execution Stop Conditions

Execution must stop or remain blocked when:

- Source integrity cannot be established.
- Required temperature metadata is unresolved.
- Process or voltage conditions cannot be identified.
- Required model data is unavailable.
- Comparison compatibility cannot be established.
- Units are ambiguous.
- A parser silently drops relevant data.
- Power component overlap cannot be resolved.
- Required evidence cannot be retained.
- Protected project assets would need modification.

A blocked condition must be documented rather than bypassed.

## 18. Required Experimental Outputs

An executed SH-04 experiment should generate, at minimum:

| Artifact | Purpose |
|---|---|
| `temperature_discovery.json` | Discovered temperature metadata |
| `temperature_coverage.csv` | Temperature coverage matrix |
| `temperature_library_inventory.json` | Library inventory |
| `temperature_timing_comparison.csv` | Timing comparison data |
| `temperature_leakage_comparison.csv` | Leakage comparison data |
| `temperature_internal_power.csv` | Internal-power comparison data |
| `temperature_dynamic_power.csv` | Dynamic-power comparison data, where eligible |
| `temperature_comparison_report.md` | Technical report |
| `temperature_source_checksums.sha256` | Source integrity |
| `temperature_result_checksums.sha256` | Result integrity |
| `temperature_execution_manifest.json` | Execution provenance |
| `temperature_extraction_log.txt` | Extraction messages and warnings |
| `temperature_validation_report.json` | Validation outcomes |

The exact output directory must follow the established ASAP7 evidence and reporting structure.

These filenames define expected artifact names; their existence is not implied by this methodology document.

An artifact that cannot be generated because source data is unavailable must be explicitly reported as unavailable or not evaluated.

A placeholder file must not be presented as experimental evidence.

### 18.1 Output Integrity

Every generated artifact must be associated with:

- Experiment identifier.
- Source revision.
- Tool version.
- Generation timestamp.
- Input references.
- Output checksum.
- Execution status.

### 18.2 Output Completeness

The execution manifest must identify:

- Expected artifacts.
- Generated artifacts.
- Missing artifacts.
- Incomplete artifacts.
- Validation status.
- Reason for every missing or incomplete artifact.

The absence of an expected output must not be concealed by a successful workflow status.

## 19. Acceptance Criteria

SH-04 methodology execution may be accepted only when all applicable requirements have been evaluated.

### 19.1 Source Acceptance

- [ ] ASAP7 source version confirmed.
- [ ] Upstream commit confirmed.
- [ ] Source integrity checked.
- [ ] Library inventory generated.
- [ ] Temperature declarations inspected.
- [ ] Process conditions identified.
- [ ] Voltage conditions identified.
- [ ] Liberty metadata preserved.
- [ ] Extraction warnings reviewed.
- [ ] Unresolved source declarations classified.

### 19.2 Coverage Acceptance

- [ ] Temperature coverage matrix generated.
- [ ] Confirmed conditions distinguished from inferred conditions.
- [ ] Missing conditions documented.
- [ ] Timing coverage documented.
- [ ] Leakage coverage documented.
- [ ] Internal-power coverage documented.
- [ ] Dynamic-power coverage documented where applicable.
- [ ] Unsupported conditions excluded.
- [ ] Coverage denominators defined.
- [ ] Metric-specific coverage reported.

### 19.3 Comparison Acceptance

- [ ] Temperature-only comparisons use equivalent process conditions.
- [ ] Temperature-only comparisons use equivalent voltage conditions.
- [ ] Cell and timing-arc compatibility verified.
- [ ] Metric-specific eligibility evaluated.
- [ ] Combined PVT comparisons labeled correctly.
- [ ] Non-comparable conditions excluded.
- [ ] Units validated.
- [ ] Table-index compatibility verified.
- [ ] Interpolation, if used, is permitted and documented.
- [ ] Extrapolation is not used.

### 19.4 Power Acceptance

- [ ] Leakage values retain source provenance.
- [ ] Internal-power values retain source provenance.
- [ ] Switching-activity convention recorded.
- [ ] Switching-power calculation follows SH-01 Section 14.3.
- [ ] Voltage and frequency assumptions documented.
- [ ] Power components remain distinguishable.
- [ ] Double counting reviewed.
- [ ] Missing power data classified.
- [ ] Power units validated.

### 19.5 Evidence Acceptance

- [ ] Source checksums recorded.
- [ ] Tool versions recorded.
- [ ] Analysis configuration archived.
- [ ] Results traceable to source data.
- [ ] Extraction logs retained.
- [ ] Limitations documented.
- [ ] Reproducibility classification recorded.
- [ ] Output checksums recorded.
- [ ] Missing evidence explicitly classified.

### 19.6 Engineering Acceptance

- [ ] No unsupported extrapolation.
- [ ] No unverified temperature assumptions.
- [ ] No source data silently modified.
- [ ] No silicon-validation claims.
- [ ] No unauthorized synthesis or RTL modifications.
- [ ] No unauthorized N200 ISA modifications.
- [ ] No ICS55 V2 modifications.
- [ ] No unapproved change to protected project assets.

Failure of a mandatory criterion must be documented and must prevent an unconditional acceptance classification.

## 20. Result Classification

Each execution must use one of the following classifications:

| Status | Meaning |
|---|---|
| `NOT_STARTED` | No experiment initiated |
| `IN_PROGRESS` | Experiment currently executing |
| `COMPLETED` | Execution finished; engineering acceptance not implied |
| `PASS` | Applicable acceptance criteria satisfied |
| `PARTIAL_PASS` | Some criteria satisfied; limitations remain |
| `FAIL` | Mandatory criteria failed |
| `BLOCKED` | Execution cannot proceed |
| `NOT_TESTED` | Applicable item was not evaluated |

The experiment status and the engineering validation status must be recorded independently.

The reproducibility status must also be recorded independently.

A `COMPLETED` execution must not automatically be classified as `PASS`.

A `PASS` classification must not imply that the predictive PDK represents fabricated silicon.

The current status of this document is:

`PLANNED — EXPERIMENT NOT YET EXECUTED`

## 21. Reporting Requirements

The final SH-04 report must contain:

1. Executive summary.
2. PDK version and provenance.
3. Upstream repository and pinned revision.
4. Library inventory.
5. Temperature discovery results.
6. Temperature coverage matrix.
7. Process and voltage compatibility.
8. Temperature-only comparison inventory.
9. Partially controlled temperature comparison inventory.
10. Combined PVT comparison inventory.
11. Incompatible comparison inventory.
12. Timing characterization results.
13. Leakage characterization results.
14. Internal-power results.
15. Dynamic-power results, where eligible.
16. Data coverage statistics.
17. Source integrity evidence.
18. Tool versions and configuration.
19. Extraction methodology.
20. Calculation methodology.
21. Reproducibility assessment.
22. Engineering limitations.
23. Acceptance checklist.
24. Unresolved issues.
25. Final status.
26. Evidence references.

All reported results must include enough information to identify their originating library, operating condition, and source data.

### 21.1 Executive Summary

The executive summary must identify:

- Experiment identifier.
- Experiment execution status.
- Engineering validation status.
- PDK version.
- Source revision.
- Number of libraries inspected.
- Number of confirmed temperature conditions.
- Number of eligible temperature-only comparisons.
- Number of combined PVT comparisons.
- Number of incompatible comparisons.
- Metrics successfully evaluated.
- Major limitations.
- Final classification.

The summary must not imply that an experiment was executed when only the methodology document or CI workflow was validated.

### 21.2 Temperature Discovery Report

The report must identify all discovered temperature conditions and their classifications.

For each condition, include:

- Original source declaration.
- Source file.
- Operating-condition group.
- Associated process.
- Associated voltage.
- Discovery classification.
- Confirmation evidence.
- Timing coverage.
- Power coverage.
- Unresolved issues.

### 21.3 Comparison Report

Each comparison must identify:

- Comparison identifier.
- Reference condition.
- Target condition.
- Reference temperature.
- Target temperature.
- Process compatibility.
- Voltage compatibility.
- Library compatibility.
- Cell compatibility.
- Metric.
- Comparison class.
- Source references.
- Calculation method.
- Result.
- Limitations.

A comparison must not be reported without its classification.

### 21.4 Timing Report

Timing results must preserve:

- Original source values.
- Original units.
- Evaluated values.
- Temperature conditions.
- Process conditions.
- Voltage conditions.
- Cell identity.
- Timing arc.
- Transition direction.
- Table-index conditions.
- Absolute difference.
- Relative difference, where defined.
- Extraction or analysis method.

Any incomplete timing coverage must be identified.

### 21.5 Power Report

Power results must distinguish:

- Leakage power.
- Internal power.
- External capacitive switching power.
- Tool-generated estimates.
- Derived calculations.

The report must identify the switching-activity convention used.

It must also identify the treatment of overlapping power components and any unresolved double-counting risk.

A combined power result must not be reported as eligible when its component boundaries are unknown.

### 21.6 Limitations Report

Every limitation affecting interpretation must be recorded.

Examples include:

- Missing temperature conditions.
- Incomplete library coverage.
- Missing timing tables.
- Missing power tables.
- Unresolved Liberty declarations.
- Incompatible process conditions.
- Incompatible voltage conditions.
- Unsupported table-index evaluation.
- Parser limitations.
- Tool assumptions.
- Incomplete source provenance.
- Non-reproducible outputs.

A limitation must not be removed from the final report merely because it prevents a preferred conclusion.

## 22. Evidence Package and Auditability

Every executed SH-04 experiment must produce an auditable evidence package.

The package must allow an independent reviewer to determine:

1. Which source files were used.
2. Which source revision was used.
3. Which temperature conditions were discovered.
4. How the conditions were classified.
5. Which comparisons were performed.
6. Which comparisons were excluded.
7. Which metrics were evaluated.
8. Which tools and configurations were used.
9. How the results were calculated.
10. Whether the outputs can be reproduced.

### 22.1 Evidence Manifest

The execution manifest must contain, at minimum:

- Experiment ID.
- Document version.
- PDK version.
- Upstream commit.
- Repository revision.
- Execution timestamp.
- Execution environment.
- Tool names and versions.
- Source inventory reference.
- Source checksums.
- Configuration references.
- Generated artifact references.
- Output checksums.
- Execution status.
- Engineering validation status.
- Reproducibility status.

### 22.2 Evidence Status

Each required evidence item must receive an explicit status:

- `PRESENT`
- `PRESENT_PARTIAL`
- `MISSING`
- `UNVERIFIED`
- `NOT_APPLICABLE`
- `NOT_GENERATED`

The reason for a missing or partial item must be recorded.

### 22.3 Independent Review

Where independent review is performed, retain:

- Reviewer identity or review role.
- Review date.
- Reviewed source revision.
- Reviewed evidence package.
- Findings.
- Unresolved observations.
- Review outcome.

An independent review must not be claimed unless evidence of that review exists.

### 22.4 Audit Trail

All changes to experimental inputs, configurations, and generated outputs must be traceable.

The audit trail must identify:

- Original state.
- Changed state.
- Change reason.
- Change author or process.
- Timestamp.
- Affected artifacts.
- Validation outcome.

The audit trail must not replace the original source evidence.

## 23. N200 Protection Requirements

SH-04 is a shared research methodology.

Its execution must not modify protected N200 architecture or verification assets.

The following protections are mandatory:

- N200 ISA v2.0.0 remains unchanged.
- No ISA v2.1 or other unapproved ISA revision is introduced.
- Approved N200 RTL remains unchanged.
- ICS55 V2 remains completely unchanged.
- Existing N200 verification assets remain protected.
- Existing approved reference behavior remains protected.
- No change to the official N200 reference frequency is implied.
- No modification of approved testbench behavior is authorized.
- No modification of protected workflows is authorized through SH-04.
- No unrelated repository restructuring is authorized.

The official N200 AI-NATIVE reference frequency remains:

**75 MHz.**

The experimental frequency targets of 100, 150, 200, 250, and 300 MHz remain research targets only.

Temperature characterization does not establish that any of these targets has been achieved.

### 23.1 ICS55 V2 Protection

ICS55 V2 is closed and protected.

SH-04 work must not:

- Modify ICS55 V2 RTL.
- Modify ICS55 V2 testbenches.
- Modify approved simulation configurations.
- Modify approved reference behavior.
- Replace approved verification assets.
- Introduce temperature-driven changes into protected verification logic.

Any proposed change affecting ICS55 V2 requires a separate explicit authorization process.

This document does not grant that authorization.

### 23.2 ISA Protection

N200 ISA v2.0.0 is the approved final ISA baseline.

Temperature characterization is not an ISA design activity.

No opcode, instruction encoding, architectural behavior, or ISA version change is permitted through SH-04.

### 23.3 RTL and Architecture Protection

SH-04 does not authorize RTL modifications.

It does not authorize changes to:

- N200 core architecture.
- N200 tile architecture.
- Systolic architecture.
- Approved interfaces.
- Approved memory behavior.
- Approved verification configurations.

Any future RTL or architecture proposal must follow its own approval and validation process.

### 23.4 Protection Audit

Before and after an SH-04 execution that interacts with the repository, the project must verify that protected assets remain unchanged.

The audit must identify the relevant paths and compare their revisions or checksums.

A clean result must be supported by evidence.

If a protected asset changes unexpectedly, the SH-04 execution must be classified as blocked pending investigation.

## 24. N200 Execution Priority

N200 is the first implementation target for shared SH-04 methodology.

Execution must follow the approved ASAP7 research sequence:

1. Complete applicable shared characterization.
2. Complete N200-specific characterization.
3. Validate the complete N200 evidence package.
4. Complete the formal N200 research closure.
5. Obtain explicit approval before starting N300-specific work.

SH-04 does not independently authorize N200 synthesis.

The applicable acquisition, qualification, methodology, and synthesis gates remain mandatory.

### 24.1 N200 Applicability

The application of SH-04 to N200 must identify:

- Exact N200 design revision.
- Exact library selection.
- Exact cell usage.
- Applicable process conditions.
- Applicable voltage conditions.
- Applicable temperature conditions.
- Relevant timing constraints.
- Relevant power assumptions.
- Applicable architecture-specific limitations.

A shared library characterization result does not automatically establish an N200 implementation result.

### 24.2 N200 Evidence Separation

The research record must distinguish:

- Shared PDK characterization.
- N200-specific analysis.
- N200-specific synthesis.
- N200-specific physical-design evaluation.
- N200 verification evidence.

A result from one category must not be presented as evidence for another category without a documented technical relationship.

### 24.3 N200 Closure

N200 closure requires an explicit review of the applicable evidence package.

The existence of SH-04 v1.1.0 does not constitute N200 closure.

The completion of a methodology document does not establish that the temperature experiment has been executed.

The completion of a CI workflow does not establish experimental acceptance.

## 25. N300 Reuse and Independent Validation

N300 may reuse the shared SH-04 methodology only after formal N200 closure and explicit approval.

N200 experimental results must not be treated as N300 validation.

N300 must independently confirm:

- Library compatibility.
- Temperature coverage.
- Process and voltage compatibility.
- Cell usage.
- Timing conditions.
- Power-analysis conditions.
- Reproducibility.
- Architecture-specific limitations.
- N300-specific evidence integrity.

Any N300-specific deviation must be documented separately.

### 25.1 Independent N300 Configuration

The N300 application must identify its own:

- Architecture revision.
- Design revision.
- Library selection.
- Cell inventory.
- Operating conditions.
- Timing constraints.
- Power assumptions.
- Tool versions.
- Execution configuration.
- Evidence package.

N200 configuration values must not be copied into N300 as validated facts.

### 25.2 Independent N300 Results

N300 results must have their own experiment identifiers and evidence references.

A shared methodology may be reused, but the results must remain independently attributable to N300.

Any N300-specific comparison that uses different process, voltage, or temperature conditions must be classified accordingly.

### 25.3 N300 Approval Gate

N300-specific work must not begin merely because the shared SH-04 document is complete.

The following conditions remain mandatory:

1. Formal N200 closure.
2. Review of shared methodology.
3. Explicit authorization for N300 application.
4. Independent N300 configuration.
5. Independent N300 evidence generation.
6. Independent N300 validation.

## 26. Limitations and Interpretation

ASAP7 is a predictive academic PDK.

SH-04 results represent analysis of the available predictive technology models and associated tools.

They do not establish:

- Foundry-qualified timing.
- Foundry-qualified power.
- Silicon-measured temperature behavior.
- Manufacturing yield.
- Production reliability.
- Thermal package behavior.
- Physical device qualification.
- Guaranteed operating limits of a fabricated chip.
- Commercial manufacturing readiness.
- Qualification of a fabricated N200 or N300 device.

A temperature-dependent result derived from Liberty data is a model-based result.

A result produced by a tool is an estimate or analysis result according to its actual methodology.

Neither category may be described as measured silicon behavior.

A model-based trend must not be presented as a guaranteed physical-device trend.

A tool-generated estimate must not be presented as a physical measurement.

A comparison based on incomplete PVT control must not be described as an isolated temperature effect.

Any future silicon-level validation would require a separate physical device, measurement methodology, test environment, calibration process, and qualification process.

### 26.1 Predictive Model Limitations

The report must identify limitations arising from:

- Predictive model assumptions.
- Library characterization coverage.
- Missing operating conditions.
- Incomplete timing or power tables.
- Model interpolation.
- Tool interpretation.
- Incomplete physical parasitics.
- Incomplete thermal information.

### 26.2 No Manufacturing Claims

SH-04 must not be used as evidence of:

- Fabricated silicon performance.
- Foundry signoff.
- Production yield.
- Device reliability.
- Package thermal qualification.
- Guaranteed operating temperature.

Such claims require independent evidence and an appropriate validation process.

### 26.3 No Unsupported Generalization

Results from a subset of cells must not automatically be generalized to the entire library.

Results from one library family must not automatically be generalized to all ASAP7 libraries.

Results from N200 must not automatically be generalized to N300.

Any generalization must state its evidence base, coverage, and limitations.

## 27. Change Control

Changes to SH-04 require:

- Version increment.
- Updated change history.
- Technical justification.
- Review against SH-01.
- Review against SH-02.
- Review against SH-03.
- Review against the approved experiment protocol.
- Review against PPA metrics.
- Review against reproducibility requirements.
- Review of N200 protection requirements.
- Review of the current experimental status.

Changes must not weaken N200 protection requirements.

Changes must not be used to bypass established synthesis or qualification gates.

Changes must not silently alter the meaning of previously reported results.

### 27.1 Versioning

A document version change must be reflected consistently in:

- Document header.
- Revision description.
- Change history.
- Final status.
- Associated evidence references, where applicable.

A version number must not be incremented without an actual documented change.

### 27.2 Compatibility Review

Any change affecting comparison definitions, power conventions, Liberty metadata interpretation, or evidence requirements must be reviewed against the relevant SH-01, SH-02, and SH-03 methodology.

A change that creates conflicting conventions must not be accepted without resolving the conflict.

### 27.3 Protected Baselines

A document update must not authorize modification of protected N200 or ICS55 V2 assets.

Any such proposal requires separate approval.

## 28. Change History

| Version | Status | Description |
|---|---|---|
| 1.0.0 | PLANNED | Initial temperature-corner evaluation methodology |
| 1.1.0 | PLANNED | Cross-methodology alignment with SH-01 v1.2.1, SH-02 v1.1.0, and SH-03 v1.1.0; clarified Liberty metadata, PVT comparison eligibility, power conventions, evidence integrity, and reproducibility requirements |

### 28.1 Version 1.1.0 Change Summary

Version 1.1.0 introduces the following methodological improvements:

1. Alignment with SH-01 switching-power conventions.
2. Alignment with SH-02 process metadata and comparison controls.
3. Alignment with SH-03 voltage metadata and comparison controls.
4. Explicit Liberty metadata inventory.
5. Explicit operating-condition integrity requirements.
6. Metric-specific comparison eligibility.
7. Temperature-only comparison classes.
8. Combined PVT comparison controls.
9. Explicit prohibition of assumed temperature sweeps.
10. Explicit prohibition of unsupported extrapolation.
11. Improved table-index and interpolation controls.
12. Power component separation.
13. Double-counting prevention.
14. Metric-specific coverage reporting.
15. Expanded source and result provenance.
16. Stronger reproducibility requirements.
17. Expanded experimental phase gates.
18. Expanded evidence package requirements.
19. Stronger N200 and ICS55 V2 protection.
20. Explicit separation of methodology completion from experiment execution.

Version 1.1.0 does not claim that the SH-04 experiment has been executed.

## 29. Final Status

Document: SH-04 — Temperature Corner Evaluation

Document ID: SH-04

Document Version: 1.1.0

Revision: Cross-Methodology Alignment

Methodology Status:

`PLANNED — EXPERIMENT NOT YET EXECUTED`

PDK: ASAP7 Predictive PDK v1.7

N200 Priority: YES

N300 Application: AFTER N200 CLOSURE AND EXPLICIT APPROVAL

Synthesis Authorization: NOT GRANTED

RTL Modification Authorization: NOT GRANTED

N200 ISA Modification Authorization: NOT GRANTED

ICS55 V2 Modification Authorization: NOT GRANTED

### 29.1 Final Methodology Statement

SH-04 establishes a controlled methodology for temperature-dependent characterization of the ASAP7 v1.7 source libraries.

It completes the temperature component of the shared PVT characterization framework alongside:

- SH-02 — Process Corner Characterization.
- SH-03 — Voltage Scaling.

Together with SH-01, these documents establish the shared foundation for standard-cell and PVT characterization.

SH-04 requires temperature conditions to be discovered from source evidence, comparison conditions to be controlled, and every result to retain its original provenance and limitations.

The methodology explicitly distinguishes temperature-only comparisons from partially controlled comparisons, combined PVT comparisons, and incompatible comparisons.

Power analysis must follow the conventions established by SH-01 Section 14.3.

All results must preserve the distinction between source-model values, extracted data, permitted interpolation, derived calculations, and tool-generated estimates.

The methodology does not authorize synthesis, RTL modification, ISA modification, physical implementation, or changes to ICS55 V2.

Methodology definition does not constitute experiment execution, engineering qualification, silicon validation, or authorization to synthesize.

### 29.2 Final Protection Statement

The following project baselines remain protected:

- N200 ISA v2.0.0.
- Approved N200 RTL.
- Approved N200 verification assets.
- ICS55 V2.
- Official N200 AI-NATIVE reference frequency of 75 MHz.

No change to these baselines is authorized by SH-04 v1.1.0.

### 29.3 Document Closure

SH-04 v1.1.0 is a methodology document.

Its documentary completion must be verified independently from:

- PDK acquisition.
- Experimental execution.
- Experimental validation.
- N200 synthesis authorization.
- Physical-design evaluation.
- N200 research closure.

The experiment remains pending until the required source data, execution records, validation evidence, and acceptance criteria have been independently reviewed.

---

# END OF SH-04 — TEMPERATURE CORNER EVALUATION

Document Version: 1.1.0
Revision: Cross-Methodology Alignment
Status: PLANNED — EXPERIMENT NOT YET EXECUTED
PDK: ASAP7 Predictive PDK v1.7
Architecture Priority: N200 AI-NATIVE
ISA Baseline: N200 ISA v2.0.0
Official Reference Frequency: 75 MHz
ICS55 V2: PROTECTED — NO MODIFICATIONS AUTHORIZED
Synthesis Authorization: NOT GRANTED
RTL Modification Authorization: NOT GRANTED

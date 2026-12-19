
SH-03 — Voltage Scaling

Program: AINeuronX N200 AI-NATIVE — ASAP7 Research Program
Research ID: SH-03
Document: "research/asap7/shared/SH-03_VOLTAGE_SCALING.md"
Document Version: 1.1.0
Revision: Cross-Methodology Alignment
Status: PLANNED — EXPERIMENT NOT YET EXECUTED
Technology: ASAP7 Predictive 7nm FinFET
PDK Target: ASAP7 v1.7
Current Architecture Priority: N200 AI-NATIVE
Research Classification: Shared Research Infrastructure
Related Research: SH-01, SH-02, SH-04, SH-05
Governing Protocol: "EXPERIMENT_PROTOCOL.md" v2.0.0
Related Measurement Methodology: "PPA_METRICS.md" v2.0.0
Related Reproducibility Methodology: "REPRODUCIBILITY.md" v2.0.0
Power Convention Reference: SH-01 v1.2.1, Section 14.3
Process Characterization Reference: SH-02 v1.1.0

---

1. Purpose

This document defines the experimental methodology for SH-03 Voltage Scaling.

The objective is to establish a traceable and technically consistent evaluation of voltage-dependent behavior represented by the applicable ASAP7 v1.7 technology and standard-cell library models.

The characterization must identify the voltage conditions actually supported by the acquired source models, verify their provenance and operating-condition declarations, and evaluate changes in timing and power characteristics under controlled and comparable conditions.

SH-03 establishes a common voltage-scaling methodology for the AINeuronX N200 ASAP7 research program.

The experiment must distinguish voltage-dependent effects from process-dependent and temperature-dependent effects.

The experiment must also distinguish:

- Source-declared operating conditions.
- Directly extracted Liberty values.
- Values obtained through permitted table interpolation.
- Calculated comparisons and sensitivity metrics.
- Tool-generated estimates.
- Derived or normalized model information.
- Unavailable, unsupported, or incompatible information.

The power methodology must use the switching-activity conventions defined by SH-01 Section 14.3. SH-03 must not introduce an alternative or ambiguous definition of switching activity.

Timing and power model compatibility must be evaluated independently. A model suitable for timing comparison is not automatically suitable for power comparison.

The existence of this specification does not establish that the experiment has been executed, that a voltage condition has been validated, or that a particular voltage is suitable for an N200 implementation.

No voltage-scaling characteristic may be reported as verified without supporting source data, documented conditions, and reproducible evidence.

2. Research Objectives

SH-03 must establish:

1. An inventory of voltage conditions actually represented in the acquired ASAP7 v1.7 source.
2. Identification of the exact Liberty files associated with each discovered voltage condition.
3. Verification of source-declared nominal voltage and operating-condition metadata.
4. Identification of the process and temperature conditions associated with each voltage model.
5. Verification of model completeness and structural consistency.
6. Evaluation of cell-level timing differences across comparable voltage conditions.
7. Evaluation of available leakage-power differences.
8. Evaluation of available internal-power differences.
9. Evaluation of dynamic-power implications when supported by compatible models and documented activity assumptions.
10. Identification of missing, incomplete, unsupported, or incompatible voltage models.
11. A reproducible voltage-scaling comparison dataset.
12. A traceable record linking every result to its source files, revisions, tools, and execution conditions.
13. Explicit documentation of uncertainty and predictive-model limitations.
14. A controlled voltage-characterization baseline for subsequent N200 ASAP7 research.
15. Consistent application of SH-01 switching-power conventions.
16. Explicit separation of Liberty internal power and externally calculated capacitive switching power.
17. Metric-specific timing and power compatibility classifications.
18. Controlled interpolation rules for applicable Liberty timing and power tables.
19. Explicit numerical precision, comparison tolerance, and missing-data handling.
20. A reproducible record of all model transformations and calculations.

No unavailable value may be silently estimated or substituted.

3. Scope

The initial SH-03 scope covers voltage-dependent characterization using applicable ASAP7 v1.7 source models.

The research must use only source files whose provenance can be established through the approved PDK acquisition and provenance records.

3.1 Included Activities

SH-03 includes:

- Voltage-condition source-file discovery.
- Liberty operating-condition inspection.
- Voltage metadata extraction.
- Process, voltage, and temperature condition mapping.
- Library-family and voltage-model identity mapping.
- Source integrity verification.
- Structural model validation.
- Cross-voltage model comparison.
- Cell-level timing comparison.
- Available leakage-power comparison.
- Available internal-power comparison.
- Dynamic-power analysis when the required data and assumptions exist.
- Switching-activity convention identification.
- Power-component separation and double-counting assessment.
- Voltage-condition compatibility assessment.
- Metric-specific model compatibility assessment.
- Model completeness assessment.
- Controlled static timing evaluation when compatible models and approved tools are available.
- Permitted Liberty table interpolation within declared index ranges.
- Reproducible evidence generation.
- Documentation of limitations and unresolved conditions.

3.2 Excluded Activities

The following activities are outside the direct scope of SH-03:

- Independent process-corner characterization, assigned to SH-02.
- Independent temperature-corner characterization, assigned to SH-04.
- Broad standard-cell library qualification, assigned to SH-05.
- Full N200 RTL synthesis.
- N200 architecture-specific timing closure.
- N200 floorplanning.
- N200 placement and routing.
- Full-chip power qualification.
- Transistor-level process simulation.
- Foundry process qualification.
- Fabricated-silicon measurement.
- Manufacturing qualification.
- Commercial silicon signoff.
- Authorization to modify the approved N200 architecture or RTL.
- Authorization to change the official N200 reference frequency.
- Authorization to modify ICS55 V2.
- Unsupported voltage extrapolation.
- Extrapolation of timing or power tables beyond declared index ranges.
- Substitution of missing model data with assumed or inferred values.

3.3 Research Boundary

SH-03 evaluates voltage-dependent model behavior.

It does not establish that a particular voltage is universally optimal, safe for a fabricated device, or supported by a production semiconductor process.

A voltage-scaling result must always identify the exact source library, process condition, temperature condition, analysis configuration, and applicable limitations.

The experiment must not extrapolate beyond the voltage conditions supported by the characterized source models.

The experiment must not extrapolate Liberty table values beyond their declared input-transition, output-load, or other applicable index ranges.

Any result obtained through interpolation must be identified as interpolated rather than directly extracted.

4. Relationship with SH-01, SH-02, SH-04, and SH-05

SH-03 depends on source traceability and cell-model information established by the shared research methodology.

4.1 Relationship with SH-01 — Standard Cell Characterization

SH-01 characterizes individual standard-cell properties.

SH-03 uses the applicable cell inventory and source-model traceability to evaluate voltage-dependent changes in cell characteristics.

SH-01 provides cell-level identity, source information, and the approved switching-power conventions.

SH-03 evaluates how available model characteristics differ across voltage conditions.

SH-03 must adopt the two switching-activity conventions defined in SH-01 Section 14.3:

- Convention A — RISING_TRANSITION.
- Convention B — TOTAL_TRANSITIONS.

The selected convention must be explicitly recorded for every externally calculated capacitive switching-power result.

An SH-01 PASS does not automatically establish an SH-03 PASS.

An SH-03 PASS does not automatically establish complete library qualification.

4.2 Relationship with SH-02 — Process Corner Characterization

SH-02 evaluates process-dependent model variation.

SH-03 must not attribute a timing or power difference exclusively to voltage variation when the compared models also use different process conditions.

For voltage-only comparisons, process must be held constant whenever compatible source models permit it.

If process cannot be held constant, the comparison must be identified as a combined PVT comparison rather than an isolated voltage-scaling result.

The exact process-corner identity must be preserved in every comparison record.

SH-03 must follow the SH-02 requirements for:

- Extraction of source-declared process metadata.
- Operating-condition identification.
- Model compatibility.
- Timing-table structure and index preservation.
- Power-table structure and index preservation.
- Interpolation restrictions.
- Explicit treatment of conflicting or missing metadata.

A process declaration that cannot be resolved must not be silently treated as equivalent to another process condition.

4.3 Relationship with SH-04 — Temperature Corner Evaluation

SH-04 evaluates temperature-dependent behavior.

SH-03 must not attribute a difference exclusively to voltage variation when the compared models also use different temperature conditions.

For voltage-only comparisons, temperature must be held constant whenever compatible source models permit it.

If temperature cannot be held constant, the comparison must be identified as a combined PVT comparison.

The exact temperature value, original unit, normalized value, and source declaration must be preserved.

4.4 Relationship with SH-05 — Library Characterization

SH-05 evaluates broader library organization, completeness, compatibility, and implementation-resource characteristics.

SH-03 records voltage-condition availability and voltage-dependent model observations.

SH-03 must not produce broad library rankings or library-selection conclusions.

An SH-03 PASS does not establish an SH-05 PASS.

4.5 Separation Rules

Research line| Primary responsibility
SH-01| Individual standard-cell characterization
SH-02| Process-corner characterization
SH-03| Voltage-scaling evaluation
SH-04| Temperature-corner evaluation
SH-05| Broader library characterization

Shared source files and evidence may be referenced across these research lines.

Their experiment identifiers, acceptance decisions, and results must remain independent.

4.6 Cross-Methodology Consistency

SH-03 must not redefine a convention already established by SH-01 or SH-02.

If a conflict is discovered between a source model, tool interpretation, or methodology document, the conflict must be recorded and resolved through an explicit review.

The experiment must not silently select whichever interpretation produces a preferred result.

Any unresolved conflict affecting a metric must classify that metric as BLOCKED or NOT_EVALUATED.

5. PDK Provenance Requirements

No SH-03 execution may begin without identifying the exact source of the models under evaluation.

5.1 Authoritative Source

Primary upstream repository:

"https://github.com/The-OpenROAD-Project/asap7"

Official project documentation:

"https://asap.asu.edu/"

PDK target:

- Technology: ASAP7 Predictive 7nm FinFET.
- Release target: ASAP7 v1.7.
- Release identifier: "r1p7".

The actual upstream commit used by the experiment must be recorded as a complete Git commit SHA.

The current acquisition baseline identifies the pinned upstream commit:

"d24f8b857ff74cf5b21ab18a7e1b11a3954c449b"

Every SH-03 execution must verify that the active source revision matches its recorded experiment inputs.

The identifier above is an acquisition baseline, not a substitute for verifying the actual source revision used by a particular experiment.

5.2 Required Provenance Information

Item| Requirement
PDK identity| ASAP7
PDK version target| 1.7
Upstream repository| Exact repository URL
Upstream commit| Complete Git commit SHA
Submodule revisions| Complete revisions where applicable
Library family| Exact source family
Liberty file| Exact source path and filename
Operating conditions| Exact source declarations
Process identifier| Source-declared value or explicit unavailable status
Voltage| Source-declared value and unit
Temperature| Source-declared value and unit
File integrity| SHA-256
Acquisition record| Project provenance manifest
License information| Identified and reviewed status
Library units| Original source declarations
Model format| Exact format and applicable version
Derived model status| Original / derived / normalized
Transformation provenance| Exact procedure and tool version, if applicable

5.3 Acquisition Qualification Boundary

The current PDK acquisition audit establishes source identity, pinned revision, submodule revisions, local file inventory, and local checksum inventory.

The provenance manifest does not establish independent vendor checksum authentication or completed licensing review.

SH-03 must preserve these distinctions.

A successful acquisition audit is not equivalent to complete voltage-model qualification.

5.4 Source Integrity

Original upstream source files must remain unchanged.

The experiment must not silently modify:

- Liberty files.
- LEF files.
- Technology files.
- PDK configuration files.
- Original source manifests.

If a derived or normalized model is required:

1. Preserve the original source file.
2. Generate a separate derived file.
3. Record the original SHA-256.
4. Record the derived-file SHA-256.
5. Document the transformation.
6. Identify the exact tool and version.
7. Preserve the transformation command or script.
8. Document the reason for the transformation.
9. Identify every analysis that used the derived file.
10. Record whether the transformation changes units, values, table structure, or metadata.
11. Preserve a machine-readable transformation manifest where applicable.

A derived model must never replace original source evidence.

A locally generated SHA-256 proves consistency with the recorded local file. It does not independently authenticate the file against a vendor-published checksum.

5.5 Source Metadata Preservation

For every applicable Liberty library, preserve the original declarations of:

- "nom_process".
- "nom_voltage".
- "nom_temperature".
- "operating_conditions".
- "process".
- "voltage".
- "temperature".
- "default_operating_conditions".
- "time_unit".
- "voltage_unit".
- "current_unit".
- "leakage_power_unit".
- "power_unit".
- "capacitive_load_unit".

The exact attribute or group may be absent from a particular source file.

Absence must be recorded as unavailable. It must not be filled using a value copied from another file without an explicitly documented source relationship.

Conflicting declarations must be retained and classified for review.

6. Voltage-Condition Identification

The experiment must discover voltage conditions from actual source data.

It must not infer voltage availability solely from directory names, filename fragments, naming conventions, or assumed industry conventions.

6.1 Discovery Sources

Inspect applicable:

- Liberty filenames.
- Liberty library declarations.
- Operating-condition groups.
- Nominal voltage attributes.
- Related voltage metadata.
- Library configuration files.
- Source documentation.
- Model-generation or characterization metadata.
- Applicable tool configuration files.

Every discovered voltage condition must be linked to its original source file and source revision.

6.2 Voltage Identity

Each discovered voltage-condition record must preserve, when available:

- Original voltage-condition identifier.
- Source library identifier.
- Library family.
- Liberty filename.
- Operating-condition group name.
- Source-declared voltage value.
- Original voltage unit.
- Normalized voltage value in volts.
- Source-declared process value.
- Source-declared temperature.
- Timing-model availability.
- Leakage-power model availability.
- Internal-power model availability.
- Source-file SHA-256.
- Discovery status.
- Validation status.

The experiment must preserve original identifiers.

Any normalized identifier used for analysis must be stored separately and linked to the original source declaration.

6.3 Voltage Units and Normalization

Voltage values must be normalized to volts for numerical comparison.

The original source representation and unit must always be retained.

Normalization must be explicit, deterministic, and documented.

The experiment must not assume that an unlabelled numeric value is expressed in volts.

If the unit cannot be established from source declarations or authoritative documentation, the voltage condition must be classified as "UNRESOLVED".

A normalized value must never replace the original source value.

Rounding for display must not alter the underlying stored value or calculation precision.

6.4 Operating-Condition Consistency

A voltage condition is not fully identified by its nominal voltage alone.

The experiment must also identify the associated:

- Process condition.
- Temperature condition.
- Library family.
- Operating-condition declaration.
- Model revision.
- Applicable Liberty units.
- Model-generation or characterization identity, when available.

Two models must not be considered equivalent solely because their nominal voltages match.

6.5 Voltage Metadata Conflict Resolution

If library-level nominal voltage and operating-condition voltage declarations disagree:

1. Preserve both original declarations.
2. Record their source locations.
3. Identify the exact Liberty file and library group.
4. Do not silently choose one value.
5. Mark the voltage identity as CONFLICTED or UNRESOLVED.
6. Block isolated voltage comparisons that depend on the unresolved value.
7. Record the resolution decision and supporting evidence if the conflict is later resolved.

A tool-selected default operating condition must be recorded separately from the complete set of operating conditions declared in the source.

7. Voltage-Model Inventory

Before comparing voltage conditions, the experiment must generate an inventory of available models.

7.1 Inventory Requirements

The inventory must identify:

1. All discovered Liberty files within the approved source scope.
2. All discovered library declarations.
3. All operating-condition groups.
4. All source-declared voltage values.
5. All associated process declarations.
6. All associated temperature declarations.
7. All available timing models.
8. All available power models.
9. Missing or incomplete model data.
10. Duplicate or conflicting declarations.
11. Library-family coverage.
12. Source-file integrity information.
13. Declared library units.
14. Timing-table index definitions.
15. Power-table index definitions.
16. Model compatibility by metric.
17. Original and derived model distinctions.

7.2 Coverage Matrix

A voltage coverage matrix must be generated.

At minimum, it must use the following dimensions:

Dimension| Required record
Library family| Exact family identifier
Process| Source-declared condition
Voltage| Source-declared value
Temperature| Source-declared value
Timing| Available / unavailable
Leakage power| Available / unavailable
Internal power| Available / unavailable
Model integrity| Verified / failed / unresolved
Timing compatibility| Compatible / partial / incompatible / not evaluated
Power compatibility| Compatible / partial / incompatible / not evaluated
Source revision| Exact revision
Source integrity| Verified / failed / unresolved

No missing cell in this matrix may be filled using assumptions.

7.3 Availability Classification

Each discovered condition must be assigned one of the following statuses:

- "AVAILABLE"
- "AVAILABLE_PARTIAL"
- "UNAVAILABLE"
- "UNRESOLVED"
- "INCOMPATIBLE"
- "NOT_EVALUATED"

The classification must be supported by evidence.

A condition classified as "AVAILABLE_PARTIAL" must identify precisely which model components are missing.

7.4 No Assumed Voltage Sweep

SH-03 does not prescribe a fabricated voltage sweep or a set of voltage points that the acquired PDK must support.

The experiment must first discover the actual characterized voltage conditions.

Only source-supported conditions may be included in a direct model comparison.

A requested voltage point absent from the source models must be reported as unavailable, not generated through undocumented extrapolation.

7.5 Inventory Integrity

The inventory must preserve:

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

8. Controlled Experimental Design

The central requirement of SH-03 is to isolate voltage-dependent behavior.

8.1 Independent Variable

The independent variable is the source-supported nominal voltage condition.

The experiment must preserve the exact voltage value and source declaration for each model.

8.2 Controlled Variables

The following variables must be held constant for an isolated voltage comparison whenever compatible models permit:

- Process corner.
- Temperature.
- Library family.
- Cell identity.
- Timing-model type.
- Analysis tool and version.
- Analysis configuration.
- Input slew.
- Output load.
- Transition direction.
- Timing arc.
- Input vector or activity assumptions for power analysis.
- Relevant operating conditions.
- Applicable model units.
- Applicable table-index ranges.
- Calculation precision and comparison method.

Any variable that cannot be held constant must be documented.

8.3 Comparison Classes

Every comparison must be assigned one of these classes:

CLASS A — ISOLATED VOLTAGE COMPARISON

Process, temperature, library family, cell identity, and applicable analysis conditions are equivalent. Voltage is the controlled independent variable.

CLASS B — PARTIALLY CONTROLLED VOLTAGE COMPARISON

Voltage is compared across models with one or more additional differences that cannot be eliminated. Every additional difference must be identified.

CLASS C — COMBINED PVT COMPARISON

Voltage, process, and/or temperature differ simultaneously. Results must not be represented as isolated voltage effects.

CLASS D — INCOMPATIBLE COMPARISON

The models do not provide a technically valid basis for direct comparison.

CLASS D comparisons must not contribute to quantitative voltage-scaling conclusions.

8.4 Pairing Rules

Where possible, compare the same standard cell and equivalent timing or power arcs across voltage conditions.

The experiment must preserve the identity of each matched cell.

If a cell or arc does not exist in every compared model, report the missing coverage.

Do not replace a missing cell with a supposedly equivalent cell without an explicit equivalence methodology and separate classification.

8.5 Comparison Eligibility

A comparison is eligible for isolated voltage analysis only when:

1. Source provenance is established.
2. The voltage declarations are valid and interpretable.
3. Process conditions are equivalent.
4. Temperature conditions are equivalent.
5. Library family and cell identity are compatible.
6. Model structures are suitable for the selected metric.
7. Analysis conditions are controlled.
8. Required evidence is retained.
9. Units and table-index semantics are compatible.
10. Any interpolation is permitted by the applicable model and documented methodology.

If these requirements are not satisfied, the comparison must be downgraded to the appropriate comparison class or rejected.

8.6 Metric-Specific Eligibility

Eligibility must be evaluated separately for each metric.

At minimum, the experiment must distinguish:

- Timing compatibility.
- Leakage-power compatibility.
- Internal-power compatibility.
- External capacitive switching-power compatibility.

A model pair may be eligible for timing comparison but ineligible for power comparison.

A single general-purpose compatibility flag must not conceal metric-specific incompatibility.


9. Timing Characterization

SH-03 evaluates timing characteristics represented by the available source models.

9.1 Timing Data

Where available, inspect:

- Cell propagation delay.
- Rise delay.
- Fall delay.
- Transition time.
- Output slew.
- Timing arcs.
- Related timing tables.
- Input transition dependencies.
- Output capacitance dependencies.
- Timing constraints associated with sequential cells.
- Timing sense and timing type.
- Conditional timing arcs.
- Related operating-condition declarations.

The original model values, table indices, and units must be preserved.

9.2 Controlled Timing Evaluation

For each eligible cell and timing arc:

1. Identify the source library and cell.
2. Identify the exact timing arc.
3. Identify the input transition condition.
4. Identify the output load condition.
5. Identify the process condition.
6. Identify the temperature condition.
7. Identify the voltage condition.
8. Identify the timing sense and timing type.
9. Extract or evaluate the applicable timing values.
10. Preserve the original data and table indices.
11. Calculate the comparison using the defined normalization rules.
12. Record whether each value was directly extracted or interpolated.
13. Preserve the analysis tool, version, and configuration.

The same analysis assumptions must be used across compared voltage conditions.

9.3 Timing Difference

For a comparable timing metric (T), the absolute difference is:

\[
\Delta T = T_{V_2} - T_{V_1}
\]

The percentage difference relative to the reference condition is:

\[
\Delta T_{\%} =
\frac{T_{V_2}-T_{V_1}}{T_{V_1}}\times 100
\]

The reference voltage must be explicitly identified.

The percentage calculation is BLOCKED if the reference timing value is zero, missing, invalid, or not comparable.

A positive or negative result must not be interpreted without stating the direction of the comparison.

9.4 Timing-Table Compatibility

Before comparing timing-table values, verify:

- Equivalent timing arc identity.
- Equivalent timing type.
- Equivalent timing sense.
- Compatible timing condition.
- Compatible input transition definition.
- Compatible output load definition.
- Compatible table dimensions.
- Compatible table-index semantics.
- Compatible time units.
- Compatible operating conditions.
- Compatible model structure.

A table with a different structure or meaning must not be treated as directly equivalent merely because it contains a similar number of values.

9.5 Timing-Table Interpolation

Interpolation may be used only when the requested input point lies within the declared range of every required table index.

The following rules apply:

1. Preserve the original table indices and values.
2. Preserve the exact index units and ordering.
3. Identify the requested input-transition and output-load values.
4. Verify that each requested value lies within its corresponding declared index range.
5. Record the interpolation method.
6. Record the exact source table and source-file hash.
7. Record the interpolation tool or script and version.
8. Record numerical precision and rounding policy.
9. Identify the resulting value as INTERPOLATED.
10. Retain the original table values alongside the interpolated result.

Extrapolation outside a declared table-index range is prohibited.

If the requested point lies outside the supported range, classify the requested timing value as NOT_AVAILABLE or BLOCKED.

Do not clamp an out-of-range value to the nearest index and present it as an interpolated result.

Do not silently extend, regenerate, or synthesize Liberty table indices.

If the compared voltage models have different index ranges, only common supported regions may be used for direct comparison.

The common-region selection must be documented.

9.6 Timing Precision and Tolerance

Every timing comparison must record:

- Original source precision.
- Extraction precision.
- Interpolation precision, if applicable.
- Calculation precision.
- Display precision.
- Rounding method.
- Absolute comparison tolerance.
- Relative comparison tolerance, if applicable.

Tolerances must be defined before interpreting the comparison results.

A tolerance must not be selected retrospectively to convert a failed comparison into a passing result.

If source precision is insufficient to support a requested tolerance, the result must be classified as INDETERMINATE or NOT_EVALUATED.

9.7 Timing Interpretation

Voltage-dependent timing changes must be reported as observations from the available predictive models.

The experiment must not assume a universal linear relationship between voltage and delay.

No timing result may be extrapolated to unsupported voltage conditions.

The experiment must distinguish:

- Directly extracted timing values.
- Interpolated timing values.
- Tool-generated timing estimates.
- Calculated timing differences.
- Derived timing sensitivity.

These categories must not be merged without explicit identification.

9.8 Timing Limit

A cell-level timing comparison does not establish:

- Full N200 timing closure.
- Clock-tree feasibility.
- Routed interconnect timing.
- Signal-integrity closure.
- Setup or hold closure.
- Silicon operating frequency.
- Production timing qualification.

10. Power Characterization

Power evaluation must distinguish the different power components represented by the available models.

SH-03 must apply the switching-power conventions defined in SH-01 Section 14.3.

The experiment must not use an ambiguous switching-activity factor.

10.1 Leakage Power

Where available, inspect:

- Leakage-power values.
- Related cell states.
- State-dependent leakage declarations.
- Operating-condition associations.
- Units and source metadata.
- Applicable temperature and voltage declarations.
- Applicable process declarations.

Leakage comparisons must use equivalent cell identities and compatible operating conditions.

The experiment must preserve the exact source attribute, group, or model element from which each leakage value was extracted.

A missing leakage value must not be interpreted as zero leakage.

10.2 Internal Power

Where available, inspect:

- Internal-power groups.
- Related timing or power arcs.
- Rise and fall transitions.
- State-dependent conditions.
- Input transition assumptions.
- Related model tables.
- Applicable power-table indices.
- Source-declared units.
- Operating-condition associations.

Internal-power comparisons must preserve the exact arc and operating conditions.

The experiment must identify whether the source model represents energy, power, or another quantity as defined by the applicable Liberty format and tool interpretation.

A value must not be converted between energy and power without the required time or event-rate information.

10.3 External Capacitive Switching Power

External capacitive switching power may be calculated only when the required effective switched capacitance, voltage, frequency, and switching activity are available and documented.

The experiment must use one of the two SH-01 Section 14.3 conventions.

CONVENTION A — RISING_TRANSITION

The activity factor alpha_01 counts low-to-high charging events per cycle.

The external capacitive switching-power relationship is:

\[
P_{\text{switching}} =
\alpha_{01} C_{\text{eff}} V^2 f
\]

The energy associated with one complete low-to-high supply charging event is:

\[
E_{01} = C_{\text{eff}} V^2
\]

No additional factor of one-half is applied to this convention.

CONVENTION B — TOTAL_TRANSITIONS

The activity factor alpha_T counts all transitions, including rising and falling transitions.

The external capacitive switching-power relationship is:

\[
P_{\text{switching}} =
\frac{1}{2}\alpha_T C_{\text{eff}} V^2 f
\]

The average energy per transition under this convention is:

\[
E_{\text{transition}} =
\frac{1}{2}C_{\text{eff}} V^2
\]

The factor of one-half is required by this activity-factor definition.

10.4 Switching-Activity Requirements

Every external switching-power calculation must record:

- Selected convention: RISING_TRANSITION or TOTAL_TRANSITIONS.
- Exact definition of the activity factor.
- Activity-factor value.
- Observation window.
- Number of observed cycles.
- Number of rising events, if available.
- Number of total transitions, if available.
- Event or trace source.
- Clock or event frequency.
- Effective switched capacitance.
- Capacitance source and unit.
- Voltage source and unit.
- Frequency source and unit.
- Calculation procedure.
- Analysis script and version.

The activity factor must not be assumed to represent the same event count under both conventions.

Under balanced stationary binary activity:

\[
\alpha_{01} = \frac{\alpha_T}{2}
\]

Under that condition, the two expressions are equivalent.

This equivalence must not be assumed for asymmetric, non-stationary, or otherwise unbalanced activity.

If the activity distribution is not established, the experiment must not claim that the two conventions produce equivalent results.

10.5 Effective Capacitance

C_eff must represent the effective capacitance switched under the documented analysis boundary.

The experiment must identify whether the capacitance includes:

- Cell input capacitance.
- Net capacitance.
- Explicit load capacitance.
- Extracted interconnect capacitance.
- Other modeled capacitive contributions.

The same capacitance contribution must not be counted more than once.

A nominal capacitance copied from an unrelated cell, library, or voltage condition must not be substituted.

If the effective switched capacitance cannot be established, the external switching-power calculation must be classified as BLOCKED or NOT_EVALUATED.

10.6 Power-Table Interpolation

Liberty internal-power and other applicable power tables may be interpolated only within their declared index ranges.

Before interpolation, verify:

- Equivalent power-arc identity.
- Equivalent transition direction.
- Compatible timing or power conditions.
- Compatible table dimensions.
- Compatible index meanings.
- Compatible input-transition ranges.
- Compatible output-load ranges, where applicable.
- Compatible units.
- Compatible operating conditions.

Preserve the original table indices and values.

Record the interpolation method, tool or script version, numerical precision, and source-file hash.

Extrapolation outside a declared power-table index range is prohibited.

If a requested point lies outside the supported range, classify the value as NOT_AVAILABLE or BLOCKED.

If compared voltage models have different index ranges, only the common supported region may be used for direct comparison.

10.7 Power-Component Separation

The following components must remain distinct:

- Leakage power.
- Liberty internal power.
- Externally calculated capacitive switching power.
- Other power components, if separately supported by source evidence.

A combined result may be calculated only when the component definitions, units, operating conditions, and analysis boundaries are compatible.

Before combining internal power and external switching power, determine whether the Liberty internal-power model already includes the relevant capacitive switching contribution.

The experiment must not double-count:

- Cell internal power.
- Output load charging or discharging.
- External net switching power.
- Interconnect power.
- Any other overlapping modeled contribution.

If the overlap between two components cannot be determined, their combined total must be classified as BLOCKED.

The individual component values may still be reported separately when independently valid.

10.8 Dynamic Power Interpretation

A reduction in one power component does not automatically imply a reduction in total power.

Power comparisons must identify the activity assumptions, operating conditions, cell coverage, capacitance boundary, and model availability.

A simplified capacitive switching estimate is not a complete cell or chip power model.

No full-chip power conclusion may be inferred from isolated cell-level measurements.

11. Voltage-Scaling Calculations

All calculations must use source-supported values and explicitly documented units.

Every calculation must preserve its input values and identify whether each input was directly extracted, interpolated, tool-generated, or derived.

11.1 Voltage Difference

For two supported voltage conditions:

\[
\Delta V = V_2 - V_1
\]

11.2 Relative Voltage Difference

\[
\Delta V_{\%} =
\frac{V_2-V_1}{V_1}\times 100
\]

The reference voltage must be nonzero and explicitly identified.

11.3 Timing Sensitivity

Where sufficient compatible measurements exist, a finite-difference timing sensitivity may be calculated:

\[
S_T =
\frac{T_{V_2}-T_{V_1}}{V_2-V_1}
\]

Units must be reported, for example, time per volt.

This is a finite-difference comparison over the selected voltage interval. It must not be described as a universal physical derivative or extrapolated beyond the evaluated interval.

11.4 Power Sensitivity

Where sufficient compatible measurements exist:

\[
S_P =
\frac{P_{V_2}-P_{V_1}}{V_2-V_1}
\]

Units must be reported.

The result must identify the power component and its associated operating conditions.

An external capacitive switching-power sensitivity must also identify the selected SH-01 switching-activity convention and all activity and capacitance assumptions.

11.5 Reference Conditions

Every percentage or sensitivity result must identify:

- Reference voltage.
- Comparison voltage.
- Reference process.
- Reference temperature.
- Library family.
- Cell and arc, where applicable.
- Measurement type.
- Units.
- Source evidence.
- Model compatibility status.
- Extraction or interpolation status.
- Calculation precision.

11.6 Invalid Calculations

A calculation must be classified as unavailable when:

- The reference value is missing.
- The reference value is zero where division is required.
- Units cannot be normalized.
- The compared models are incompatible.
- Required operating conditions are unknown.
- The underlying metric is not available.
- The required table index lies outside its declared range.
- The calculation depends on an unresolved metadata conflict.
- The required switching-activity convention or input definition is unknown.

No missing input may be silently replaced with zero.

11.7 Numerical Precision and Tolerances

Every derived calculation must record:

- Input precision.
- Intermediate calculation precision.
- Output precision.
- Rounding method.
- Absolute tolerance.
- Relative tolerance, where applicable.
- Comparison decision rule.

Tolerance values must be selected and documented before the comparison is evaluated.

A tolerance must not conceal incompatible source models or missing input data.

If numerical precision is insufficient to support a comparison, classify the result as INDETERMINATE or NOT_EVALUATED.

12. Library and Model Compatibility

A voltage comparison must not combine incompatible models.

Compatibility must be evaluated independently for timing and each power metric.

12.1 Compatibility Checks

Verify:

- Library family identity.
- Cell identity.
- Pin identity.
- Timing-arc identity.
- Power-arc identity.
- Operating-condition declarations.
- Timing-model structure.
- Power-model structure.
- Units.
- Source revision.
- File integrity.
- Applicable model conventions.
- Table dimensions.
- Table-index definitions.
- Table-index ranges.
- Transition definitions.
- Conditional model requirements.

12.2 Missing Model Data

Missing timing or power data must be reported explicitly.

The experiment must not infer missing values from another library family or voltage condition.

Any derived value must be stored separately and clearly labelled as derived.

A missing value must never be converted to zero for convenience.

12.3 Structural Validation

The applicable Liberty files must be checked for:

- Successful parsing.
- Valid library declarations.
- Valid operating-condition declarations.
- Expected cell structures.
- Required timing and power groups.
- Consistent units.
- Duplicate or conflicting definitions.
- Malformed or incomplete data.
- Valid table dimensions.
- Valid table-index definitions.
- Consistent source metadata.

A successful parser invocation alone does not establish model correctness.

12.4 Timing Compatibility Status

Each timing-model comparison must receive an explicit status:

- "VALIDATED_FOR_COMPARISON"
- "PARTIALLY_VALIDATED"
- "INCOMPATIBLE"
- "INVALID"
- "BLOCKED"
- "NOT_EVALUATED"

The evidence supporting the status must be retained.

12.5 Power Compatibility Status

Each power-model comparison must receive an explicit status:

- "VALIDATED_FOR_COMPARISON"
- "PARTIALLY_VALIDATED"
- "INCOMPATIBLE"
- "INVALID"
- "BLOCKED"
- "NOT_EVALUATED"

The status must be assigned separately for:

- Leakage power.
- Internal power.
- External capacitive switching power.

A valid timing comparison does not establish a valid power comparison.

A valid leakage comparison does not establish a valid internal-power comparison.

12.6 Metric Compatibility Matrix

Every comparison record must identify compatibility by metric.

Metric| Compatibility status| Evidence
Timing| Explicit status| Timing model and arc evidence
Leakage power| Explicit status| Leakage model and condition evidence
Internal power| Explicit status| Internal-power group and table evidence
External switching power| Explicit status| Activity, capacitance, voltage, and frequency evidence

A metric that lacks sufficient evidence must be classified as BLOCKED or NOT_EVALUATED.

12.7 Interpolation Eligibility

Interpolation eligibility must be evaluated separately for each timing or power table.

A table is eligible for interpolation only when:

1. The source table is structurally valid.
2. The index definitions are understood.
3. The requested point lies within every required index range.
4. The table units are known.
5. The compared model conditions are compatible.
6. The interpolation method is documented.
7. The original source values are preserved.

No interpolation may be used to repair an incompatible model.

No extrapolation is permitted.

13. Toolchain and Execution Environment

Every executed SH-03 experiment must identify its toolchain.

13.1 Required Tool Information

Record, where applicable:

- Operating system.
- Operating-system version.
- CPU architecture.
- Python version.
- Liberty parsing tool and version.
- Static timing analysis tool and version.
- Power analysis tool and version.
- OpenSTA version, if used.
- Yosys version, if used.
- OpenROAD version, if used.
- Supporting dependencies.
- Execution scripts.
- Configuration files.
- Interpolation implementation and version.
- Numerical libraries and versions, if applicable.

Tools must be used only within their supported capabilities.

13.2 Tool Capability Boundaries

A tool-generated result must be classified according to what the tool actually evaluated.

For example:

- Liberty parsing is not timing validation.
- Cell-level timing analysis is not full-design timing closure.
- A power estimate is not fabricated-silicon power measurement.
- A successful script is not engineering acceptance.
- A table interpolation is not a direct source measurement.
- A model parser accepting a file does not establish that every model value is physically valid.
- A tool default operating condition is not proof that all source operating conditions were evaluated.

13.3 Tool Failures

Every relevant tool failure must be preserved.

The experiment must not suppress errors or convert a failed execution into a successful status.

Warnings must be recorded and evaluated for their impact on the result.

A failed extraction, parsing, interpolation, or calculation step must not produce a valid metric status.

13.4 Numerical Reproducibility

For calculations and interpolations, record:

- Exact input values.
- Exact input units.
- Numerical precision.
- Arithmetic or interpolation method.
- Rounding policy.
- Software implementation.
- Tool and dependency versions.
- Output values.
- Output precision.
- Any numerical warnings.

A result that cannot be reproduced from its recorded inputs and procedure must not be classified as reproducible.

14. Experimental Procedure

The following sequence governs SH-03 execution.

Phase 1 — Source Verification

1. Identify the approved PDK acquisition record.
2. Verify the pinned upstream revision.
3. Verify applicable submodule revisions.
4. Identify the active source directory.
5. Verify the source-file inventory.
6. Verify available checksum evidence.
7. Record unresolved licensing and provenance limitations.
8. Verify that source files remain unchanged.

Phase 2 — Voltage Discovery

1. Discover applicable Liberty files.
2. Extract library declarations.
3. Extract operating-condition groups.
4. Extract voltage declarations.
5. Extract process declarations.
6. Extract temperature declarations.
7. Extract applicable library units.
8. Normalize voltage units.
9. Generate the voltage coverage matrix.
10. Identify incomplete, conflicting, or unresolved models.

Phase 3 — Model Validation

1. Parse the applicable Liberty files.
2. Verify structural consistency.
3. Verify cell and arc coverage.
4. Verify timing-model availability.
5. Verify power-model availability.
6. Verify operating-condition consistency.
7. Verify source integrity.
8. Verify table structures and index definitions.
9. Classify timing compatibility.
10. Classify power compatibility separately by metric.

Phase 4 — Experimental Pairing

1. Select eligible voltage conditions.
2. Match equivalent process conditions.
3. Match equivalent temperature conditions.
4. Match library families.
5. Match cell identities.
6. Match timing and power arcs.
7. Verify table-index compatibility.
8. Record comparison classes.
9. Exclude incompatible comparisons.
10. Record metric-specific eligibility.

Phase 5 — Timing Evaluation

1. Extract source timing data.
2. Preserve original table indices and units.
3. Apply controlled input-transition and output-load conditions.
4. Verify that requested points are within declared table ranges.
5. Interpolate only within supported ranges when necessary.
6. Compare equivalent timing arcs.
7. Calculate absolute differences.
8. Calculate percentage differences where valid.
9. Record numerical precision and tolerances.
10. Preserve original and derived values.
11. Record limitations.

Phase 6 — Power Evaluation

1. Extract available leakage data.
2. Extract available internal-power data.
3. Identify dynamic-power inputs where available.
4. Select the SH-01 switching-activity convention for each external switching-power calculation.
5. Document activity assumptions and event counts.
6. Identify effective switched capacitance and its boundary.
7. Verify power-table index ranges.
8. Interpolate only within supported ranges when necessary.
9. Check for overlap and potential double counting.
10. Compare equivalent operating conditions.
11. Calculate supported differences.
12. Record numerical precision and tolerances.
13. Preserve original and derived values.
14. Record limitations.

Phase 7 — Evidence and Reproducibility

1. Generate experiment manifests.
2. Preserve exact commands.
3. Preserve tool versions.
4. Preserve source-file hashes.
5. Preserve original reports.
6. Preserve extracted datasets.
7. Preserve comparison scripts.
8. Preserve interpolation scripts and configuration.
9. Record warnings and failures.
10. Verify output integrity.
11. Prepare the experiment report.

Phase 8 — Engineering Review

1. Review source provenance.
2. Review voltage-condition coverage.
3. Review process and temperature controls.
4. Review model compatibility by metric.
5. Review timing results.
6. Review power results.
7. Review switching-activity conventions.
8. Review interpolation and numerical precision.
9. Review double-counting controls.
10. Review evidence completeness.
11. Review limitations.
12. Assign engineering validation status.
13. Record approval or rejection.

No phase may be marked complete without the required evidence.


15. Experimental Evidence Requirements

Every executed experiment must preserve sufficient evidence for independent review.

15.1 Required Evidence

The evidence package must include, where applicable:

- Experiment identifier.
- Experiment version.
- Execution timestamp in UTC.
- Repository commit SHA.
- PDK upstream commit SHA.
- Submodule revisions.
- Source-file inventory.
- Source-file SHA-256 values.
- Voltage coverage matrix.
- Process and temperature mapping.
- Liberty parser reports.
- Model validation reports.
- Cell and arc matching records.
- Original timing data.
- Original power data.
- Original Liberty table indices and values.
- Interpolated timing or power values, when applicable.
- Interpolation method and software version.
- Switching-activity convention.
- Switching-activity event counts and observation window.
- Effective switched-capacitance provenance.
- Power-component separation record.
- Double-counting assessment.
- Calculated comparison datasets.
- Numerical precision and tolerances.
- Tool versions.
- Execution commands.
- Configuration files.
- Analysis scripts.
- Warnings and errors.
- Reproducibility manifest.
- Engineering review record.

15.2 Evidence Integrity

Original source data and tool reports must remain unchanged.

Derived datasets must be stored separately.

Every derived artifact must identify its input artifacts and generation procedure.

Interpolated values must never replace original Liberty table data.

Any normalized or transformed model must retain a direct reference to its original source file and source hash.

15.3 Evidence Location

SH-03 evidence must be stored within the approved research evidence structure.

A proposed location is:

"research/asap7/reports/shared/SH-03/"

The actual evidence path must be recorded in the experiment manifest.

The experiment must not overwrite evidence from an earlier execution.

15.4 Evidence Classification

Each artifact must be classified as one of:

- "ORIGINAL_SOURCE"
- "SOURCE_METADATA"
- "TOOL_OUTPUT"
- "EXTRACTED_DATA"
- "INTERPOLATED_DATA"
- "DERIVED_DATA"
- "ANALYSIS_REPORT"
- "REPRODUCIBILITY_RECORD"
- "ENGINEERING_REVIEW"

15.5 Calculation Traceability

Every reported timing or power result must be traceable to:

1. Its original source file.
2. Its source-file SHA-256.
3. Its exact source library and cell.
4. Its operating-condition declaration.
5. Its original units.
6. Its extraction or interpolation procedure.
7. Its analysis tool or script.
8. Its numerical precision.
9. Its comparison configuration.
10. Its resulting evidence artifact.

A result without sufficient traceability must not be accepted as a verified experimental result.

16. Reproducibility Requirements

SH-03 must comply with "research/asap7/methodology/REPRODUCIBILITY.md" v2.0.0.

At minimum, every execution must preserve:

1. Exact source revisions.
2. Exact input-file hashes.
3. Tool versions.
4. Execution environment.
5. Configuration files.
6. Analysis scripts.
7. Commands and parameters.
8. Random seeds, if applicable.
9. Original outputs.
10. Derived outputs.
11. Interpolation procedures.
12. Comparison tolerances.
13. Numerical precision.
14. Switching-activity definitions and assumptions.
15. Known limitations.

Independent reproduction status must be recorded separately from execution status and engineering validation.

A completed execution is not automatically reproducible.

A reproducible execution is not automatically an engineering PASS.

A result classified as "NOT_TESTED" for independent reproduction must not be represented as independently reproduced.

16.1 Deterministic Calculations

Where deterministic calculations are expected, the same inputs, tool versions, configuration, and procedure should produce equivalent outputs within the declared numerical tolerance.

Any deviation must be recorded and investigated.

16.2 Interpolation Reproducibility

Every interpolated result must be reproducible from:

- Original table values.
- Original index values.
- Requested interpolation point.
- Interpolation method.
- Numerical precision.
- Software implementation.
- Tool and dependency versions.

The experiment must not rely on undocumented manual interpolation.

16.3 Activity-Trace Reproducibility

For external capacitive switching-power calculations, preserve the activity trace or the original evidence used to derive event counts.

If the original trace cannot be retained, preserve sufficient documented aggregate information to reproduce the activity factor and identify the limitation.

17. Acceptance Criteria

SH-03 acceptance requires evidence-based evaluation.

17.1 Source Acceptance

Required:

- PDK source identity is established.
- Applicable source revisions are recorded.
- Source-file integrity is checked.
- Voltage declarations are traceable.
- Original units are preserved.
- Unresolved provenance limitations are disclosed.
- Operating-condition conflicts are identified.
- Original source files remain unchanged.

17.2 Model Acceptance

Required:

- Applicable Liberty files are identified.
- Operating-condition declarations are inspected.
- Voltage values are interpreted consistently.
- Process and temperature conditions are recorded.
- Model structures are validated.
- Missing data are explicitly identified.
- Timing compatibility is classified.
- Power compatibility is classified separately by metric.
- Table dimensions and index definitions are validated.
- Units are compatible with the intended comparison.
- Interpolation eligibility is established where applicable.

17.3 Timing Acceptance

Required:

- Timing arcs are matched.
- Timing types and senses are compatible.
- Input-transition and output-load conditions are documented.
- Table-index ranges are preserved.
- Interpolation is restricted to declared ranges.
- Extrapolation is not performed.
- Original and interpolated values are distinguished.
- Calculation precision and tolerances are documented.
- Results are traceable to original evidence.

17.4 Power Acceptance

Required:

- Leakage, internal, and external switching power remain distinct.
- Power-model compatibility is evaluated separately by metric.
- SH-01 switching-activity conventions are applied consistently.
- Activity factors have explicit definitions.
- Effective switched capacitance is traceable.
- Frequency and voltage inputs are documented.
- Power-table interpolation is restricted to declared ranges.
- Potential double counting is evaluated.
- Unresolved overlap blocks combined power totals.
- Calculation precision and tolerances are documented.
- Results are traceable to original evidence.

17.5 Comparison Acceptance

Required:

- Comparison classes are assigned.
- Isolated voltage comparisons control process and temperature where possible.
- Cell and timing-arc identities are preserved.
- Power components remain distinct.
- Units are consistent.
- Calculations are traceable.
- Incompatible comparisons are excluded from isolated voltage conclusions.
- Missing or unsupported data are explicitly classified.

17.6 Evidence Acceptance

Required:

- Original source references are retained.
- Tool outputs are preserved.
- Scripts and commands are available.
- Input and output hashes are recorded.
- Experiment manifests are complete.
- Interpolation evidence is retained where applicable.
- Limitations are documented.
- Engineering review is recorded.

17.7 Acceptance Rule

An SH-03 PASS may be assigned only when all applicable acceptance requirements have been evaluated and supported by evidence.

If a requirement cannot be evaluated, its status must be reported as "NOT_TESTED", "NOT_AVAILABLE", "BLOCKED", or another applicable explicit status.

Missing data must not be interpreted as a successful result.

A successful tool invocation alone does not establish SH-03 acceptance.

A valid timing comparison does not automatically establish power acceptance.

A valid power comparison does not automatically establish timing acceptance.

Methodology-document approval does not establish experimental acceptance.

18. Status Classification

The following status dimensions must remain independent.

18.1 Execution Status

- "NOT_STARTED"
- "IN_PROGRESS"
- "COMPLETED"
- "FAILED"
- "BLOCKED"

18.2 Engineering Validation

- "NOT_EVALUATED"
- "PASS"
- "PASS_WITH_LIMITATIONS"
- "FAIL"

18.3 Reproducibility

- "NOT_TESTED"
- "REPRODUCIBLE"
- "PARTIALLY_REPRODUCIBLE"
- "NOT_REPRODUCIBLE"

18.4 Metric Availability

- "AVAILABLE"
- "PARTIALLY_AVAILABLE"
- "NOT_AVAILABLE"
- "NOT_APPLICABLE"

18.5 Metric Compatibility

- "VALIDATED_FOR_COMPARISON"
- "PARTIALLY_VALIDATED"
- "INCOMPATIBLE"
- "INVALID"
- "BLOCKED"
- "NOT_EVALUATED"

18.6 Calculation Status

- "DIRECTLY_EXTRACTED"
- "INTERPOLATED"
- "CALCULATED"
- "TOOL_GENERATED"
- "DERIVED"
- "BLOCKED"
- "NOT_EVALUATED"

These statuses describe the origin or availability of a value. They must not be used interchangeably.

18.7 Current SH-03 Status

Dimension| Current status
Execution| NOT_STARTED
Engineering validation| NOT_EVALUATED
Reproducibility| NOT_TESTED
Metric availability| NOT_EVALUATED
Timing compatibility| NOT_EVALUATED
Power compatibility| NOT_EVALUATED
Methodology document| PLANNED — EXPERIMENT NOT YET EXECUTED

This document defines a planned methodology.

It does not represent experimental execution or validation.

19. Reporting Requirements

The final SH-03 report must contain:

1. Executive summary.
2. Experiment identity.
3. PDK provenance.
4. Source revision information.
5. Voltage-condition inventory.
6. Process and temperature coverage.
7. Library-family coverage.
8. Model compatibility results by metric.
9. Timing comparison methodology.
10. Timing comparison results.
11. Leakage-power results.
12. Internal-power results.
13. External capacitive switching-power results, if available.
14. Switching-activity conventions and assumptions.
15. Power-component separation and double-counting assessment.
16. Dynamic-power results, if available.
17. Comparison classifications.
18. Interpolation records.
19. Numerical precision and tolerances.
20. Missing and unsupported conditions.
21. Evidence inventory.
22. Reproducibility status.
23. Engineering validation status.
24. Limitations and uncertainty.
25. Final engineering conclusion.

The report must distinguish observations from conclusions.

A comparison result must not be presented without its operating conditions and evidence reference.

19.1 Required Result Table

Where data are available, use a structure equivalent to:

Library| Cell| Process| Temperature| Voltage| Metric| Value| Unit| Calculation type| Compatibility| Evidence
Source family| Source cell| Source value| Source value| Source value| Timing or power metric| Extracted/calculated| Source unit| Direct/interpolated/derived| Explicit status| Artifact reference

19.2 Required Power Result Fields

Where applicable, every external capacitive switching-power result must additionally identify:

Field| Required information
Activity convention| RISING_TRANSITION or TOTAL_TRANSITIONS
Activity factor| Exact value and definition
Observation window| Exact interval
Event count| Rising events and/or total transitions
Effective capacitance| Value and unit
Capacitance boundary| Included contributions
Voltage| Source-supported value and unit
Frequency| Value and unit
Power equation| Exact convention-specific expression
Overlap assessment| Double-counting review
Evidence| Source and calculation artifacts

19.3 Result Classification

Each reported value must be classified as one of:

- DIRECTLY_EXTRACTED.
- INTERPOLATED.
- TOOL_GENERATED.
- CALCULATED.
- DERIVED.
- NOT_AVAILABLE.
- BLOCKED.
- NOT_EVALUATED.

No illustrative or placeholder value may be presented as an experimental result.

19.4 Comparison Reporting

Every comparison must identify:

- Reference condition.
- Comparison condition.
- Comparison class.
- Metric compatibility.
- Process equivalence.
- Temperature equivalence.
- Source model identity.
- Calculation method.
- Precision and tolerance.
- Evidence references.

A result from a CLASS B or CLASS C comparison must not be presented as an isolated voltage effect.

20. Uncertainty and Limitations

The report must identify uncertainty arising from:

- Predictive PDK models.
- Incomplete voltage coverage.
- Incomplete process or temperature coverage.
- Library-family differences.
- Cell and arc mismatches.
- Tool limitations.
- Model interpolation or normalization.
- Missing power data.
- Assumed switching activity.
- Input transition and output load assumptions.
- Effective capacitance uncertainty.
- Power-component overlap.
- Numerical precision.
- Rounding and tolerance selection.
- Incomplete provenance.
- Unverified vendor checksums.
- Unresolved licensing status.
- Incomplete or conflicting operating-condition metadata.

ASAP7 is a predictive research platform.

SH-03 results do not constitute fabricated-silicon measurements, foundry qualification, or production voltage limits.

No conclusion about safe operating voltage, reliability, lifetime, electromigration, or production margins may be inferred solely from this experiment.

No result may be generalized beyond the source models, process conditions, temperature conditions, voltage conditions, cells, arcs, and analysis assumptions actually evaluated.

21. Architecture and Implementation Protection

SH-03 must preserve the approved N200 architecture.

21.1 N200 ISA

The approved N200 ISA baseline remains:

"N200 ISA v2.0.0"

SH-03 does not authorize ISA changes.

21.2 N200 Functional Architecture and RTL

The approved N200 functional architecture and RTL remain protected.

SH-03 must not introduce changes to:

- Instruction semantics.
- Opcode assignments.
- Functional behavior.
- Core interfaces.
- Tile interfaces.
- Systolic architecture.
- Approved RTL behavior.

Any future implementation experiment requiring RTL changes must follow its own authorization and review process.

21.3 ICS55 V2 Protection

ICS55 V2 must remain unchanged.

SH-03 does not authorize:

- Modification of ICS55 V2.
- Replacement of approved testbenches.
- Changes to approved verification behavior.
- Changes to the existing ICS55 V2 baseline.
- Reinterpretation of previous ICS55 V2 results.

21.4 Official Frequency

The official N200 AI-NATIVE reference frequency remains:

75 MHz.

Voltage-scaling experiments do not change this reference.

The previously identified experimental frequency targets of 100, 150, 200, 250, and 300 MHz remain research targets only.

No frequency target becomes validated or official through SH-03.

A voltage-dependent cell-level timing result does not establish full-design frequency capability.

21.5 Power and Timing Research Boundary

SH-03 results must not be interpreted as authorization to modify N200 architecture, RTL, ISA, clocking, or implementation parameters.

A model-based timing or power comparison is research evidence only.

Any later implementation decision requires its own approved engineering review and validation process.

22. N200 and N300 Research Separation

SH-03 is initially executed within the N200 ASAP7 research program.

The current research scope remains:

- 12 shared research lines.
- 58 N200-specific research lines.

N300 AI-CONCURRENT remains outside the current N200 execution authorization.

Future N300 reuse of SH-03 methodology requires independent:

- Source verification.
- Experiment configuration.
- Voltage-condition inventory.
- Model compatibility evaluation.
- Timing and power analysis.
- Switching-activity definition.
- Evidence generation.
- Reproducibility assessment.
- Engineering review.

N200 results must never be presented as N300 validation.

N300 results must never be merged into the N200 evidence record.

23. Safety and Execution Restrictions

SH-03 is a model-characterization methodology.

It does not authorize synthesis, implementation, or physical-design execution.

The following restrictions apply:

1. No RTL synthesis is authorized by this document.
2. No full-design timing closure is authorized by this document.
3. No floorplanning is authorized by this document.
4. No placement or routing is authorized by this document.
5. No modification of the approved N200 RTL is authorized.
6. No modification of N200 ISA v2.0.0 is authorized.
7. No modification of ICS55 V2 is authorized.
8. No fabricated-silicon claims are permitted.
9. No unsupported voltage extrapolation is permitted.
10. No process or temperature variation may be misrepresented as an isolated voltage effect.
11. No unavailable model value may be invented.
12. No synthesis-readiness claim may be derived from an SH-03 PASS.
13. No Liberty timing-table extrapolation is permitted.
14. No Liberty power-table extrapolation is permitted.
15. No ambiguous switching-activity convention is permitted.
16. No unresolved power-component overlap may be hidden in a combined total.
17. No model incompatibility may be concealed by normalization or interpolation.
18. No experimental result may be represented as measured silicon performance.

Any broader execution requires separate authorization under the governing N200 ASAP7 program.

24. Experiment Record Template

Every SH-03 execution must create a separate experiment record.

24.1 Identification

Field| Value
Research ID| SH-03
Experiment ID| To be assigned
Experiment version| To be assigned
Execution date| To be recorded in UTC
Repository commit| To be recorded
PDK revision| To be recorded
Upstream commit| To be recorded
Submodule revisions| To be recorded
Operator| To be recorded
Reviewer| To be recorded

24.2 Voltage Conditions

Field| Value
Voltage identifier| To be discovered
Source voltage| To be extracted
Normalized voltage| To be calculated
Process condition| To be extracted
Temperature condition| To be extracted
Library family| To be identified
Liberty source| To be identified
Source SHA-256| To be calculated
Operating-condition group| To be identified
Metadata conflict| To be evaluated

24.3 Comparison Configuration

Field| Value
Comparison class| To be assigned
Reference voltage| To be identified
Comparison voltage| To be identified
Process equivalence| To be evaluated
Temperature equivalence| To be evaluated
Cell matching| To be evaluated
Timing arc matching| To be evaluated
Timing-model compatibility| To be evaluated
Leakage-model compatibility| To be evaluated
Internal-power compatibility| To be evaluated
External switching-power compatibility| To be evaluated
Table-index compatibility| To be evaluated
Analysis conditions| To be documented

24.4 Timing Results

Metric| Result| Unit| Calculation type| Evidence
Cell delay| Not yet measured| —| —| —
Rise delay| Not yet measured| —| —| —
Fall delay| Not yet measured| —| —| —
Transition time| Not yet measured| —| —| —
Timing sensitivity| Not yet calculated| —| —| —

24.5 Power Results

Metric| Result| Unit| Calculation type| Evidence
Leakage power| Not yet measured| —| —| —
Internal power| Not yet measured| —| —| —
External switching power| Not yet calculated| —| —| —
Dynamic power| Not yet calculated| —| —| —
Power sensitivity| Not yet calculated| —| —| —

24.6 Switching-Activity Record

Field| Value
Activity convention| To be selected
Activity factor| To be measured or extracted
Observation window| To be recorded
Rising event count| To be recorded, if available
Total transition count| To be recorded, if available
Effective capacitance| To be established
Capacitance boundary| To be documented
Voltage| To be identified
Frequency| To be identified
Double-counting assessment| To be completed

24.7 Interpolation Record

Field| Value
Metric| To be identified
Source table| To be identified
Original table indices| To be preserved
Requested point| To be recorded
Index-range eligibility| To be evaluated
Interpolation method| To be recorded
Tool or script version| To be recorded
Numerical precision| To be recorded
Extrapolation performed| PROHIBITED
Evidence| To be recorded

24.8 Final Status

Dimension| Status
Execution| NOT_STARTED
Engineering validation| NOT_EVALUATED
Reproducibility| NOT_TESTED
Metric availability| NOT_EVALUATED
Timing compatibility| NOT_EVALUATED
Power compatibility| NOT_EVALUATED
Engineering approval| PENDING

25. Final Acceptance and Closure

SH-03 may be considered methodologically complete only when:

1. The voltage-condition inventory has been generated.
2. Applicable source models have been identified.
3. Source provenance has been reviewed.
4. Model compatibility has been evaluated separately by metric.
5. Applicable timing and power comparisons have been completed or explicitly classified as unavailable.
6. Switching-activity conventions have been applied consistently.
7. Power-component overlap has been evaluated.
8. Table interpolation has been restricted to declared index ranges.
9. Numerical precision and tolerances have been documented.
10. Experimental evidence has been preserved.
11. Reproducibility requirements have been reviewed.
12. Limitations have been documented.
13. Engineering validation has been recorded.
14. An authorized reviewer has approved the closure record.

Methodology-document approval and experimental closure are separate decisions.

Approval of this document does not establish that the experiment has run.

Completion of the experiment does not automatically establish a PASS.

SH-03 closure must be recorded independently from SH-01, SH-02, SH-04, and SH-05.

No N200 synthesis authorization is implied by SH-03 completion.

25.1 Cross-Methodology Closure

Before SH-03 closure, verify that:

- SH-01 switching-power conventions have been followed.
- SH-02 process metadata and compatibility rules have been respected.
- SH-04 temperature conditions have been respected.
- Metric-specific compatibility decisions are recorded.
- No unresolved methodology conflict has been hidden.
- All derived and interpolated results are traceable.

Any unresolved conflict affecting a reported result must remain explicitly classified.

26. References


The following project documents govern or support SH-03:

1. "research/asap7/README.md"
2. "research/asap7/shared/SH-01_STANDARD_CELL_CHARACTERIZATION.md"
3. "research/asap7/shared/SH-02_PROCESS_CORNER_CHARACTERIZATION.md"
4. "research/asap7/methodology/EXPERIMENT_PROTOCOL.md"
5. "research/asap7/methodology/PPA_METRICS.md"
6. "research/asap7/methodology/REPRODUCIBILITY.md"
7. "N200-ASAP7/pdk/manifests/ASAP7_V1_7_PROVENANCE_MANIFEST.json"
8. "N200-ASAP7/pdk/asap7/README.md"

Cross-methodology references:

- SH-01 v1.2.1, Section 14.3 — Switching-Power Conventions.
- SH-02 v1.1.0 — Process Metadata, Model Compatibility, and Table Evaluation.

External technical sources:

- ASAP7 upstream repository: "https://github.com/The-OpenROAD-Project/asap7"
- ASAP project documentation: "https://asap.asu.edu/"
- Liberty model interpretation must follow the applicable source format and tool documentation.

The exact revisions and versions used in an experiment must be recorded in its evidence manifest.

---

END OF DOCUMENT

SH-03 — Voltage Scaling
Document Version: 1.1.0
Revision: Cross-Methodology Alignment
Status: PLANNED — EXPERIMENT NOT YET EXECUTED
Architecture Priority: N200 AI-NATIVE
ISA Baseline: N200 ISA v2.0.0
Official Reference Frequency: 75 MHz
ICS55 V2: PROTECTED — NO MODIFICATIONS AUTHORIZED
Synthesis Authorization: NOT GRANTED

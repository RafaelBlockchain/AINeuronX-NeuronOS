SH-03 — Voltage Scaling

Program: AINeuronX N200 AI-NATIVE — ASAP7 Research Program
Research ID: SH-03
Document: "research/asap7/shared/SH-03_VOLTAGE_SCALING.md"
Document Version: 1.0.0
Status: PLANNED — EXPERIMENT NOT YET EXECUTED
Technology: ASAP7 Predictive 7nm FinFET
PDK Target: ASAP7 v1.7
Current Architecture Priority: N200 AI-NATIVE
Research Classification: Shared Research Infrastructure
Related Research: SH-01, SH-02, SH-04, SH-05
Governing Protocol: "EXPERIMENT_PROTOCOL.md" v2.0.0
Related Measurement Methodology: "PPA_METRICS.md" v2.0.0
Related Reproducibility Methodology: "REPRODUCIBILITY.md" v2.0.0

---

1. Purpose

This document defines the experimental methodology for SH-03 Voltage Scaling.

The objective is to establish a traceable and technically consistent evaluation of voltage-dependent behavior represented by the applicable ASAP7 v1.7 technology and standard-cell library models.

The characterization must identify the voltage conditions actually supported by the acquired source models, verify their provenance and operating-condition declarations, and evaluate changes in timing and power characteristics under controlled and comparable conditions.

SH-03 establishes a common voltage-scaling methodology for the AINeuronX N200 ASAP7 research program.

The experiment must distinguish voltage-dependent effects from process-dependent and temperature-dependent effects.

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

The experiment must distinguish:

- Source-declared model information.
- Directly extracted Liberty values.
- Calculated comparisons.
- Tool-generated estimates.
- Derived or normalized model information.
- Unavailable or unsupported information.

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
- Voltage-condition compatibility assessment.
- Model completeness assessment.
- Controlled static timing evaluation when compatible models and approved tools are available.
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

3.3 Research Boundary

SH-03 evaluates voltage-dependent model behavior.

It does not establish that a particular voltage is universally optimal, safe for a fabricated device, or supported by a production semiconductor process.

A voltage-scaling result must always identify the exact source library, process condition, temperature condition, analysis configuration, and applicable limitations.

The experiment must not extrapolate beyond the voltage conditions supported by the characterized source models.

4. Relationship with SH-01, SH-02, SH-04, and SH-05

SH-03 depends on source traceability and cell-model information established by the shared research methodology.

4.1 Relationship with SH-01 — Standard Cell Characterization

SH-01 characterizes individual standard-cell properties.

SH-03 uses the applicable cell inventory and source-model traceability to evaluate voltage-dependent changes in cell characteristics.

SH-01 provides cell-level identity and source information.

SH-03 evaluates how available model characteristics differ across voltage conditions.

An SH-01 PASS does not automatically establish an SH-03 PASS.

An SH-03 PASS does not automatically establish complete library qualification.

4.2 Relationship with SH-02 — Process Corner Characterization

SH-02 evaluates process-dependent model variation.

SH-03 must not attribute a timing or power difference exclusively to voltage variation when the compared models also use different process conditions.

For voltage-only comparisons, process must be held constant whenever compatible source models permit it.

If process cannot be held constant, the comparison must be identified as a combined PVT comparison rather than an isolated voltage-scaling result.

The exact process-corner identity must be preserved in every comparison record.

4.3 Relationship with SH-04 — Temperature Corner Evaluation

SH-04 evaluates temperature-dependent behavior.

SH-03 must not attribute a difference exclusively to voltage variation when the compared models also use different temperature conditions.

For voltage-only comparisons, temperature must be held constant whenever compatible source models permit it.

If temperature cannot be held constant, the comparison must be identified as a combined PVT comparison.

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

A derived model must never replace original source evidence.

A locally generated SHA-256 proves consistency with the recorded local file. It does not independently authenticate the file against a vendor-published checksum.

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

6.4 Operating-Condition Consistency

A voltage condition is not fully identified by its nominal voltage alone.

The experiment must also identify the associated:

- Process condition.
- Temperature condition.
- Library family.
- Operating-condition declaration.
- Model revision.

Two models must not be considered equivalent solely because their nominal voltages match.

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

If these requirements are not satisfied, the comparison must be downgraded to the appropriate comparison class or rejected.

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

The original model values and units must be preserved.

9.2 Controlled Timing Evaluation

For each eligible cell and timing arc:

1. Identify the source library and cell.
2. Identify the exact timing arc.
3. Identify the input transition condition.
4. Identify the output load condition.
5. Identify the process condition.
6. Identify the temperature condition.
7. Identify the voltage condition.
8. Extract or evaluate the applicable timing values.
9. Preserve the original data.
10. Calculate the comparison using the defined normalization rules.

The same analysis assumptions must be used across compared voltage conditions.

9.3 Timing Difference

For a comparable metric (T), the absolute difference is:

[
\Delta T = T_{V_2} - T_{V_1}
]

The percentage difference relative to the reference condition is:

[
\Delta T_{%} =
\frac{T_{V_2}-T_{V_1}}{T_{V_1}}\times 100
]

The reference voltage must be explicitly identified.

A positive or negative result must not be interpreted without stating the direction of the comparison.

9.4 Timing Interpretation

Voltage-dependent timing changes must be reported as observations from the available predictive models.

The experiment must not assume a universal linear relationship between voltage and delay.

No timing result may be extrapolated to unsupported voltage conditions.

The experiment must distinguish cell-level timing observations from full-design static timing analysis.

9.5 Timing Limitations


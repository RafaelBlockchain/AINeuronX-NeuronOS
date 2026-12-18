SH-04 — TEMPERATURE CORNER EVALUATION

Document ID: SH-04
Title: Temperature Corner Evaluation
Version: 1.0.0
Status: PLANNED — EXPERIMENT NOT YET EXECUTED
Classification: Shared ASAP7 Characterization Methodology
Priority: N200 first; independent N300 application after N200 closure
PDK: ASAP7 Predictive PDK v1.7
Upstream: OpenROAD ASAP7
Pinned upstream commit: "d24f8b857ff74cf5b21ab18a7e1b11a3954c449b"

---

1. Purpose

This document defines the methodology for evaluating temperature-dependent behavior in the ASAP7 v1.7 standard-cell libraries and associated technology data.

The objective is to establish a controlled, reproducible method for identifying and evaluating temperature-dependent changes in:

- Cell propagation delay.
- Setup and hold timing characteristics.
- Leakage power.
- Internal power.
- Dynamic power parameters.
- Timing margins.
- Temperature-dependent library coverage.
- Differences between available library operating conditions.

SH-04 is a shared characterization methodology intended to support the N200 and, after formal N200 closure, N300 research programs.

This document defines how temperature-related evidence must be discovered, classified, measured, compared, and reported.

It does not claim that any temperature characterization experiment has been executed.

2. Scope

SH-04 covers:

1. Discovery of temperature conditions declared by the acquired PDK.
2. Identification of temperature-dependent timing and power models.
3. Classification of available Liberty libraries and operating conditions.
4. Controlled temperature-only comparisons.
5. Combined PVT comparison rules.
6. Timing characterization methodology.
7. Leakage and power characterization methodology.
8. Data integrity and provenance.
9. Reproducibility requirements.
10. Reporting and acceptance criteria.

2.1 Included

- Temperature information present in source technology data.
- Temperature declarations in Liberty files.
- Available process and voltage associations.
- Temperature-dependent cell timing data.
- Temperature-dependent leakage and power information.
- Tool-reported estimates, when their origin and limitations are documented.
- Controlled comparison of compatible operating conditions.

2.2 Excluded

The following activities are outside SH-04:

- Process-corner discovery and characterization: SH-02.
- Voltage-scaling characterization: SH-03.
- General standard-cell characterization: SH-01.
- Full library qualification: SH-05.
- RTL synthesis authorization.
- N200 microarchitecture modification.
- N200 ISA modification.
- Physical implementation authorization.
- Foundry qualification.
- Silicon measurement or silicon validation.
- Extrapolation beyond source-declared model conditions.

3. Relationship to the Shared Methodology

SH-04 must remain consistent with the following documents:

Document| Responsibility
"SH-01_STANDARD_CELL_CHARACTERIZATION.md"| Standard-cell characterization
"SH-02_PROCESS_CORNER_CHARACTERIZATION.md"| Process-corner discovery and characterization
"SH-03_VOLTAGE_SCALING.md"| Voltage-dependent evaluation
"SH-04_TEMPERATURE_CORNER_EVALUATION.md"| Temperature-dependent evaluation
"research/asap7/methodology/EXPERIMENT_PROTOCOL.md"| Experiment execution and acceptance
"research/asap7/methodology/PPA_METRICS.md"| PPA metric definitions
"research/asap7/methodology/REPRODUCIBILITY.md"| Evidence and reproducibility

SH-04 supplements these documents and does not replace them.

Where a conflict exists, the approved master methodology and the applicable specialized methodology must be reviewed before execution.

4. Research Principles

All SH-04 activities must follow these principles:

1. Source data must be discovered rather than assumed.
2. No temperature value may be introduced as an actual PDK-supported condition without evidence.
3. Process, voltage, and temperature must be tracked independently.
4. Temperature-only comparisons must hold process and voltage constant.
5. Combined PVT comparisons must be explicitly identified.
6. Missing temperature coverage must be reported as missing, not inferred.
7. Source-model values must not be presented as silicon measurements.
8. Tool estimates must be distinguished from direct library data.
9. All results must be traceable to the exact source files and tool versions.
10. No experiment may silently change protected N200 or ICS55 V2 assets.

5. Temperature Model Discovery

5.1 Discovery Requirement

Before any temperature evaluation, the research environment must identify which temperature conditions are actually declared by the acquired ASAP7 source files.

The experiment must not assume that every library family contains the same temperature coverage.

5.2 Discovery Sources

Inspect, where applicable:

- Liberty ".lib" files.
- Compressed Liberty files.
- Library configuration files.
- PDK technology documentation.
- PDK characterization metadata.
- Library-generation metadata.
- Timing-model documentation.
- Power-model documentation.
- Existing PDK manifests and provenance records.

5.3 Temperature Metadata

For each discovered library, record:

- Library filename.
- Library family.
- Library variant.
- Process designation.
- Nominal or declared voltage.
- Declared temperature.
- Time-unit declaration.
- Capacitive-load unit.
- Leakage-power unit.
- Internal-power unit.
- Operating-condition metadata.
- Source path.
- Source checksum.
- Parsing tool and version.
- Discovery status.

5.4 Discovery Results

Each candidate temperature condition must receive one of these classifications:

Classification| Meaning
"DECLARED"| Explicitly declared by source data
"CONFIRMED"| Declaration independently checked against its source context
"INFERRED"| Derived indirectly and not independently confirmed
"NOT_FOUND"| No applicable declaration found
"UNSUPPORTED"| Source data explicitly excludes the condition
"UNVERIFIED"| Available information is insufficient

Only "CONFIRMED" conditions may enter a controlled temperature comparison.

"INFERRED", "NOT_FOUND", "UNSUPPORTED", and "UNVERIFIED" conditions must not be silently promoted to supported operating conditions.

6. Temperature Coverage Matrix

A temperature coverage matrix must be generated before characterization.

The matrix must contain at least:

Field| Description
Library family| Identified ASAP7 library family
Library variant| Exact library variant
Process corner| Source-declared process designation
Voltage| Source-declared voltage
Temperature| Source-declared temperature
Timing data| Availability of timing information
Power data| Availability of power information
Leakage data| Availability of leakage information
Operating conditions| Availability and completeness
Source integrity| Checksum and provenance status
Coverage classification| Confirmed, partial, missing, or unverified

6.1 Coverage Rules

A library must not be classified as temperature-qualified merely because a temperature value appears in its filename.

The actual Liberty content and associated source metadata must be inspected.

A filename, directory name, or informal description is insufficient evidence by itself.

6.2 Missing Conditions

If a library family does not contain the expected temperature coverage:

- Record the missing condition.
- Preserve the original source data.
- Do not generate replacement operating conditions.
- Do not interpolate missing Liberty tables.
- Do not substitute another library family without documenting the substitution.
- Report the limitation in the final characterization record.

7. Temperature-Only Comparison Requirements

A valid temperature-only comparison must keep the following variables constant:

- Process corner.
- Supply voltage.
- Library family.
- Library variant.
- Cell identity.
- Characterization methodology.
- Tool version, where applicable.
- Analysis configuration.
- Input transition and output load, where applicable.

Only the temperature condition may change.

7.1 Valid Comparison

A comparison between two temperature conditions is valid when both conditions are independently confirmed and share the same process and voltage definitions.

7.2 Invalid Comparison

A comparison must not be classified as temperature-only if:

- Process corners differ.
- Supply voltages differ.
- Library families are incompatible.
- Cell definitions differ.
- Characterization configurations are not comparable.
- Source data provenance is incomplete.

Such comparisons must be classified as combined PVT or non-comparable, depending on the available evidence.

7.3 Comparison Classification

Use the following labels:

- "TEMPERATURE_ONLY"
- "COMBINED_PVT"
- "NON_COMPARABLE"
- "INSUFFICIENT_DATA"

The classification must be included in every result.

8. Temperature Conditions and Operating Range

8.1 Source-Declared Conditions

The experiment must use only temperature conditions supported by the actual acquired PDK data.

No fixed temperature range is prescribed by this document.

No temperature point is presumed to exist until it has been identified and confirmed.

8.2 Supported Range

The supported temperature range must be derived from the confirmed source data.

The report must distinguish:

- Lowest confirmed temperature.
- Highest confirmed temperature.
- Intermediate confirmed conditions.
- Missing intermediate conditions.
- Conditions with incomplete timing coverage.
- Conditions with incomplete power coverage.

8.3 No Extrapolation

Results must not be extrapolated beyond the source-declared temperature conditions.

If the PDK provides only discrete temperature points, the report must preserve that discrete nature.

Interpolation, extrapolation, or fitted models require a separate, explicitly approved methodology and must never be presented as original PDK data.

9. Timing Characterization

9.1 Objective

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

Only parameters actually present in the relevant source libraries may be reported as measured or extracted.

9.2 Cell-Level Evaluation

For each compatible cell, record:

- Cell name.
- Timing arc.
- Input pin.
- Output pin.
- Timing sense.
- Related timing condition.
- Input transition.
- Output capacitance.
- Temperature condition.
- Extracted timing value.
- Source library.
- Source checksum.

9.3 Timing Comparison

For two confirmed temperature conditions, calculate the difference:

[
\Delta D = D_{T_2} - D_{T_1}
]

Where:

- (D_{T_1}) is the applicable delay at the first temperature.
- (D_{T_2}) is the applicable delay at the second temperature.

When the reference value is nonzero, calculate the relative change:

[
\Delta D_{%} =
\frac{D_{T_2}-D_{T_1}}{D_{T_1}}\times100
]

The report must preserve the original values and units.

9.4 Timing Interpretation

Temperature-related timing behavior must be interpreted from the actual source data.

The methodology must not assume that every cell or every timing arc changes monotonically with temperature.

Different cells, arcs, and operating conditions may exhibit different behavior.

9.5 Timing Limitations

The report must explicitly state whether the timing results represent:

- Direct Liberty table extraction.
- Static timing analysis.
- Tool-generated estimates.
- Derived calculations.
- Incomplete source data.

These categories must never be conflated.

10. Leakage Power Characterization

10.1 Objective

Evaluate temperature-dependent leakage information available in the source libraries.

10.2 Required Data

Where available, record:

- Cell name.
- Leakage-power value.
- Leakage-power unit.
- Related input-state information.
- Related operating condition.
- Temperature.
- Process corner.
- Supply voltage.
- Source library.
- Source checksum.

10.3 Leakage Comparison

For compatible conditions:

[
\Delta P_{\text{leak}} =
P_{\text{leak},T_2} - P_{\text{leak},T_1}
]

Relative change:

[
\Delta P_{\text{leak},%} =
\frac{P_{\text{leak},T_2}-P_{\text{leak},T_1}}
{P_{\text{leak},T_1}}\times100
]

If the reference value is zero or unavailable, the percentage must be marked undefined rather than calculated.

10.4 Interpretation

Leakage behavior must be reported using the actual model values.

No general temperature-to-leakage relationship may be substituted for source evidence.

A leakage value from a Liberty model is a model value, not a direct physical measurement.

11. Internal and Dynamic Power

11.1 Internal Power

Where available, inspect internal-power tables and their related conditions.

Record:

- Cell.
- Related pin.
- Power or energy table.
- Transition direction.
- Input transition.
- Output load.
- Temperature.
- Process.
- Voltage.
- Unit.
- Source reference.

11.2 Dynamic Power

Dynamic power analysis must distinguish:

- Internal cell power.
- Switching power.
- Net capacitance.
- Switching activity.
- Frequency.
- Voltage.
- Temperature-dependent model information.

For a controlled comparison, switching activity and all other analysis parameters must remain constant.

11.3 Dynamic Power Equation

When the required variables are available, the conventional capacitive switching relationship may be used:

[
P_{\text{switching}} = \alpha C V^2 f
]

Where:

- (\alpha) is switching activity.
- (C) is effective switched capacitance.
- (V) is supply voltage.
- (f) is frequency.

This equation does not establish temperature dependence by itself.

Temperature-related differences must be supported by the relevant source models or explicitly documented tool analysis.

11.4 Power Data Classification

Every power result must be identified as one of:

- "LIBERTY_SOURCE_VALUE"
- "TOOL_ESTIMATE"
- "DERIVED_CALCULATION"
- "NOT_AVAILABLE"

12. Cell and Library Coverage

Temperature characterization must report coverage at both cell and library levels.

12.1 Cell-Level Coverage

Report:

- Number of cells discovered.
- Number of cells with timing data.
- Number of cells with leakage data.
- Number of cells with internal-power data.
- Number of cells with comparable temperature conditions.
- Number of cells with incomplete data.

12.2 Library-Level Coverage

Report:

- Number of library files inspected.
- Number of confirmed temperature conditions.
- Number of process/voltage combinations.
- Number of comparable temperature pairs.
- Number of libraries with timing coverage.
- Number of libraries with power coverage.
- Number of libraries excluded from comparison.

12.3 Coverage Integrity

Coverage percentages must use clearly defined denominators.

A missing cell or missing temperature table must not be treated as a zero value.

13. Process and Voltage Dependencies

Temperature must be evaluated in the context of process and voltage.

SH-04 relies on the discovery and classification methodology in SH-02 and SH-03.

13.1 Process Control

The process designation must be confirmed before comparing temperature conditions.

A comparison across different process designations must not be called temperature-only.

13.2 Voltage Control

The voltage must be confirmed before comparing temperature conditions.

A comparison involving different voltage conditions must not be called temperature-only.

13.3 Combined PVT Analysis

When the available source libraries differ in more than one PVT dimension, report the comparison as:

"COMBINED_PVT"

The report must list every changed dimension.

A combined PVT result cannot be used to attribute the observed difference exclusively to temperature.

14. Analysis Tool Requirements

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

14.1 Source Extraction

A parser used to extract Liberty information must preserve the source relationship for every extracted value.

Parsing failures must be recorded.

Unsupported Liberty constructs must not be silently ignored.

14.2 Static Timing Analysis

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
- Timing report paths.

14.3 Tool Estimates

Tool-generated values must be labeled as estimates when they depend on assumptions or incomplete physical information.

A tool-generated result must not be presented as a measured physical result.

15. Data Integrity and Provenance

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

15.1 Source Preservation

Original PDK source files must not be modified as part of temperature characterization.

Any derived or converted files must be stored separately.

15.2 Checksums

SHA-256 must be used for source and result integrity verification.

The report must distinguish between:

- Checksum generated.
- Checksum independently verified.
- Source integrity confirmed.
- Source integrity not verified.

A checksum alone does not prove that a source file is technically correct.

16. Reproducibility

SH-04 must comply with:

"research/asap7/methodology/REPRODUCIBILITY.md"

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
- Known limitations.

A result must not be classified as reproducible merely because the same tool was used.

Independent repetition, where performed, must be separately recorded.

The following statuses must remain distinct:

- Execution status.
- Engineering validation.
- Reproducibility status.
- Metric availability.

"COMPLETED" does not automatically mean "PASS".

"PASS" does not automatically mean "REPRODUCIBLE".

"NOT_TESTED" does not mean "NOT_REPRODUCIBLE".

17. Experimental Procedure

The following sequence defines the SH-04 execution methodology.

Phase 1 — Source Verification

1. Confirm the acquired ASAP7 version.
2. Confirm the pinned upstream commit.
3. Confirm source integrity records.
4. Confirm submodule revisions.
5. Confirm that the source tree is clean.
6. Verify that the SH-04 input data is traceable.

Phase 2 — Temperature Discovery

1. Enumerate candidate library files.
2. Inspect Liberty operating conditions.
3. Extract declared temperature information.
4. Inspect associated process and voltage definitions.
5. Identify timing and power data coverage.
6. Record missing and unsupported conditions.
7. Generate the temperature coverage matrix.

Phase 3 — Compatibility Classification

1. Group libraries by family and variant.
2. Confirm process compatibility.
3. Confirm voltage compatibility.
4. Confirm cell compatibility.
5. Identify valid temperature-only comparison pairs.
6. Classify all other pairs as combined PVT or non-comparable.

Phase 4 — Timing Evaluation

1. Select confirmed compatible temperature conditions.
2. Identify common cells and timing arcs.
3. Extract corresponding timing data.
4. Preserve input transition and output load conditions.
5. Calculate absolute differences.
6. Calculate relative differences where valid.
7. Record incomplete timing coverage.

Phase 5 — Power Evaluation

1. Identify leakage information.
2. Identify internal-power information.
3. Identify dynamic-power model information.
4. Confirm units and operating conditions.
5. Extract compatible values.
6. Calculate differences where valid.
7. Record missing or incompatible data.

Phase 6 — Validation

1. Verify input checksums.
2. Verify extracted values against source files.
3. Validate units.
4. Verify comparison classifications.
5. Review missing data.
6. Review tool assumptions.
7. Check reproducibility records.

Phase 7 — Reporting

1. Generate the temperature coverage matrix.
2. Generate timing comparison tables.
3. Generate power comparison tables.
4. Document limitations.
5. Record tool and source provenance.
6. Classify the experiment.
7. Archive evidence.

18. Required Experimental Outputs

An executed SH-04 experiment should generate, at minimum:

Artifact| Purpose
"temperature_discovery.json"| Discovered temperature metadata
"temperature_coverage.csv"| Coverage matrix
"temperature_library_inventory.json"| Library inventory
"temperature_timing_comparison.csv"| Timing comparison data
"temperature_power_comparison.csv"| Power comparison data
"temperature_comparison_report.md"| Technical report
"temperature_source_checksums.sha256"| Source integrity
"temperature_result_checksums.sha256"| Result integrity
"temperature_execution_manifest.json"| Execution provenance

The exact output directory must follow the established ASAP7 evidence and reporting structure.

These filenames define expected artifact names; their existence is not implied by this methodology document.

19. Acceptance Criteria

SH-04 methodology execution may be accepted only when all applicable requirements have been evaluated.

19.1 Source Acceptance

- [ ] ASAP7 source version confirmed.
- [ ] Upstream commit confirmed.
- [ ] Source integrity checked.
- [ ] Library inventory generated.
- [ ] Temperature declarations inspected.
- [ ] Process conditions identified.
- [ ] Voltage conditions identified.

19.2 Coverage Acceptance

- [ ] Temperature coverage matrix generated.
- [ ] Confirmed conditions distinguished from inferred conditions.
- [ ] Missing conditions documented.
- [ ] Timing coverage documented.
- [ ] Power coverage documented.
- [ ] Unsupported conditions excluded.

19.3 Comparison Acceptance

- [ ] Temperature-only comparisons use identical process conditions.
- [ ] Temperature-only comparisons use identical voltage conditions.
- [ ] Cell and timing-arc compatibility verified.
- [ ] Combined PVT comparisons labeled correctly.
- [ ] Non-comparable conditions excluded.
- [ ] Units validated.

19.4 Evidence Acceptance

- [ ] Source checksums recorded.
- [ ] Tool versions recorded.
- [ ] Analysis configuration archived.
- [ ] Results traceable to source data.
- [ ] Limitations documented.
- [ ] Reproducibility classification recorded.

19.5 Engineering Acceptance

- [ ] No unsupported extrapolation.
- [ ] No unverified temperature assumptions.
- [ ] No source data silently modified.
- [ ] No silicon-validation claims.
- [ ] No unauthorized synthesis or RTL modifications.

Failure of a mandatory criterion must be documented and must prevent an unconditional acceptance classification.

20. Result Classification

Each execution must use one of the following classifications:

Status| Meaning
"NOT_STARTED"| No experiment initiated
"IN_PROGRESS"| Experiment currently executing
"COMPLETED"| Execution finished; engineering acceptance not implied
"PASS"| Applicable acceptance criteria satisfied
"PARTIAL_PASS"| Some criteria satisfied; limitations remain
"FAIL"| Mandatory criteria failed
"BLOCKED"| Execution cannot proceed
"NOT_TESTED"| Applicable item was not evaluated

The experiment status and the engineering validation status must be recorded independently.

The current status of this document is:

"PLANNED — EXPERIMENT NOT YET EXECUTED"

21. Reporting Requirements

The final SH-04 report must contain:

1. Executive summary.
2. PDK version and provenance.
3. Library inventory.
4. Temperature discovery results.
5. Temperature coverage matrix.
6. Process and voltage compatibility.
7. Temperature-only comparison inventory.
8. Combined PVT comparison inventory.
9. Timing characterization results.
10. Leakage characterization results.
11. Internal and dynamic power results.
12. Data coverage statistics.
13. Source integrity evidence.
14. Tool versions and configuration.
15. Reproducibility assessment.
16. Engineering limitations.
17. Acceptance checklist.
18. Final status.
19. Evidence references.

All reported results must include enough information to identify their originating library, operating condition, and source data.

22. N200 Protection Requirements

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

The official N200 AI-NATIVE reference frequency remains:

75 MHz.

The experimental frequency targets of 100, 150, 200, 250, and 300 MHz remain research targets only.

Temperature characterization does not establish that any of these targets has been achieved.

23. N200 Execution Priority

N200 is the first implementation target for shared SH-04 methodology.

Execution must follow the approved ASAP7 research sequence:

1. Complete applicable shared characterization.
2. Complete N200-specific characterization.
3. Validate the complete N200 evidence package.
4. Complete the formal N200 research closure.
5. Obtain explicit approval before starting N300-specific work.

SH-04 does not independently authorize N200 synthesis.

The applicable acquisition, qualification, methodology, and synthesis gates remain mandatory.

24. N300 Reuse and Independent Validation

N300 may reuse the shared SH-04 methodology only after formal N200 closure and approval.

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

Any N300-specific deviation must be documented separately.

25. Limitations and Interpretation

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

A temperature-dependent result derived from Liberty data is a model-based result.

A result produced by a tool is an estimate or analysis result according to its actual methodology.

Neither category may be described as measured silicon behavior.

Any future silicon-level validation would require a separate physical device, measurement methodology, and qualification process.

26. Change Control

Changes to SH-04 require:

- Version increment.
- Updated change history.
- Technical justification.
- Review against SH-01, SH-02, and SH-03.
- Review against the approved experiment protocol.
- Review against PPA metrics.
- Review against reproducibility requirements.

Changes must not weaken N200 protection requirements.

Changes must not be used to bypass the established synthesis or qualification gates.

27. Change History

Version| Status| Description
1.0.0| PLANNED| Initial temperature-corner evaluation methodology

28. Final Status

Document: SH-04 — Temperature Corner Evaluation
Version: 1.0.0
Methodology status: PLANNED — EXPERIMENT NOT YET EXECUTED
N200 priority: YES
N300 application: AFTER N200 CLOSURE AND APPROVAL
Synthesis authorization: NOT GRANTED
RTL modification authorization: NOT GRANTED
N200 ISA modification authorization: NOT GRANTED
ICS55 V2 modification authorization: NOT GRANTED

SH-04 establishes a controlled methodology for temperature-dependent characterization of the ASAP7 v1.7 source libraries.

It completes the temperature component of the shared PVT characterization framework alongside SH-02 process-corner characterization and SH-03 voltage-scaling evaluation.

Methodology definition does not constitute experiment execution, engineering qualification, or authorization to synthesize.

---

END OF SH-04 — TEMPERATURE CORNER EVALUATION

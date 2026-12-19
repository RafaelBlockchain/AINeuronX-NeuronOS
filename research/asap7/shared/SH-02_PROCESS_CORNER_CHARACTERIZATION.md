
# SH-02 — Process Corner Characterization

Program: AINeuronX N200 AI-NATIVE — ASAP7 Research Program  
Research ID: SH-02  
Document: `research/asap7/shared/SH-02_PROCESS_CORNER_CHARACTERIZATION.md`  
Document Version: 1.1.0  
Revision: Cross-Methodology Alignment  
Status: PLANNED — EXPERIMENT NOT YET EXECUTED  
Technology: ASAP7 Predictive 7nm FinFET  
PDK Target: ASAP7 v1.7  
Current Architecture Priority: N200 AI-NATIVE  
Research Classification: Shared Research Infrastructure

---

## Revision History

### Version 1.1.0 — Cross-Methodology Alignment

This revision aligns SH-02 with the source-traceability, Liberty table interpretation, interpolation restrictions, power-accounting conventions, and evidence requirements established by SH-01.

The revision introduces:

- Explicit extraction of library-level and operating-condition Liberty metadata.
- Explicit identification of default operating conditions.
- Separation of process, voltage, and temperature declarations.
- Timing-table compatibility requirements.
- Strict interpolation boundaries and prohibition of extrapolation.
- Internal-power and external switching-power separation.
- Switching-activity conventions consistent with SH-01 Section 14.3.
- Comparison eligibility and reference-corner requirements.
- Explicit treatment of missing, incompatible, and non-comparable data.
- Expanded provenance and reproducibility records.

No experimental results are introduced by this document revision.

This revision does not modify N200 RTL, N200 ISA v2.0.0, the approved functional architecture, or ICS55 V2.

---

## 1. Purpose

This document defines the experimental methodology for SH-02 Process Corner Characterization.

The objective is to establish a traceable and technically consistent evaluation of process-dependent variations represented by the applicable ASAP7 v1.7 technology and standard-cell library models.

The characterization must identify the process-corner models actually available, verify their provenance and operating-condition declarations, and evaluate differences in their source-declared timing and power characteristics under controlled and comparable conditions.

SH-02 establishes a common process-corner characterization methodology for the N200 ASAP7 research program.

The experiment must distinguish process-dependent effects from voltage-dependent and temperature-dependent effects.

The existence of this specification does not establish that the experiment has been executed, that any process corner has been validated, or that a particular corner is suitable for an implementation.

No process-corner characteristic may be reported as verified without supporting source data, documented conditions, and reproducible evidence.

## 2. Research Objectives

SH-02 must establish:

1. An inventory of the process-corner models actually available in the acquired ASAP7 v1.7 source.
2. Identification of the exact Liberty files associated with each discovered process corner.
3. Verification of source-declared process, voltage, and temperature metadata.
4. Identification of the standard-cell library families represented by each corner.
5. Verification of model completeness and structural consistency.
6. Evaluation of cell-level timing differences between comparable process corners.
7. Evaluation of available leakage and internal-power model differences.
8. Identification of missing, incomplete, unsupported, or incompatible corner models.
9. A reproducible process-corner comparison dataset.
10. A traceable record linking every result to its source files, revisions, tools, and execution conditions.
11. Explicit documentation of uncertainty and predictive-model limitations.
12. A controlled characterization baseline for subsequent N200 ASAP7 research.

The experiment must preserve the distinction between:

- Source-declared model information.
- Extracted model information.
- Calculated comparisons.
- Tool-generated estimates.
- Unavailable or unsupported information.

## 3. Scope

The initial SH-02 scope covers process-corner identification and characterization using applicable ASAP7 v1.7 source models.

The research must use only source files whose provenance can be established through approved PDK acquisition and provenance records.

### 3.1 Expected Library Families

The following library families are discovery targets:

| Library family | Track configuration | Version identifier |
|---|---:|---:|
| `asap7sc6t_26` | 6-track | 26 |
| `asap7sc7p5t_27` | 7.5-track | 27 |
| `asap7sc7p5t_28` | 7.5-track | 28 |

These entries identify expected library families, not verified process-corner coverage.

Actual availability must be established from the acquired upstream source, pinned repository revision, submodule revisions, source-file inventory, and local SHA-256 evidence.

The experiment must not assume that every library family provides an identical set of process corners.

### 3.2 Included Activities

SH-02 includes:

- Process-corner source-file discovery.
- Liberty operating-condition inspection.
- Process-corner metadata extraction.
- Library and corner identity mapping.
- Source integrity verification.
- Structural model validation.
- Cross-corner model comparison.
- Cell-level timing comparison.
- Available leakage-power comparison.
- Available internal-power comparison.
- Model completeness assessment.
- Controlled static timing evaluation when the required tools and compatible models are available.
- Reproducible evidence generation.
- Documentation of limitations and unresolved conditions.

### 3.3 Excluded Activities

The following activities are outside the direct scope of SH-02:

- Independent voltage-scaling experiments.
- Independent temperature-scaling experiments.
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

Voltage-dependent evaluation belongs to SH-03.

Temperature-dependent evaluation belongs to SH-04.

Broader library qualification belongs to SH-05.

### 3.4 Research Boundary

SH-02 evaluates process-corner model variation.

It does not establish that an individual library family is universally superior or that a particular corner represents every possible physical implementation condition.

A process-corner result must always identify the exact source library, operating conditions, analysis configuration, and applicable limitations.

## 4. Relationship with SH-01, SH-03, SH-04, and SH-05

SH-02 depends on source traceability and cell-model information established by the shared research methodology.

### 4.1 Relationship with SH-01 — Standard Cell Characterization

SH-01 characterizes individual standard-cell properties.

SH-02 uses the applicable cell inventory and source-model traceability to identify and compare process-dependent model variations.

SH-01 provides cell-level identity and source information.

SH-02 evaluates how available model characteristics differ across process corners.

SH-02 must follow the Liberty metadata, timing-table, interpolation, and switching-power conventions established by SH-01.

An SH-01 PASS does not automatically establish an SH-02 PASS.

An SH-02 PASS does not automatically establish complete library qualification.

### 4.2 Relationship with SH-03 — Voltage Scaling

SH-03 evaluates voltage-dependent behavior.

SH-02 must not attribute a timing or power difference exclusively to process variation when the compared models also use different voltage conditions.

For process-only comparisons, voltage must be held constant whenever compatible source models permit it.

If voltage cannot be held constant, the comparison must be identified as a combined PVT comparison rather than an isolated process-corner result.

### 4.3 Relationship with SH-04 — Temperature Corner Evaluation

SH-04 evaluates temperature-dependent behavior.

SH-02 must not attribute a difference exclusively to process variation when the compared models use different temperature conditions.

For process-only comparisons, temperature must be held constant whenever compatible source models permit it.

If temperature cannot be held constant, the comparison must be identified as a combined PVT comparison.

### 4.4 Relationship with SH-05 — Library Characterization

SH-05 evaluates broader library organization, completeness, compatibility, and implementation-resource characteristics.

SH-02 records process-corner availability and model-level observations.

SH-02 must not produce library rankings or broad library-selection conclusions.

An SH-02 PASS does not establish an SH-05 PASS.

### 4.5 Separation Rules

The following boundaries are mandatory:

| Research line | Primary responsibility |
|---|---|
| SH-01 | Individual standard-cell characterization |
| SH-02 | Process-corner characterization |
| SH-03 | Voltage-scaling evaluation |
| SH-04 | Temperature-corner evaluation |
| SH-05 | Broader library characterization |

Shared source files and evidence may be referenced across these research lines.

Their experiment identifiers, acceptance decisions, and results must remain independent.

## 5. PDK Provenance Requirements

No SH-02 execution may begin without identifying the exact source of the models under evaluation.

### 5.1 Authoritative Source

Primary upstream repository:

`https://github.com/The-OpenROAD-Project/asap7`

Official project documentation:

`https://asap.asu.edu/`

PDK target:

- Technology: ASAP7 Predictive 7nm FinFET.
- Release target: ASAP7 v1.7.
- Release identifier: `r1p7`.

The actual upstream commit used by the experiment must be recorded as a complete Git commit SHA.

The current acquisition record identifies the pinned upstream commit:

`d24f8b857ff74cf5b21ab18a7e1b11a3954c449b`

This identifier is the acquisition baseline documented by the current project manifest. Every SH-02 execution must verify that the active source revision matches its recorded experiment inputs rather than relying solely on this document.

### 5.2 Required Provenance Information

| Item | Requirement |
|---|---|
| PDK identity | ASAP7 |
| PDK version target | 1.7 |
| Upstream repository | Exact repository URL |
| Upstream commit | Complete Git commit SHA |
| Submodule revisions | Complete revisions where applicable |
| Library family | Exact source family |
| Liberty file | Exact source path and filename |
| Operating conditions | Exact source declarations |
| Process identifier | Source-declared value or explicit unavailable status |
| Voltage | Source-declared value and unit |
| Temperature | Source-declared value and unit |
| File integrity | SHA-256 |
| Acquisition record | Project provenance manifest |
| License information | Identified and reviewed status |

### 5.3 Current Acquisition Qualification Boundary

The acquisition audit has established the upstream repository identity, pinned revision, submodule revisions, local file inventory, and local checksum inventory.

The current provenance manifest does not establish independent vendor checksum authentication or completed licensing review.

SH-02 must preserve these distinctions.

A successful acquisition audit is not equivalent to complete process-corner qualification.

### 5.4 Source Integrity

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

A derived model must never replace the original source evidence.

A locally generated SHA-256 proves consistency with the recorded local file. It does not independently authenticate the file against a vendor-published checksum.

## 6. Process-Corner Identification

The experiment must discover process corners from actual source data.

It must not infer process-corner availability solely from directory names, filename fragments, or assumed industry conventions.

### 6.1 Discovery Sources

Inspect applicable:

- Liberty filenames.
- Liberty library declarations.
- Operating-condition groups.
- Process-related attributes.
- Voltage declarations.
- Temperature declarations.
- Library configuration files.
- Source documentation.
- Applicable model-generation or characterization metadata.

Every discovered corner must be linked to its original source file and source revision.

### 6.2 Process-Corner Identity

Each discovered process-corner record must preserve, when available:

- Original process-corner identifier.
- Source library identifier.
- Library family.
- Liberty filename.
- Operating-condition group name.
- Source-declared process value.
- Source-declared voltage.
- Source-declared temperature.
- Timing-model availability.
- Power-model availability.
- Source-file SHA-256.
- Discovery status.
- Validation status.

The experiment must preserve original identifiers.

Any normalized identifier used for analysis must be stored separately and linked to the original source declaration.

### 6.3 Corner Classification

Process-corner classifications may be assigned only when supported by source declarations or authoritative source documentation.

Possible classification labels include:

- `TYPICAL`
- `FAST`
- `SLOW`
- `MIXED`
- `OTHER`
- `UNCLASSIFIED`

These are classification labels, not assertions that any particular corner exists in the acquired ASAP7 libraries.

A corner must remain `UNCLASSIFIED` when its process interpretation cannot be established from available evidence.

Mixed process conditions must not be silently classified as a uniform fast or slow corner.

### 6.4 PVT Metadata Separation

Every corner record must distinguish:

- Process condition.
- Voltage condition.
- Temperature condition.

The experiment must never assume that a filename containing a process-related identifier proves the voltage and temperature used by the model.

If the source declares only a combined PVT identity and does not expose independently verifiable conditions, the record must preserve that limitation.

### 6.5 Missing or Ambiguous Metadata

Missing metadata must be represented explicitly.

Permitted classifications include:

- `AVAILABLE`
- `UNAVAILABLE`
- `NOT_DECLARED`
- `AMBIGUOUS`
- `UNSUPPORTED`
- `NOT_APPLICABLE`
- `NOT_VERIFIED`

The experiment must not substitute assumed nominal values for missing source declarations.

### 6.6 Liberty Metadata Extraction

The extraction process must distinguish library-level attributes from operating-condition group attributes.

When present, inspect and preserve the following Liberty attributes:

**Library-level declarations:**

- `nom_process`
- `nom_voltage`
- `nom_temperature`
- `time_unit`
- `voltage_unit`
- `current_unit`
- `leakage_power_unit`
- `power_unit`
- `capacitive_load_unit`

**Operating-condition declarations:**

- `operating_conditions` group name.
- `operating_conditions.process`
- `operating_conditions.voltage`
- `operating_conditions.temperature`

The parser must identify the library's declared default operating condition, when present, including the exact source identifier and its resolved group.

The extraction must preserve:

1. Original attribute name.
2. Original declared value.
3. Original unit, where applicable.
4. Source Liberty path.
5. Source library declaration.
6. Operating-condition group name.
7. Whether the value is library-level or group-level.
8. Parser name and exact version.
9. Source-file SHA-256.
10. Extraction status.
11. Validation status.

The extraction must not silently replace a missing group-level value with a library-level value.

If a fallback or inherited interpretation is used, the original declaration, the fallback source, and the interpretation rule must be recorded separately.

If the default operating condition is absent, ambiguous, references an unresolved group, or cannot be established by the selected parser, record that condition explicitly.

A filename, directory name, or normalized corner label must never override a source-declared Liberty attribute.

If `nom_process` or `operating_conditions.process` is absent, process metadata must remain unavailable or not declared. Do not infer a numerical process value from `FAST`, `SLOW`, `TYPICAL`, filenames, or assumed industry conventions.

### 6.7 Metadata Conflict Resolution

If library-level and operating-condition declarations conflict:

1. Preserve both original declarations.
2. Identify their respective scopes.
3. Record the conflict without silently choosing one.
4. Determine whether the Liberty specification and source context provide an unambiguous interpretation.
5. Record the interpretation rule and supporting evidence if a resolution is justified.
6. Otherwise classify the affected metadata as `AMBIGUOUS` or `NOT_VERIFIED`.
7. Exclude affected comparisons from process-only conclusions until resolved.

A parser's normalized output must not erase the original source declarations.

## 7. Controlled Comparison Conditions

Process-corner comparisons require controlled conditions.

A comparison is valid only when its relevant inputs and model assumptions are sufficiently equivalent to isolate the intended process variation.

### 7.1 Process-Only Comparison

A process-only comparison must use:

- The same library family, where comparable models exist.
- The same cell identity.
- The same cell function.
- Equivalent cell drive strength.
- The same voltage condition.
- The same temperature condition.
- Compatible timing-table templates.
- Equivalent input-transition conditions.
- Equivalent output-load conditions.
- The same analysis methodology.
- The same tool version and configuration.

The process values must be supported by source declarations or authoritative source documentation.

Voltage and temperature equivalence must be established from the actual Liberty metadata and applicable model configuration, not from filenames.

If a source model does not permit the required condition matching, the experiment must document the limitation.

### 7.2 Combined PVT Comparison

When process, voltage, or temperature differ simultaneously, the result must be classified as a combined PVT comparison.

A combined PVT comparison must not be presented as an isolated process effect.

The report must identify every differing condition and distinguish confirmed differences from unavailable metadata.

### 7.3 Cross-Library Comparison

Comparisons between different library families must be identified separately from same-family process-corner comparisons.

Differences in track configuration, library version, cell geometry, cell naming, drive strength, and characterization methodology may affect the result.

A cross-library comparison must not be used as proof of a process-only effect unless these differences have been controlled and justified.

### 7.4 Incompatible Models

When models are incompatible, the experiment must:

1. Preserve their source records.
2. Record the incompatibility.
3. Exclude the comparison from quantitative process-only conclusions.
4. Identify the reason for exclusion.
5. Retain any valid descriptive source information.

Missing data must never be replaced with zero or fabricated values.

### 7.5 Comparison Eligibility

Every proposed comparison must receive an explicit eligibility classification before numerical differences are calculated.

Permitted classifications:

- `ELIGIBLE_PROCESS_ONLY`
- `ELIGIBLE


## 8. Timing Characterization

Timing evaluation must use the source-declared Liberty models and documented analysis conditions.

### 8.1 Timing Data Inventory

For every applicable cell and corner, record available:

- Cell identity.
- Timing arc identity.
- Related input pin.
- Related output pin.
- Timing sense.
- Timing type.
- Timing condition.
- Cell rise information.
- Cell fall information.
- Rise transition information.
- Fall transition information.
- Timing-table template.
- Table index definitions.
- Table dimensions.
- Original table values.
- Time units.
- Source Liberty file.
- Source SHA-256.
- Library operating condition.
- Source library declaration.

### 8.2 Timing Comparison

For comparable timing arcs, evaluate available differences in:

- Cell rise delay.
- Cell fall delay.
- Output transition.
- Setup constraints.
- Hold constraints.
- Recovery constraints.
- Removal constraints.
- Minimum pulse-width constraints.

The experiment must preserve the conditions associated with each timing value.

A single scalar delay must not replace a multidimensional timing table without a documented extraction method.

### 8.2.1 Timing-Table Compatibility and Extraction

Before comparing timing tables, the experiment must verify and preserve:

1. Timing-table template identifier.
2. Table variable definitions.
3. Index names and ordering.
4. Number of dimensions.
5. Index values and units.
6. Input-transition conditions.
7. Output-load conditions.
8. Timing arc identity.
9. Related input and output pins.
10. Timing sense and timing type.
11. Timing condition, including conditional expressions where applicable.
12. Operating-condition group.
13. Library-level operating-condition context.
14. Original table values and units.
15. Source Liberty path and SHA-256.

A timing-table comparison is eligible only when the source tables are structurally equivalent or when a documented compatibility analysis establishes that their data can be compared without changing the meaning of the metric.

The experiment must not compare table entries solely because they occupy the same array position.

Equivalent index positions do not establish equivalent physical conditions when the index definitions, units, ordering, or values differ.

If table structures differ, preserve the original tables and classify the comparison as `NOT_COMPARABLE`, `ELIGIBLE_DESCRIPTIVE_ONLY`, or another justified status.

Any transformation used to produce a normalized comparison dataset must preserve the original table and document the transformation.

### 8.2.2 Interpolation Restrictions

Interpolation may be used only when:

- The source tables are structurally compatible.
- The required index dimensions and units are known.
- The target point is inside the declared range of every required index.
- The interpolation method is explicitly documented.
- The source table values and indices are preserved.
- The operating conditions are compatible.
- The calculation can be reproduced from recorded inputs.

Interpolation must not be used to conceal missing source data or structural incompatibility.

Extrapolation outside any declared index range is prohibited.

The experiment must not invent:

- Missing table indices.
- New timing arcs.
- New operating conditions.
- Unavailable table values.
- Synthetic source declarations.

If a requested point is outside the source table range, or if the table structure is incompatible, the result must be classified as `NOT_EVALUATED`, `BLOCKED`, or `NOT_COMPARABLE`, as applicable.

Every interpolated value must be identified as `CALCULATED` and must include:

- Source table identifier.
- Source Liberty file and SHA-256.
- Original index values.
- Target index values.
- Interpolation method.
- Software or script version.
- Calculation precision.
- Result units.
- Calculation status.

An interpolated value is not an original Liberty declaration or a physical measurement.

### 8.3 Timing Difference Calculation

When comparable numeric values are available, the experiment may calculate:

\[
\Delta t = t_{\mathrm{corner}} - t_{\mathrm{reference}}
\]

Relative difference may be calculated as:

\[
\Delta t_{\%} =
\frac{t_{\mathrm{corner}}-t_{\mathrm{reference}}}
{t_{\mathrm{reference}}}\times100
\]

The reference corner and comparison conditions must be explicitly identified.

If the reference value is zero, unavailable, or unsuitable for relative comparison, the percentage difference must be reported as unavailable.

The experiment must preserve original values and units alongside calculated differences.

The calculation must not combine values expressed in incompatible units or extracted under non-equivalent conditions.

### 8.4 Static Timing Analysis

Static timing analysis may be used only when compatible libraries, tool support, constraints, and analysis configurations are available.

Every analysis must identify:

- Timing engine.
- Exact tool version.
- Liberty files.
- Process-corner selection.
- Voltage condition.
- Temperature condition.
- Clock definitions.
- Input and output delays.
- Input transition assumptions.
- Output load assumptions.
- False-path and multicycle-path constraints, when applicable.
- Analysis mode.
- Generated reports.

A successful timing-tool execution does not independently establish N200 timing closure.

SH-02 must not claim full-chip timing closure from cell-level process-corner comparisons.

## 9. Leakage and Internal-Power Characterization

Power-model comparison is permitted only when the applicable source models provide sufficient information.

The experiment must distinguish source-declared Liberty power information from independently calculated switching estimates and from any tool-generated power estimate.

### 9.1 Leakage Information

Record available:

- Cell leakage-power attributes.
- Leakage conditions.
- Related operating conditions.
- Process-corner identity.
- Voltage and temperature.
- Original units.
- Source Liberty file.
- Source SHA-256.
- Library-level operating-condition context.
- Extraction status.

Leakage comparisons must identify the exact source conditions.

A cell leakage value must not be interpreted as total circuit leakage.

Missing leakage information must not be replaced with zero.

### 9.2 Internal-Power Information

Record available:

- Internal-power groups.
- Related pins.
- Rise and fall power tables.
- Input-transition conditions.
- Output-load conditions.
- Operating conditions.
- Original power units.
- Source Liberty file.
- Source SHA-256.
- Power-table template.
- Table index definitions.
- Table dimensions.
- Original table values.

Internal power must not be interpreted as total dynamic power.

### 9.2.1 Internal-Power Table Compatibility

Before comparing internal-power tables, preserve and validate:

1. Internal-power group identity.
2. Related pin.
3. Related timing or power arc, when applicable.
4. Transition direction.
5. Rise or fall power-table identity.
6. Input-transition conditions.
7. Output-load conditions.
8. Operating-condition group.
9. Table template.
10. Index names, ordering, values, and units.
11. Original table values.
12. Power units.
13. Source Liberty path and SHA-256.

Only structurally equivalent or demonstrably compatible tables may be used for quantitative comparisons.

Interpolation is permitted only within the declared range of every required index and under the restrictions defined in Section 8.2.2.

Extrapolation is prohibited.

A table comparison must not treat structurally different power groups as equivalent solely because their labels or dimensions appear similar.

### 9.2.2 Internal Power and Switching-Power Separation

Liberty internal power and externally estimated capacitive switching power must remain separate accounting categories.

If an external switching-power estimate is calculated, it must follow the conventions established by SH-01 Section 14.3.

Two valid activity conventions are permitted.

**Convention A — `RISING_TRANSITION`**

The activity factor counts low-to-high charging events per cycle:

\[
P_{\mathrm{switching}} =
\alpha_{01}\,C_{\mathrm{eff}}\,V^2\,f
\]

Where:

- \(\alpha_{01}\) is the number of low-to-high charging events per cycle.
- \(C_{\mathrm{eff}}\) is the effective switched capacitance.
- \(V\) is the applicable supply voltage.
- \(f\) is the clock or event-reference frequency.

No additional factor of one-half is applied under this convention.

The energy associated with one complete low-to-high charging event is:

\[
E_{01}=C_{\mathrm{eff}}V^2
\]

**Convention B — `TOTAL_TRANSITIONS`**

The activity factor counts all transitions, rising and falling:

\[
P_{\mathrm{switching}} =
\frac{1}{2}\,\alpha_T\,C_{\mathrm{eff}}\,V^2\,f
\]

Where:

- \(\alpha_T\) is the total number of transitions per cycle.
- \(C_{\mathrm{eff}}\) is the effective switched capacitance.
- \(V\) is the applicable supply voltage.
- \(f\) is the clock or event-reference frequency.

The average energy per transition under this convention is:

\[
E_{\mathrm{transition}} =
\frac{1}{2}C_{\mathrm{eff}}V^2
\]

For balanced stationary binary activity:

\[
\alpha_{01}=\frac{\alpha_T}{2}
\]

The two conventions are equivalent under that condition.

The experiment must not assume balanced activity for asymmetric, non-stationary, or workload-dependent switching.

For every switching estimate, record:

- Selected convention.
- Activity factor and definition.
- Effective capacitance and derivation.
- Supply voltage and units.
- Frequency and units.
- Clock or event source.
- Observation window.
- Number of cycles or observed events.
- Signal or net population.
- Trace or workload provenance.
- Calculation method.
- Script and version.
- Result units.

For multiple nets, the aggregation method must be documented. A single activity factor must not be applied indiscriminately to unrelated signals.

The experiment must prevent double counting between Liberty internal power and external capacitive switching estimates.

If the accounting overlap cannot be established, the combined power result must be classified as `BLOCKED` or `NOT_EVALUATED`.

An internal-power value must not be added to an external switching estimate when the two quantities may represent overlapping energy contributions and that overlap has not been resolved.

Neither Liberty internal power nor a standalone switching estimate establishes total circuit or chip power.

### 9.3 Power Comparison Restrictions

Power comparisons must use equivalent operating conditions whenever the objective is to isolate process-dependent variation.

If source models use different voltage or temperature conditions, the result must be classified as a combined PVT comparison.

Missing power information must remain explicitly unavailable.

Liberty power information must not be represented as measured physical-chip power.

## 10. Cell and Model Coverage

The experiment must establish coverage for each discovered process corner.

### 10.1 Coverage Dimensions

Coverage records must include:

- Discovered process corners.
- Library families.
- Liberty files.
- Cell identities.
- Functional cell categories.
- Timing-model availability.
- Power-model availability.
- Physical-abstract availability, when relevant.
- Operating-condition completeness.
- Parsing status.
- Validation status.
- Timing-table compatibility.
- Power-table compatibility.
- Source-integrity status.

### 10.2 Coverage Classification

Use the following classifications:

| Classification | Meaning |
|---|---|
| `COMPLETE` | All defined required fields and checks for the applicable record are satisfied. |
| `PARTIAL` | Some required information is available, but one or more elements are missing. |
| `INCOMPLETE` | Essential source information is missing or unusable. |
| `UNSUPPORTED` | The selected tool or parser cannot process the required source construct. |
| `NOT_VERIFIED` | Available evidence is insufficient to establish correctness. |
| `NOT_APPLICABLE` | The field or analysis does not apply to the record. |

Coverage must be reported independently for each corner and library family.

A corner with incomplete timing or power information must not be reported as fully characterized.

### 10.3 Coverage Reporting

The final coverage report must include:

- Total discovered corner records.
- Total verified corner records.
- Total source Liberty files inspected.
- Total successfully parsed files.
- Total cells identified.
- Total cells with timing information.
- Total cells with power information.
- Total records with incomplete PVT metadata.
- Total incompatible comparisons.
- Total excluded records.
- Total unresolved validation issues.
- Total timing tables eligible for comparison.
- Total power tables eligible for comparison.
- Total interpolated values, if any.
- Total blocked or non-evaluated metrics.

Counts must be generated from actual experiment outputs.

No expected count may be reported as an observed result.

## 11. Model Integrity and Structural Validation

Every source model must undergo structural and integrity checks.

### 11.1 File Integrity

Verify:

1. Source file existence.
2. File readability.
3. Source repository identity.
4. Pinned upstream revision.
5. Applicable submodule revision.
6. Source-file SHA-256.
7. Correspondence with the experiment manifest.
8. Absence of unauthorized source modifications.

### 11.2 Liberty Structural Validation

Validate, as applicable:

- Library declarations.
- Library-level process, voltage, and temperature attributes.
- Operating-condition groups.
- Default operating-condition declaration.
- Process-related attributes.
- Voltage declarations.
- Temperature declarations.
- Time units.
- Voltage units.
- Current units.
- Power units.
- Leakage-power units.
- Capacitance units.
- Cell declarations.
- Pin declarations.
- Timing groups.
- Timing-table templates.
- Power groups.
- Numerical values.
- Referenced operating conditions.

Malformed or unsupported constructs must be reported explicitly.

### 11.3 Cross-Corner Consistency

For comparable cells, verify:

- Cell identity.
- Functional declaration.
- Pin identity.
- Pin direction.
- Timing-arc identity.
- Timing-type compatibility.
- Table-template compatibility.
- Index-definition compatibility.
- Operating-condition traceability.
- Model availability.

Differences must be classified as:

- Expected source variation.
- Structural difference.
- Missing information.
- Unsupported model feature.
- Incompatible comparison.
- Unresolved discrepancy.

A structural difference must not automatically be treated as a process-dependent electrical effect.

### 11.4 Source Preservation

All original source data must remain recoverable.

Extraction scripts must not overwrite original models.

Any normalized comparison dataset must preserve references to the original source files and exact source locations when available.

## 12. Experimental Environment

SH-02 must execute in an isolated environment within the N200 ASAP7 research program.

The approved N200 ISA, functional architecture, RTL baseline, and ICS55 V2 implementation must remain untouched.

### 12.1 Required Environment Information

Record:

- Operating system and version.
- CPU architecture.
- Python version, when applicable.
- Liberty parser and exact version.
- Static timing analysis tool and exact version, when applicable.
- Supporting scripts and dependencies.
- Git version.
- Project repository commit.
- PDK upstream commit.
- Submodule revisions.
- Source library checksums.
- Experiment identifier.
- Execution-attempt identifier.
- Execution date and time in UTC.
- Environment configuration.
- Relevant tool configuration.

### 12.2 Tool Requirements

Selected tools must:

- Support the Liberty constructs present in the source.
- Preserve cell and pin identifiers.
- Preserve library-level metadata.
- Preserve operating-condition information.
- Preserve default operating-condition references.
- Preserve timing-table structures.
- Preserve power-model information when applicable.
- Detect malformed input.
- Identify unsupported constructs.
- Produce machine-readable output.
- Report failures explicitly.
- Avoid silently discarding source information.

Tool selection and version must be recorded before execution.

Successful parsing or tool execution does not independently prove engineering correctness.

### 12.3 Deterministic Execution

Where applicable, scripts must:

- Use explicit input paths.
- Use controlled configurations.
- Avoid implicit source discovery that cannot be reproduced.
- Record relevant environment variables.
- Preserve command-line arguments.
- Use deterministic ordering for generated records.
- Preserve execution logs.
- Report nonzero exit codes.
- Record incomplete and failed attempts.

Random seeds must be recorded when any selected tool or procedure uses stochastic behavior.

## 13. Experimental Procedure

The SH-02 execution must follow the sequence below.

### Phase 1 — Source Verification

1. Read the approved PDK provenance manifest.
2. Verify the upstream repository identity.
3. Verify the pinned upstream commit.
4. Verify the applicable submodule revisions.
5. Confirm that the source inventory is available.
6. Confirm that the relevant source files have SHA-256 records.
7. Record any unresolved provenance or licensing limitations.

No source file may be treated as verified solely because it exists in the expected directory.

### Phase 2 — Process-Corner Discovery

1. Identify applicable standard-cell library directories.
2. Discover candidate Liberty files.
3. Inspect source-declared library identifiers.
4. Extract library-level process, voltage, and temperature declarations.
5. Extract operating-condition groups and their declarations.
6. Identify the default operating condition, when declared.
7. Identify process-related metadata.
8. Identify voltage and temperature metadata.
9. Classify each discovered corner.
10. Preserve ambiguous or missing declarations.
11. Generate the process-corner inventory.

### Phase 3 — Model Validation

1. Validate file integrity.
2. Parse applicable Liberty files.
3. Validate library declarations.
4. Validate library-level metadata.
5. Validate operating-condition references.
6. Validate default operating-condition resolution.
7. Validate cell and pin declarations.
8. Validate timing groups.
9. Validate timing-table structures.
10. Validate available power groups.
11. Validate power-table structures.
12. Identify unsupported constructs.
13. Generate validation reports.

### Phase 4 — Comparison Preparation

1. Identify comparable library families and cells.
2. Match equivalent process-only conditions where possible.
3. Verify voltage equivalence.
4. Verify temperature equivalence.
5. Verify cell identity and drive strength.
6. Verify timing-table compatibility.
7. Verify power-table compatibility independently.
8. Define comparison references.
9. Exclude incompatible comparisons from process-only conclusions.
10. Record comparison eligibility.

### Phase 5 — Characterization

1. Extract source-declared timing information.
2. Extract available leakage information.
3. Extract available internal-power information.
4. Evaluate comparable model differences.
5. Preserve original numerical values.
6. Calculate documented differences.
7. Interpolate only when all restrictions in this document are satisfied.
8. Record unavailable metrics.
9. Identify discrepancies and anomalies.
10. Generate machine-readable results.

### Phase 6 — Independent Review

1. Verify source traceability.
2. Review process-corner classification.
3. Review PVT condition matching.
4. Inspect comparison eligibility.
5. Review original timing and power data.
6. Verify calculated differences.
7. Review interpolation inputs and methods, if used.
8. Inspect missing and unsupported information.
9. Confirm evidence completeness.
10. Document the engineering disposition.

### Phase 7 — Final Reporting


Generate:

- Process-corner inventory.
- Source provenance report.
- Library metadata inventory.
- Operating-condition inventory.
- Default operating-condition report.
- Model validation report.
- Corner coverage report.
- Timing comparison dataset.
- Power comparison dataset, when available.
- Comparison eligibility matrix.
- Incompatibility and exclusion report.
- Interpolation record, when applicable.
- Execution logs.
- Reproducibility manifest.
- Final engineering review record.

Every output must identify its experiment and execution attempt.

## 14. Required Metrics and Comparison Rules

All quantitative results must preserve their original units and operating conditions.

### 14.1 Process and Liberty Metadata

Record:

- Original process identifier.
- Normalized process classification, if justified.
- Library-level `nom_process`.
- Library-level `nom_voltage`.
- Library-level `nom_temperature`.
- Operating-condition group name.
- Operating-condition `process`.
- Operating-condition `voltage`.
- Operating-condition `temperature`.
- Default operating-condition declaration.
- Resolved default group, if available.
- Source Liberty file.
- Library family.
- Original units.
- Source SHA-256.
- Parser name and version.
- Extraction status.
- Validation status.
- Provenance status.

Original and normalized values must remain separately identifiable.

Any conflict between library-level and operating-condition metadata must remain visible in the evidence.

### 14.2 Timing Metrics


When available, record:

- Cell rise delay.
- Cell fall delay.
- Rise transition.
- Fall transition.
- Setup time.
- Hold time.
- Recovery time.
- Removal time.
- Minimum pulse width.
- Static timing path delay, when a valid analysis is performed.
- Setup slack, when applicable.
- Hold slack, when applicable.

Every metric must identify its measurement or extraction stage and conditions.

For table-derived metrics, preserve the original table reference, indices, units, and extraction method.

### 14.3 Power Metrics

When available, record:

- Cell leakage power.
- Internal power.
- Rise internal power.
- Fall internal power.
- Associated input-transition conditions.
- Associated output-load conditions.
- Source-declared operating conditions.
- Power-table template and indices.
- Switching-power estimate, only when independently calculated.
- Switching activity convention.
- Effective switched capacitance.
- Supply voltage.
- Frequency.
- Activity source and observation window.
- Accounting-overlap status.

Do not infer total circuit power from individual-cell power models.

Do not combine internal power and switching estimates when their accounting overlap is unresolved.

### 14.4 Comparison Rules

A comparison must identify:

- Reference corner.
- Compared corner.
- Library family and variant.
- Cell identity.
- Drive strength.
- Process condition.
- Voltage condition.
- Temperature condition.
- Timing or power metric.
- Table-template compatibility.
- Index compatibility.
- Input-transition condition.
- Output-load condition.
- Original values.
- Units.
- Difference calculation.
- Eligibility status.
- Source-file references.
- Source SHA-256 values.

Comparisons with incompatible conditions must be excluded from isolated process-effect conclusions.

### 14.4.1 Comparison Eligibility Matrix

The experiment must produce an eligibility record for each quantitative comparison.

At minimum, the matrix must identify:

| Dimension | Required evaluation |
|---|---|
| Library family | Same family or documented cross-family comparison |
| Library variant | Exact variant and source declaration |
| Process | Source-declared value and comparability |
| Voltage | Equivalent, different, unavailable, or ambiguous |
| Temperature | Equivalent, different, unavailable, or ambiguous |
| Cell | Exact cell identity and function |
| Drive strength | Equivalent or documented difference |
| Timing arc | Exact arc and condition |
| Table template | Equivalent or documented compatibility |
| Input transition | Equivalent or normalized within valid source ranges |
| Output load | Equivalent or normalized within valid source ranges |
| Metric | Exact metric and units |
| Source integrity | Verified, unresolved, or failed |
| Comparison status | Explicit eligibility classification |

A process-only comparison requires compatible voltage and temperature conditions.


A structural difference between libraries must not automatically be attributed to process variation.

Timing and power eligibility must be evaluated independently.

### 14.4.2 Reference Corner Selection

Every relative comparison must identify an explicit reference corner.

The reference record must include:

- Original corner identifier.
- Exact library family and variant.
- Source-declared process.
- Source-declared voltage.
- Source-declared temperature.
- Cell identity.
- Timing arc or power group, as applicable.
- Metric and units.
- Source Liberty path.
- Source SHA-256.
- Reference-selection rationale.
- Eligibility status.

The reference corner must not be selected solely because a filename or directory contains `TYPICAL`.

The reference must be compatible with the compared record for the metric under evaluation.


If no valid reference exists, relative comparison is unavailable. Absolute source values may still be reported with their original conditions.

### 14.4.3 Missing and Non-Comparable Values

Missing values must never be silently replaced with zero.

Use explicit statuses, as applicable:

- `NOT_EVALUATED`
- `BLOCKED`
- `NOT_AVAILABLE`
- `NOT_DECLARED`
- `AMBIGUOUS`
- `NOT_COMPARABLE`
- `UNSUPPORTED`
- `NOT_VERIFIED`

Absolute differences and percentage differences must be reported separately.

A percentage difference must not be calculated when the reference is zero, missing, unavailable, or unsuitable.

The original values, units, source precision, and calculation method must remain available.

### 14.5 Frequency Interpretation

The official N200 reference frequency remains:

`75 MHz`

The experimental frequency targets remain:

- 100 MHz.
- 150 MHz.
- 200 MHz.
- 250 MHz.
- 300 MHz.

These targets are evaluation points, not measured results or guaranteed operating frequencies.

SH-02 does not authorize a change to the official N200 reference frequency.

A process-corner timing comparison does not establish N200 operating-frequency capability.

Frequency conclusions require the applicable architecture-specific timing analysis and engineering approval.


## 15. Evidence and Reproducibility

Every SH-02 execution must follow:

`research/asap7/methodology/REPRODUCIBILITY.md`

The evidence must be sufficient to reconstruct the source conditions, analysis environment, and comparison procedure.

### 15.1 Required Evidence

Preserve:

- Experiment manifest.
- Execution-attempt identifier.
- Repository commit.
- PDK upstream commit.
- Submodule revisions.
- Source-file inventory.
- Source SHA-256 values.
- Tool versions.
- Parser versions.
- Configuration files.
- Analysis scripts.
- Exact execution commands.
- Original Liberty source references.
- Process-corner inventory.
- Library-level metadata records.
- Operating-condition records.
- Default operating-condition records.
- Generated comparison datasets.
- Timing-table compatibility records.
- Power-table compatibility records.
- Interpolation records, when applicable.
- Switching-power calculation records, when applicable.
- Original tool reports.
- Standard output and error logs.
- Exit codes.
- Validation reports.
- Engineering review.
- Known limitations.

### 15.2 Evidence Integrity

Original evidence must not be overwritten.

Corrections must generate a new traceable execution attempt or documented revision.

The evidence manifest must identify every generated artifact and its SHA-256.

Derived or interpolated values must remain distinguishable from original source declarations.

### 15.3 Independent Reproduction

An independent reproduction must use the documented inputs and environment or explicitly record justified differences.

The reproduction must verify:

- Source identity.
- Process-corner inventory.
- Library-level metadata interpretation.
- Operating-condition interpretation.
- Default operating-condition resolution.
- Model validation.
- Comparison eligibility.
- Timing-table compatibility.
- Power-table compatibility.
- Interpolation reproducibility, when applicable.
- Numerical consistency.
- Evidence integrity.

A successful original execution does not independently establish reproducibility.

A reproducibility classification must be supported by actual evidence.

## 16. Acceptance Criteria

SH-02 may receive an engineering PASS only when all applicable requirements have been satisfied and reviewed.

### 16.1 Mandatory Acceptance Requirements

- [ ] Authoritative upstream repository confirmed.
- [ ] Complete upstream commit SHA recorded.
- [ ] Applicable submodule revisions verified.
- [ ] Relevant source files identified.
- [ ] Source SHA-256 values recorded.
- [ ] Process-corner discovery completed.
- [ ] Original process identifiers preserved.
- [ ] Library-level Liberty metadata extracted.
- [ ] Operating-condition metadata extracted.
- [ ] Default operating-condition declaration inspected.
- [ ] Default operating-condition resolution verified or explicitly classified unavailable.
- [ ] Voltage and temperature conditions distinguished.
- [ ] Conflicting metadata explicitly recorded.
- [ ] Ambiguous or missing metadata explicitly recorded.
- [ ] Applicable Liberty models structurally validated.
- [ ] Cell and timing-model identities preserved.
- [ ] Timing-table structures and indices validated.
- [ ] Power-table structures and indices validated, when available.
- [ ] Interpolation restrictions enforced.
- [ ] Extrapolation prohibited.
- [ ] Comparison eligibility established.
- [ ] Reference corners explicitly identified.
- [ ] Incompatible comparisons excluded from isolated process conclusions.
- [ ] Available timing differences documented.
- [ ] Available power differences documented.
- [ ] Internal power and switching-power accounting separated.
- [ ] Switching activity convention documented when applicable.
- [ ] Missing metrics explicitly identified.
- [ ] Coverage report generated.
- [ ] Original evidence preserved.
- [ ] Reproducibility requirements reviewed.
- [ ] Engineering review completed.
- [ ] Limitations documented.
- [ ] Final disposition approved.

### 16.2 Acceptance Restrictions

The acceptance criteria must be evaluated against the actual scope and available source models.

An unavailable metric must not be treated as a measured zero.

A missing process corner must not be fabricated to complete an expected matrix.

A comparison that cannot isolate process variation must not be accepted as a process-only result.

A successful parser execution alone does not establish an engineering PASS.

A successful interpolation calculation does not establish that the interpolated value is an original Liberty declaration.

A timing comparison that is eligible does not automatically make a power comparison eligible.

A calculated switching-power estimate does not establish total circuit power.

### 16.3 Engineering Disposition

The final disposition must distinguish:

- Execution Status.
- Engineering Validation Result.
- Reproducibility Classification.
- Individual Metric Availability.
- Comparison Eligibility.
- Source Metadata Completeness.

These dimensions must remain independent.

Permitted execution statuses must follow the approved experiment protocol.

A completed execution does not automatically establish a PASS.

A PASS does not automatically establish independent reproducibility.

An engineering PASS must not be assigned while mandatory source-integrity or comparison-validity requirements remain unresolved.

## 17. Failure and Exception Handling

The following conditions must be documented:

- Missing Liberty files.
- Missing library declarations.
- Missing operating-condition declarations.
- Missing default operating-condition declarations.
- Unrecognized process identifiers.
- Conflicting library-level and operating-condition metadata.
- Inconsistent voltage declarations.
- Inconsistent temperature declarations.
- Unsupported Liberty constructs.
- Malformed timing tables.
- Incompatible timing-table templates.
- Incompatible table indices.
- Out-of-range interpolation requests.
- Missing timing arcs.
- Missing power groups.
- Incompatible power-table structures.
- Incompatible cell identities.
- Incompatible drive strengths.
- Incompatible library families.
- Incomplete model coverage.
- Invalid comparison conditions.
- Invalid reference-corner selection.
- Unresolved internal-power and switching-power overlap.
- Tool execution failures.
- Unexpected numerical values.
- Evidence-integrity failures.

Each issue must include:

1. Issue identifier.
2. Affected source or experiment record.
3. Description.
4. Impact.
5. Detection method.
6. Supporting evidence.
7. Resolution status.
8. Engineering disposition.

Failures must not be silently omitted from final reports.

## 18. Limitations

ASAP7 is a predictive research PDK.

SH-02 results must be interpreted as model-based research evidence.

The experiment does not establish:

- Fabricated N200 silicon performance.
- Actual foundry process distributions.
- Manufacturing yield.
- Commercial process qualification.
- Production reliability.
- Foundry signoff.
- Guaranteed operating frequency.
- Guaranteed power consumption.
- Guaranteed timing closure.
- Physical silicon measurements.

A process-corner model represents the assumptions and characterization encoded in its source data.

It must not be treated as a direct measurement of an actual manufactured process population.

Extracted or interpolated values remain model-derived information.

Static timing analysis results remain dependent on the selected models, constraints, tools, and analysis configuration.

Any conclusions must identify these limitations.

## 19. Architecture and Project Protection

SH-02 belongs to the AINeuronX N200 AI-NATIVE ASAP7 research program.

The following baselines remain protected:

- N200 ISA v2.0.0.
- Approved N200 functional architecture.
- Approved N200 RTL baseline.
- Official N200 reference frequency of 75 MHz.
- Existing ICS55 V2 implementation.

SH-02 must not modify:

- Approved N200 ISA definitions.
- Approved architectural behavior.
- Existing ICS55 V2 RTL.
- ICS55 V2 configurations.
- ICS55 V2 workflows.
- Files outside the authorized ASAP7 research scope.

All SH-02 scripts, outputs, and evidence must remain within the approved research project structure.

The current N200 execution sequence remains governed by:

`research/asap7/methodology/EXPERIMENT_PROTOCOL.md`

SH-02 completion does not authorize N200 synthesis or physical implementation.

No N300 experiment is authorized by this document.

Future N300 use of the methodology requires independent configurations, execution records, evidence, and engineering approval.

## 20. Final Deliverables

The SH-02 research record must contain:

1. Process-corner source inventory.
2. Process-corner identity and classification dataset.
3. Library-level metadata dataset.
4. Operating-condition metadata dataset.
5. Default operating-condition resolution record.
6. Source provenance and integrity report.
7. Liberty structural validation report.
8. Model coverage report.
9. Timing comparison dataset.
10. Power comparison dataset, when available.
11. Timing-table compatibility report.
12. Power-table compatibility report, when available.
13. Comparison eligibility matrix.
14. Reference-corner selection record.
15. Incompatible comparison report.
16. Missing and unsupported data report.
17. Interpolation record, when applicable.
18. Switching-power calculation record, when applicable.
19. Reproducibility manifest.
20. Original execution logs.
21. Engineering review record.
22. Final experiment disposition.

All deliverables must be traceable to SH-02 and its specific execution attempt.

No deliverable may imply that the experiment was executed merely because its methodology has been documented.

## 21. Experiment Record Template

Every execution must preserve a record containing at least:

| Field | Required information |
|---|---|
| Research ID | SH-02 |
| Experiment ID | Unique identifier |
| Attempt ID | Unique execution attempt |
| Document version | 1.1.0 or applicable revision |
| Repository commit | Complete SHA |
| PDK upstream commit | Complete SHA |
| Submodule revisions | Complete SHAs |
| Library family | Exact source identifier |
| Library declaration | Original Liberty identifier |
| Process corner | Original source identifier |
| Process classification | Source-supported classification |
| Library-level process | Original value and status |
| Library-level voltage | Original value and unit |
| Library-level temperature | Original value and unit |
| Operating-condition group | Exact source group name |
| Operating-condition process | Original value and status |
| Operating-condition voltage | Original value and unit |
| Operating-condition temperature | Original value and unit |
| Default operating condition | Original declaration and resolution status |
| Metadata conflicts | Exact conflict records or explicit none identified |
| Liberty files | Exact paths |
| Source SHA-256 | Exact hashes |
| Parser | Name and version |
| Analysis tools | Names and versions |
| Timing-table compatibility | Per-comparison status |
| Power-table compatibility | Per-comparison status |
| Interpolation method | Exact method or not applicable |
| Switching-power convention | `RISING_TRANSITION`, `TOTAL_TRANSITIONS`, or not applicable |
| Configuration | Exact configuration references |
| Execution date | UTC timestamp |
| Execution status | Approved protocol classification |
| Engineering validation | Approved protocol classification |
| Reproducibility | Approved protocol classification |
| Metric availability | Per-metric status |
| Comparison eligibility | Per-comparison status |
| Evidence directory | Exact repository path |
| Engineering reviewer | Identified reviewer |
| Final disposition | Documented decision |

The record must distinguish:

- Planned values.
- Source-declared values.
- Extracted values.
- Normalized values.
- Calculated values.
- Interpolated values.
- Tool-generated estimates.
- Unavailable values.

No normalized or calculated value may replace its original source value.

## 22. Completion and Approval

SH-02 is complete only when:

1. Its actual execution records are available.
2. Source provenance has been verified.
3. Applicable process-corner models have been identified.
4. Library-level and operating-condition metadata have been evaluated.
5. Default operating-condition declarations have been resolved or explicitly classified.
6. PVT conditions have been evaluated.
7. Applicable model validation has been completed.
8. Timing and power comparison eligibility have been reviewed independently.
9. Reference-corner selection has been justified.
10. Available timing and power results have been documented.
11. Missing and incompatible data have been disclosed.
12. Interpolation and switching-power calculations, if used, have been reviewed.
13. Reproducibility evidence has been reviewed.
14. Acceptance criteria have been evaluated.
15. An engineering disposition has been recorded.
16. Explicit engineering approval has been obtained.

A methodology document alone does not satisfy these conditions.

SH-02 approval does not automatically authorize synthesis, placement, routing, physical verification, or any change to the approved N200 architecture.

---

Document Version: 1.1.0  
Revision: Cross-Methodology Alignment  
Status: PLANNED — EXPERIMENT NOT YET EXECUTED  
Research ID: SH-02  
Program: AINeuronX N200 AI-NATIVE — ASAP7 Research Program

END OF DOCUMENT

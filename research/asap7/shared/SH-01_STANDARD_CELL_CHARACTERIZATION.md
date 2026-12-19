
# SH-01 — Standard Cell Characterization

Program: AINeuronX N200 AI-NATIVE — ASAP7 Research Program  
Research ID: SH-01  
Document: `research/asap7/shared/SH-01_STANDARD_CELL_CHARACTERIZATION.md`  
Document Version: 1.2.1  
Previous Version: 1.2.0  
Status: PLANNED — EXPERIMENT NOT YET EXECUTED  
Technology: ASAP7 Predictive 7nm FinFET  
PDK Target: ASAP7 v1.7  
Current Architecture Priority: N200 AI-NATIVE  
Research Classification: Shared Research Infrastructure

---

## 1. Purpose

This document defines the experimental methodology for SH-01 Standard Cell Characterization.

The objective is to establish a traceable, technically consistent characterization of individual standard cells represented by the applicable ASAP7 v1.7 library models.

The characterization covers source-declared functional, physical, electrical, timing, and power-model information available for each standard cell.

The resulting records will provide a verified cell-level reference for subsequent N200 ASAP7 research activities.

SH-01 is a shared research line. Its methodology may be reused by future architecture projects. Each architecture must independently validate its own implementation, configurations, source applicability, and experimental results.

No cell characteristic may be reported as verified without supporting source data and reproducible evidence.

The existence of this specification does not establish that the experiment has been executed or that any library or cell has been successfully characterized.

### 1.1 Version 1.2.1 Change Objectives

This revision strengthens the methodology in the following areas:

1. Explicit classification of source-declared, model-extracted, calculated, estimated, measured, unavailable, and not-applicable data.
2. More complete Liberty metadata and unit discovery.
3. Explicit treatment of nominal and default operating conditions.
4. Reproducible extraction of multidimensional timing and power tables.
5. Strict interpolation boundaries and prohibition of extrapolation.
6. Formal separation of Liberty area and LEF geometric area.
7. Parser capability and semantic-validation requirements.
8. Explicit precision, rounding, and unit-conversion rules.
9. Stronger source-to-output provenance.
10. Consistent data-reuse requirements for SH-02 through SH-12.

This revision does not authorize physical implementation, RTL modification, architecture modification, or execution of downstream experiments.

## 2. Research Objective

SH-01 must establish:

1. A traceable inventory of the standard-cell source files actually available.
2. Identification of individual standard cells and their functional categories.
3. Identification of drive-strength variants when present.
4. Extraction of source-declared cell-area information.
5. Extraction of pin-level electrical attributes.
6. Extraction of timing arcs and timing lookup tables.
7. Extraction of sequential-cell declarations and constraints.
8. Extraction of leakage and internal-power model information when available.
9. Identification of operating conditions declared by source models.
10. Structural and numerical validation of extracted Liberty information.
11. Reproducible, machine-readable cell-characterization datasets.
12. Explicit documentation of missing, incomplete, unsupported, or unavailable information.
13. Explicit classification of the origin and epistemic status of every reported value.
14. Reproducible interpretation of table-based model information.
15. Traceability from each output value to its original source declaration.

The final deliverable must provide cell-level records that can be traced to exact source files and revisions.

SH-01 does not independently characterize transistor behavior. It does not establish fabricated-silicon measurements unless a separate, explicitly approved physical measurement activity is performed and documented.

## 3. Scope

The initial SH-01 scope covers individual standard cells represented by the applicable ASAP7 source libraries identified through the project's acquisition and provenance records.

### 3.1 Expected Library Families

The following names are expected library-family references for discovery:

| Library family | Track configuration | Version identifier |
|---|---:|---:|
| `asap7sc6t_26` | 6-track | 26 |
| `asap7sc7p5t_27` | 7.5-track | 27 |
| `asap7sc7p5t_28` | 7.5-track | 28 |

These entries are discovery targets only.

Their inclusion in this specification does not establish that the corresponding files have been acquired, that they are present in the repository, or that they are compatible with a particular implementation flow.

Actual availability must be established from the acquired upstream source, pinned revision, file inventory, and SHA-256 evidence.

No expected library family may be reported as available until its actual source files have been identified and verified.

### 3.2 Included Characterization

SH-01 includes individual-cell characterization of available:

- Combinational standard cells.
- Sequential standard cells.
- Inverters and buffers.
- Basic logic gates.
- Multiplexers.
- Arithmetic-related cells when present.
- Clock-related cells when present.
- Tie cells.
- Physical-only cells when their corresponding physical abstracts are available.
- Drive-strength variants.
- Source-declared timing and power models.

The inclusion of a category does not imply that the corresponding cells exist in every library family.

### 3.3 Excluded Activities

The following activities are outside the direct scope of SH-01:

- Full N200 RTL synthesis.
- N200 architecture-specific timing analysis.
- N200 floorplanning.
- N200 placement and routing.
- Full process-corner characterization.
- Voltage-scaling experiments.
- Temperature-scaling experiments.
- Library-level benchmarking and comparative library qualification.
- Full-chip power characterization.
- Transistor-level characterization.
- Commercial silicon qualification.
- Manufacturing qualification.
- Foundry signoff.

These activities belong to their respective research lines or separately authorized engineering activities.

## 4. Boundary with SH-05 — Library Characterization

SH-01 and SH-05 must remain technically distinct.

### 4.1 SH-01 — Standard Cell Characterization

SH-01 focuses on individual standard-cell properties, including:

- Cell identity and declared function.
- Cell area as declared by the source model.
- Pin identities and directions.
- Input capacitance.
- Timing arcs and timing constraints.
- Sequential behavior.
- Leakage information.
- Internal-power information.
- Drive-strength variants.
- Cell-level Liberty and physical-abstract traceability.

SH-01 may verify that a particular cell is represented consistently across its applicable source artifacts.

### 4.2 SH-05 — Library Characterization

SH-05 evaluates the broader library as an implementation resource, including:

- Library organization.
- Technology compatibility.
- Library configuration.
- Library completeness.
- Operating-condition coverage.
- Cross-library comparison.
- Library-level consistency.
- Library selection and applicability.
- Broader implementation-resource qualification.

### 4.3 Separation Rules

SH-01 produces individual-cell characterization records.

SH-05 evaluates broader library-level implications.

SH-01 may record the source library identifier and the operating conditions associated with a cell model. This metadata is required for traceability and does not constitute a library-level qualification.

SH-01 must not produce library rankings, library-selection conclusions, or cross-library performance benchmarks.

An SH-01 PASS does not automatically establish an SH-05 PASS.

An SH-05 result must not be inferred from the completion of SH-01.

## 5. PDK Provenance Requirements

No SH-01 execution may begin without identifying the exact source of the standard-cell data.

### 5.1 Mandatory Provenance Information

| Item | Requirement |
|---|---|
| PDK identity | ASAP7 |
| PDK version target | 1.7 |
| Upstream repository | `The-OpenROAD-Project/asap7` |
| Upstream commit | Complete Git commit SHA |
| Submodule revisions | Complete revisions where applicable |
| Library directory | Exact source path |
| Liberty file | Exact source filename |
| Physical abstract | Exact LEF filename, when available |
| Technology abstract | Exact technology file, when applicable |
| File integrity | SHA-256 |
| Acquisition record | Traceable project manifest |
| License information | Identified and reviewed |

Authoritative upstream repository:

`https://github.com/The-OpenROAD-Project/asap7`

ASAP7 project documentation:

`https://asap.asu.edu/`

The actual source revision used by an experiment must be recorded. A repository URL alone is insufficient provenance.

### 5.2 Source Integrity

Original upstream library files must remain unchanged.

No official Liberty, LEF, or technology file may be silently modified.

If conversion or adaptation is necessary:

1. Preserve the original source file.
2. Generate a separate derived file.
3. Record the original SHA-256.
4. Record the derived-file SHA-256.
5. Document the transformation.
6. Identify the tool and exact version used.
7. Preserve the transformation command or script.
8. Record the reason for the transformation.

A locally generated checksum proves consistency with the recorded local file. It does not independently authenticate the file against an upstream or vendor-provided checksum.

Derived files must never replace the original source evidence.

### 5.3 Acquisition Gate

Before SH-01 execution, the applicable acquisition audit must establish:

- Upstream identity.
- Source revision and commit provenance.
- Required submodule availability.
- Source-file inventory.
- SHA-256 evidence.
- Licensing information.
- Project isolation.

A successful acquisition-audit execution must not be confused with complete library qualification.

SH-01 must independently verify that the actual cell-model files required by its execution are present, readable, and structurally usable.

Missing or inaccessible source files must be recorded explicitly.

## 6. Experimental Environment

The experiment must execute in an isolated environment within the N200 ASAP7 research program.

The approved N200 RTL, ISA, functional architecture, and existing ICS55 V2 implementation must remain untouched.

### 6.1 Required Environment Information

Record:

- Operating system and version.
- CPU architecture.
- Python version, when applicable.
- Liberty parser and exact version.
- Supporting scripts and dependencies.
- Git version.
- Repository commit.
- PDK upstream commit.
- Library source-file checksums.
- Execution date and time in UTC.
- Experiment identifier.
- Execution-attempt identifier.
- Relevant environment configuration.

The environment record must be sufficient to identify the software and source conditions used for the extraction.

### 6.2 Analysis Tools

The initial model-extraction stage may use a deterministic Python-based Liberty parser.

Any selected parser must:

- Support the Liberty constructs present in the source files.
- Preserve original cell and pin names.
- Preserve timing-arc relationships.
- Preserve units and operating-condition metadata.
- Detect malformed constructs.
- Identify unsupported constructs.
- Produce machine-readable output.
- Report parsing failures explicitly.
- Avoid silently discarding source information.

Parser selection and version must be recorded before execution.

Additional analysis or simulation tools may be introduced only when their versions, models, assumptions, and applicability are documented.

A parser's successful completion does not independently prove engineering correctness of the extracted data.

### 6.3 Parser Capability Validation

Before processing the complete source inventory, the selected parser must be evaluated against the Liberty constructs actually present in the acquired files.

The capability evaluation must include, where present:

- Library-level attributes.
- Operating-condition declarations.
- Cell declarations.
- Pin declarations.
- Bus and bundle declarations.
- Sequential groups.
- Timing groups.
- Timing-table templates.
- One-dimensional lookup tables.
- Multidimensional lookup tables.
- Internal-power groups.
- Leakage-power declarations.
- Conditional expressions.
- Unsupported or vendor-specific constructs.

For every construct, record:

| Field | Required information |
|---|---|
| Construct | Exact Liberty construct or group |
| Source occurrence | File and location |
| Parser support | SUPPORTED / PARTIAL / UNSUPPORTED |
| Extraction result | Preserved / partially preserved / unavailable |
| Validation | PASS / FAIL / BLOCKED |
| Limitation | Explicit technical description |

A parser that ignores a construct without reporting it must not be accepted for the affected extraction scope.

Successful syntax parsing must not be interpreted as semantic validation.

## 7. Standard-Cell Classification

Every discovered standard cell must be assigned a functional category when its declared function and available source information permit classification.

### 7.1 Functional Categories

| Category | Examples |
|---|---|
| Inverters | INV |
| Buffers | BUF |
| NAND gates | NAND2, NAND3, NAND4 |
| NOR gates | NOR2, NOR3, NOR4 |
| AND gates | AND2, AND3 |
| OR gates | OR2, OR3 |
| XOR gates | XOR2 |
| XNOR gates | XNOR2 |
| Multiplexers | MUX2 and available variants |
| AO cells | AO21, AO22 and available variants |
| OA cells | OA21, OA22 and available variants |
| Flip-flops | Available DFF variants |
| Latches | Available latch variants |
| Resettable sequential cells | Available resettable variants |
| Settable sequential cells | Available settable variants |
| Clock cells | Available clock buffers and clock gates |
| Tie cells | Available TIEHI and TIELO variants |
| Physical-only cells | Available filler and other physical cells |

These examples are classification targets, not assertions that every listed cell exists in every ASAP7 library.

Only cells actually discovered in verified source files may enter the source-backed inventory.

A cell with insufficient information for reliable classification must be marked `UNCLASSIFIED` or assigned an explicitly documented provisional category.

### 7.2 Cell Identity

Each cell record must preserve, when available:

- Source library identifier.
- Library-family identifier.
- Original cell name.
- Functional category.
- Source Liberty filename.
- Source Liberty SHA-256.
- Drive-strength designation.
- Sequential or combinational classification.
- Physical-abstract availability.
- Timing-model availability.
- Power-model availability.
- Extraction status.

Original source names must never be normalized in a way that destroys source traceability.

### 7.3 Physical-Only Cell Handling

Physical-only cells must remain distinguishable from functional logic cells.

Their presence in LEF or another physical abstract does not establish that they have corresponding Liberty timing or power models.

Missing functional models must be recorded as unavailable or not applicable, according to the actual source evidence.

## 8. Required Characterization Metrics

Each available attribute must be recorded with its original source, units, and availability classification.

The extraction must distinguish source-declared values from values calculated by the experiment.

### 8.1 Physical Metrics

| Metric | Required representation |
|---|---|
| Cell area | Source-declared value and source interpretation |
| Cell width | Source physical unit, when available |
| Cell height | Source physical unit, when available |
| Site compatibility | Source-defined physical information |
| Physical abstract availability | YES / NO |
| Physical abstract identity | Exact source file and SHA-256 |

The area unit and interpretation must be established from the applicable source model and physical data.

No area conversion may be applied without a documented conversion factor and method.

A Liberty area attribute must not automatically be treated as equivalent to geometric LEF width multiplied by height.

### 8.2 Electrical Metrics

| Metric | Required representation |
|---|---|
| Input pin capacitance | Source-defined capacitance unit |
| Output pin capacitance constraints | Source-defined capacitance unit |
| Maximum transition | Source-defined time unit |
| Maximum capacitance | Source-defined capacitance unit |
| Maximum fanout | Numeric value only when explicitly supported |

The experiment must distinguish actual source-declared pin capacitance from maximum permitted load constraints.

A maximum capacitance constraint must never be reported as measured input capacitance.

Missing electrical attributes must remain explicitly unavailable.

### 8.3 Timing Metrics

For applicable timing arcs, record:

- Related input pin.
- Related output pin.
- Timing sense.
- Timing type.
- Timing condition.
- Rise transition information.
- Fall transition information.
- Cell rise delay.
- Cell fall delay.
- Rise transition constraints.
- Fall transition constraints.
- Setup constraints.
- Hold constraints.
- Recovery constraints.
- Removal constraints.
- Minimum pulse-width constraints.
- Timing-table template references.
- Original table indices and values.

The availability of each timing arc must be documented.

Timing tables must preserve their original index definitions, dimensions, values, and units.

No single scalar delay may be substituted for a multidimensional timing table without an explicitly documented extraction or calculation method.

### 8.4 Leakage and Power Metrics

When supported by the Liberty models, record:

- Cell leakage-power attributes.
- Leakage conditions.
- Internal-power groups.
- Related pins.
- Rise and fall power tables.
- Available operating conditions.
- Required input-transition conditions.
- Required output-load conditions.

Power information must remain associated with its actual source model and operating assumptions.

A cell leakage value must not be interpreted as total circuit leakage.

Internal power must not be interpreted as total dynamic power.

Liberty power information must not be represented as measured physical-chip power.

Power metrics that lack sufficient source conditions or model data must remain explicitly unavailable.

## 9. Liberty Model Extraction

Liberty files are the primary source for the initial cell-level model characterization.

The extraction process must preserve the source representation and maintain traceability to the exact file revision.

### 9.1 Library Metadata

For each Liberty file, extract available information:

- Library identifier.
- Source filename.
- Source SHA-256.
- Library units.
- `time_unit`.
- `voltage_unit`.
- `current_unit`, when defined.
- `power_unit`.
- `leakage_power_unit`, when defined.
- `capacitive_load_unit`.
- `pulling_resistance_unit`, when defined.
- `resistance_unit`, when defined.
- `nom_process`, when present.
- `nom_voltage`, when present.
- `nom_temperature`, when present.
- `operating_conditions` declarations.
- Default operating-condition references.
- Wire-load information, when present.
- Default input constraints, when present.
- Default output constraints, when present.
- Default maximum transition, when present.
- Default maximum capacitance, when present.
- Default fanout constraints, when present.

Missing metadata must be reported explicitly.

A missing unit must not be replaced by an assumed unit.

A unit inherited from a valid Liberty scope must be recorded together with the scope from which it was inherited.

Library metadata is retained for cell-model provenance. SH-01 does not use this information to perform broader library qualification.


### 9.2 Cell-Level Data

For every discovered cell, extract available information:

1. Exact original cell name.
2. Declared cell area.
3. Pin declarations.
4. Pin information.
5. Functional expressions.
6. Timing groups.
7. Timing tables.
8. Power groups.
9. Leakage information.
10. Unsupported or incomplete model sections.

The extraction must preserve the original source references for every record.

### 9.3 Pin-Level Data

For every cell pin, extract available information:

- Pin name.
- Pin direction.
- Function.
- Related bus declaration, when applicable.
- Related power and ground attributes.
- Capacitance.
- Maximum capacitance.
- Maximum transition.
- Timing-related attributes.
- Three-state information.
- Special-function information.

Missing attributes must be represented explicitly.

The original Liberty representation must remain recoverable from the preserved source file.

### 9.4 Sequential Cell Data

For sequential cells, identify available declarations:

- Clock pin.
- Clock edge or polarity.
- Data pin.
- Set and reset pins.
- Enable pins.
- Output pins.
- Next-state function.
- Clocked-on condition.
- Clear and preset behavior.
- Setup constraints.
- Hold constraints.
- Clock-to-output timing.
- Recovery constraints.
- Removal constraints.
- Minimum pulse-width constraints.

A sequential cell must not be classified as fully characterized when essential sequential behavior or timing constraints are missing.

A sequential declaration must not be inferred solely from the cell name.

### 9.5 Operating-Condition Extraction

For each Liberty source, preserve all available operating-condition declarations.

At minimum, the extraction must inspect:

- `nom_process`.
- `nom_voltage`.
- `nom_temperature`.
- Named `operating_conditions` groups.
- Library-level default operating-condition references.
- Cell-level or group-level references when supported by the source.
- Related timing and power model associations.

For every condition, record:

| Field | Description |
|---|---|
| Original condition name | Exact source identifier |
| Source file | Liberty filename |
| Source location | Group or attribute location |
| Process value | Original declared value |
| Voltage value | Original declared value and unit |
| Temperature value | Original declared value and unit |
| Default status | YES / NO / UNKNOWN |
| Associated model | Timing / power / other |
| Extraction status | Explicit classification |

The methodology must not infer a default condition solely because a condition appears first in a file.

If a default reference is absent or ambiguous, record `UNKNOWN`.

A source-declared condition must not be assumed to apply to every cell or every model unless the Liberty hierarchy and references establish that association.

## 10. Cell-Level Consistency Validation

The extracted cell inventory must undergo structural, numerical, and source-consistency validation.

The validation process must not modify, destructively normalize, or silently replace source Liberty data.

### 10.1 Source-to-Extraction Consistency

For every extracted cell:

1. Confirm that the cell name exists in the source Liberty file.
2. Confirm that the cell belongs to the recorded source library.
3. Preserve the original cell identifier.
4. Verify that the extracted area matches the source declaration.
5. Verify that pin names and directions match the source.
6. Verify that timing groups and associated pin references are preserved.
7. Verify that sequential declarations are represented correctly.
8. Verify that the original source SHA-256 matches the acquisition manifest.

Any discrepancy must be recorded with:

- Source filename.
- Cell name.
- Affected attribute.
- Expected source value.
- Extracted value.
- Validation result.
- Diagnostic information.

### 10.2 Liberty Structural Validation

Validate the structural integrity of the Liberty inputs.

The validation must check:

- Liberty syntax and parse completion.
- Library declarations and identifiers.
- Cell declarations and uniqueness within each library.
- Pin declarations and direction attributes.
- Timing groups and timing-related attributes.
- Sequential constructs, including flip-flop and latch declarations.
- Power and leakage-related groups when present.
- Lookup-table templates and declared indices.
- Units and operating-condition declarations.
- Internal references between cells, pins, templates, and timing groups.

Unsupported Liberty constructs must be reported explicitly.

They must not be silently discarded or interpreted using undocumented defaults.

### 10.3 Numerical Consistency

For each extracted numerical attribute:

1. Preserve the original source value and unit.
2. Validate numeric parsing and representation.
3. Reject malformed, non-finite, or structurally invalid values.
4. Verify lookup-table dimensions against their declared templates.
5. Verify that table indices and values have consistent dimensions.
6. Preserve the original precision of extracted values.
7. Record any unit conversion separately from the original source value.

No numerical value may be substituted with an estimate and presented as a measured or source-declared value.

### 10.4 Liberty and LEF Cell Identity

When both Liberty and LEF data are available for an individual cell, verify:

- The exact Liberty cell identity.
- The matching LEF macro identity.
- Source-file provenance for both representations.
- Availability of physical dimensions.
- Validity of physical dimensions.
- The applicable units and conversion factors.

A Liberty area value and a LEF-derived geometric area must not be compared directly until their units, scale, and area definitions have been checked.

If the area definitions are not demonstrably comparable, classify the comparison as `BLOCKED` or `NOT_APPLICABLE`, as appropriate.

Do not force an equivalence or silently select one value.

This check is limited to the identity and consistency of the physical representation of an individual cell. Broader library comparisons belong to SH-05.

### 10.5 Validation Classification

Every validation check must receive an explicit result.

| Result | Meaning |
|---|---|
| PASS | The check completed and satisfied its defined criteria. |
| FAIL | The check completed and detected a violation. |
| BLOCKED | The check could not be completed because a required input or dependency was unavailable. |
| NOT_APPLICABLE | The check does not apply to the examined source or cell. |
| NOT_EVALUATED | The check has not yet been executed. |

The overall consistency report must preserve individual check results.

A successful parser execution must not automatically imply that all consistency checks passed.

### 10.6 Metric Origin Classification

Every reported metric must carry an explicit origin classification.

| Classification | Definition |
|---|---|
| `SOURCE_DECLARED` | Value explicitly declared in the original source model. |
| `MODEL_EXTRACTED` | Value extracted from a source model or table without changing its declared meaning. |
| `CALCULATED` | Value produced by a documented calculation using identified inputs. |
| `ESTIMATED` | Approximation produced using a documented estimation method. |
| `MEASURED` | Value obtained from a documented physical measurement process. |

`SOURCE_DECLARED` and `MODEL_EXTRACTED` do not mean physically measured.

A Liberty value must never be classified as `MEASURED` solely because it was extracted successfully.

An estimated value must never replace a source-declared value.

If a value is calculated from source-declared data, retain the original inputs and calculation method.

Metric origin classification must remain separate from metric availability and evaluation status.

Availability and evaluation states must be recorded independently in the applicable reporting and closure fields. They must not be introduced as additional metric-origin categories.


## 11. Drive-Strength Characterization

Drive-strength variants must be identified separately when they exist in the source libraries.

For each applicable functional cell family:

1. Identify available drive-strength variants.
2. Preserve original cell names.
3. Record source-declared area by variant.
4. Record input capacitance by variant.
5. Record available timing models by variant.
6. Record available power models by variant.
7. Identify missing or unsupported attributes.

Where meaningful equivalent functions exist within the same source library, prepare cell-level comparison records.

### 11.1 Example Comparison Structure

| Cell function | Cell variant | Area | Input capacitance | Timing model |
|---|---|---|---|---|
| INV | Source cell name | Source value | Source value | Available / unavailable |
| NAND2 | Source cell name | Source value | Source value | Available / unavailable |
| BUF | Source cell name | Source value | Source value | Available / unavailable |

This table defines the reporting structure. It does not contain measured results.

A drive-strength comparison must not assume that larger cells always provide better system-level performance.

The effects of increased area, input loading, leakage, and internal power must be preserved in the analysis.

## 12. Process, Voltage, and Temperature Identification

SH-01 must identify the operating conditions represented by each applicable source model.

The experiment must not invent process corners, nominal voltages, or temperatures.

For each source Liberty file, record the operating conditions actually declared by the source.

When multiple operating-condition declarations exist, maintain separate records and preserve their source associations.

The following information must be preserved when available:

- Process corner identifier.
- Nominal voltage.
- Nominal temperature.
- Source library identifier.
- Timing-model identity.
- Power-model identity.

Full process-corner characterization belongs to SH-02.

Voltage-scaling experiments belong to SH-03.

Temperature evaluation belongs to SH-04.

SH-01 identifies and records available conditions but does not replace those independent experiments.

### 12.1 Operating-Condition Comparability

Two model records must not be treated as equivalent merely because their filenames or corner labels appear similar.

Comparability must be evaluated using the actual source-declared attributes and their associations.

At minimum, preserve:

- Process value and source identifier.
- Voltage value and unit.
- Temperature value and unit.
- Library and cell identity.
- Timing or power model identity.
- Relevant model group and source location.

If one or more required conditions are absent, ambiguous, or inconsistent, the affected comparison must be classified as `BLOCKED` or `NOT_APPLICABLE`.

SH-01 may identify condition metadata but must not claim process, voltage, or temperature characterization results belonging to SH-02, SH-03, or SH-04.

## 13. Timing and Power Table Interpretation

This section establishes common extraction rules for multidimensional Liberty tables.

These rules apply to timing and power tables extracted by SH-01.

### 13.1 Original Table Preservation

For every applicable table, preserve:

- Original table group name.
- Original template reference.
- Original index declarations.
- Index variable names.
- Index values.
- Index units or their documented source context.
- Number of dimensions.
- Number of values in each dimension.
- Original table values.
- Table value units.
- Source file and SHA-256.
- Source location.
- Parser and extraction version.

The original table must remain recoverable from the immutable Liberty source.

A flattened or transformed representation must not replace the original table.

### 13.2 Table-Dimension Validation

The extraction must verify that:

1. The number of dimensions agrees with the declared template.
2. Every required index is present.
3. Every index contains valid numerical values.
4. Table data dimensions match the declared index dimensions.
5. Table values are valid numerical values.
6. Units are identified or explicitly marked unavailable.
7. The source association is preserved.

A dimension mismatch must be recorded as a validation failure.

A missing index must not be silently generated.

A malformed table must not be repaired without preserving the original source and documenting the transformation.

### 13.3 Direct Table Lookup

When a requested input transition or output load exactly matches a source table index, the corresponding source value may be returned directly.

The result must retain:

- Exact selected index values.
- Original source table value.
- Source table reference.
- Units.
- Origin classification `MODEL_EXTRACTED`.

### 13.4 Interpolation

Interpolation may be used only when all of the following conditions are satisfied:

1. The source table is structurally valid.
2. The requested point lies within the available index range in every relevant dimension.
3. The interpolation method is explicitly identified.
4. The source index values and units are preserved.
5. The selected neighboring points are recorded.
6. The calculated value is marked `CALCULATED`.
7. The calculation is deterministic and reproducible.

For a one-dimensional table, linear interpolation may be used when the required conditions are satisfied.

For multidimensional tables, interpolation must use a documented method that respects all relevant dimensions.

The method must not silently collapse a multidimensional table into a one-dimensional approximation.

### 13.5 No Extrapolation

Extrapolation beyond the source table's declared index range is prohibited.

If a requested input transition, output load, or other index lies outside the available range:

- Do not generate an extrapolated value.
- Do not clamp the request to the nearest index and present it as an exact result.
- Record the requested point.
- Record the available range.
- Classify the requested result as `NOT_AVAILABLE` or `BLOCKED`, as appropriate.

No unsupported timing or power value may be invented to complete a comparison.

### 13.6 Precision and Rounding

The extraction must preserve the original numerical precision.

Any calculated result must record:

- Calculation method.
- Input values.
- Input precision.
- Output precision.
- Rounding policy.
- Tool or script version.

Rounding must not be applied before calculations unless the method explicitly requires it.

Displayed rounded values must not replace the original extracted or calculated values in machine-readable evidence.

### 13.7 Timing-Table Comparability

Timing-table comparisons require compatible:

- Cell identity and functional behavior.
- Timing arc.
- Timing sense and type.
- Related pins.
- Operating conditions.
- Table variables.
- Index units.
- Input transition range.
- Output load range.
- Table value units.

A comparison that lacks any required compatibility condition must not be reported as a direct numerical comparison.

The reason for non-comparability must be recorded.

### 13.8 Power-Table Comparability

Power-table comparisons require independent compatibility checks for:

- Power group identity.
- Related pin.
- Timing or power condition.
- Input transition.
- Output load.
- Operating conditions.
- Table variables and dimensions.
- Power units.

Timing compatibility does not imply power compatibility.

Power compatibility does not imply timing compatibility.

Each metric must receive its own comparability result.

## 14. Power Interpretation and Double-Counting Prevention

Power data must be interpreted according to its source model and documented assumptions.

### 14.1 Leakage Power

Leakage values must remain associated with:

- Source cell.
- Source library.
- Source condition.
- Declared units.
- Relevant state or condition information.
- Extraction origin.

A cell-level leakage value must not be interpreted as full-circuit leakage.

### 14.2 Internal Power

Internal-power tables and groups must retain their original associations and conditions.

Internal power must not automatically be added to an independently calculated switching-power estimate without checking for overlapping model contributions.

The report must identify which components are included in each power value.


### 14.3 Switching-Power Convention

Any independently calculated switching-power estimate must use an explicitly documented activity convention.

The activity factor, effective capacitance, voltage, and event frequency must be defined consistently. A formula must never be used without identifying what its activity factor counts.

Two equivalent conventions are permitted.

#### 14.3.1 Convention A — Rising-Transition Activity

When the activity factor represents the expected number of low-to-high charging transitions per cycle, use:

\[
P_{\text{switching}} =
\alpha_{01} \cdot C_{\text{eff}} \cdot V^2 \cdot f
\]

Where:

- `alpha_01` represents the expected number of low-to-high charging transitions per cycle.
- `C_eff` represents the effective capacitance charged by those transitions.
- `V` represents the applicable voltage.
- `f` represents the applicable cycle frequency.

Under this convention, the energy drawn from the supply for each complete low-to-high charging event is represented by:

\[
E_{01} = C_{\text{eff}} \cdot V^2
\]

The factor `1/2` must not be inserted into the power equation when `alpha_01` counts low-to-high charging events and the energy convention above is used.

#### 14.3.2 Convention B — Total Transition Activity

When the activity factor represents the expected total number of transitions per cycle, including both low-to-high and high-to-low transitions, use:

\[
P_{\text{switching}} =
\frac{1}{2} \cdot \alpha_T \cdot C_{\text{eff}} \cdot V^2 \cdot f
\]

Where:

- `alpha_T` represents the expected total number of logic transitions per cycle.
- `C_eff` represents the effective capacitance associated with the evaluated transitions.
- `V` represents the applicable voltage.
- `f` represents the applicable cycle frequency.

Under this convention, the energy associated with one transition, averaged across charging and discharging transitions under the stated capacitive model, is represented by:

\[
E_{\text{transition}} =
\frac{1}{2} \cdot C_{\text{eff}} \cdot V^2
\]

The factor `1/2` is required because the activity factor counts both transition directions.

#### 14.3.3 Activity-Factor Definition and Conversion

The selected convention must be explicitly identified in every calculation and machine-readable result.

If activity is supplied as a probability of any logic transition per cycle, it must not automatically be interpreted as the number of low-to-high charging events.

For a binary signal under a stationary activity model:

\[
\alpha_T = P(\text{transition per cycle})
\]

If rising and falling transitions are equally probable:

\[
\alpha_{01} = \frac{\alpha_T}{2}
\]

The two power expressions are then equivalent:

\[
\alpha_{01} C_{\text{eff}} V^2 f
=
\frac{1}{2}\alpha_T C_{\text{eff}} V^2 f
\]

This equivalence must not be assumed when the transition distribution is not balanced.

For non-stationary activity, asymmetric transition probabilities, or workloads with different rising and falling event rates, the actual transition counts or probabilities must be preserved separately.

For multi-bit or multi-net calculations, the activity and capacitance aggregation method must be documented. A single activity factor must not be applied indiscriminately to unrelated signals.

#### 14.3.4 Frequency and Measurement Window

The frequency `f` must correspond to the cycle or event rate associated with the activity definition.

The report must identify:

- The clock or event source.
- The frequency value and unit.
- The activity observation window.
- The number of observed cycles or events.
- Whether activity is source-declared, calculated, estimated, or obtained from a simulation trace.

If the activity factor is derived from a simulation trace, the trace source, simulation configuration, measurement window, and calculation method must be preserved.

A clock frequency must not be substituted for an unrelated event rate without an explicit and justified relationship.

#### 14.3.5 Required Calculation Metadata

Every independently calculated switching-power result must preserve:

- Selected activity convention: `RISING_TRANSITION` or `TOTAL_TRANSITIONS`.
- Activity-factor value.
- Activity-factor definition and units.
- Effective capacitance value and units.
- Voltage value and units.
- Frequency value and units.
- Calculation equation.
- Input provenance.
- Calculation precision and rounding policy.
- Result value and units.
- Any assumptions or limitations.

The calculation must be reproducible from its recorded inputs.

Missing activity, capacitance, voltage, or frequency data must not be silently replaced with zero or an assumed value.

If the required inputs or their definitions are unavailable, the calculation must be classified as `BLOCKED` or `NOT_EVALUATED`, as appropriate.

#### 14.3.6 Relationship with Liberty Internal Power

An independently calculated switching-power estimate must remain distinct from Liberty internal-power data.

Before combining these values, the methodology must determine whether the Liberty model already includes contributions associated with internal charging, discharging, or other modeled switching effects.

No power component may be counted twice.

If the overlap between independently calculated switching power and Liberty internal power cannot be established or ruled out, retain the values separately and classify any combined result as `BLOCKED`.

#### 14.3.7 Reporting Rule

Every switching-power report must state which activity convention was used and why.

Results calculated using different activity conventions must not be compared directly unless their definitions have been normalized to an equivalent basis.

The selected convention, input definitions, and conversion method must remain traceable throughout extraction, calculation, validation, and reporting.

This section defines a model-based calculation methodology. It does not establish measured physical power consumption or complete circuit-level or chip-level power.


### 14.4 Effective Capacitance

The following quantities must not be treated as interchangeable:

- Input pin capacitance.
- Output load capacitance.
- Net capacitance.
- Effective switched capacitance.
- Total network capacitance.

A pin capacitance value alone does not establish the effective switched capacitance of a circuit.

Any calculated effective capacitance must identify its source and calculation method.

### 14.5 No Double Counting

The experiment must not automatically sum:

- Liberty internal power.
- Independently calculated switching power.
- Cell leakage power.
- Other estimated power components.

Before combining components, document whether the model definitions overlap.

If overlap cannot be ruled out, retain separate values and classify the combined result as `BLOCKED`.

SH-01 does not establish complete circuit or chip power consumption.

## 15. Data Integrity and Machine-Readable Output

The experiment must generate structured outputs suitable for automated analysis.

### 15.1 Required Outputs

The execution must generate the following logical deliverables:

1. Standard-cell inventory.
2. Cell identity and classification records.
3. Library-source metadata inventory.
4. Cell physical metrics.
5. Cell electrical metrics.
6. Timing-arc inventory.
7. Sequential-cell inventory.
8. Power-model inventory.
9. Missing-data report.
10. Parser validation report.
11. Cell consistency report.
12. SHA-256 source manifest.
13. Operating-condition inventory.
14. Table-interpretation records.
15. Metric-origin classification records.
16. Extraction and calculation methodology records.

### 15.2 Recommended Formats

- JSON for machine-readable characterization records.
- CSV for tabular cell inventories.
- Markdown for human-readable reports.
- Original Liberty and LEF files retained as immutable source evidence.

### 15.3 Proposed Output Organization

The following paths define the intended logical organization:

```text
research/
└── asap7/
    └── shared/
        ├── SH-01_STANDARD_CELL_CHARACTERIZATION.md
        └── sh01/
            ├── manifests/
            ├── scripts/
            ├── inventory/
            ├── extracted/
            ├── reports/
            ├── logs/
            └── evidence/
```

Directories must be created only when their corresponding files or experiment artifacts are ready.

Original upstream PDK files must remain in their controlled acquisition location.

SH-01 must reference those files using their exact source paths and integrity identifiers.

### 15.4 Recommended Machine-Readable Files

The following filenames define expected deliverables:

```text
research/asap7/shared/sh01/extracted/
├── cell_inventory.json
├── cell_characterization.json
├── pin_characterization.json
├── timing_arcs.json
├── sequential_cells.json
├── power_characterization.json
├── operating_conditions.json
├── table_interpretation.json
└── extraction_summary.json
```

These filenames must not be treated as existing files until generated and verified.

Every JSON document must include:

- Schema version.
- Extraction tool version.
- Extraction timestamp in UTC.
- Source library identifiers.
- Source file hashes.
- Extraction status.
- Validation status.
- Metric-origin classification.
- Metric availability/evaluation status.
- Explicit missing-data representation.

The extraction output must be deterministic for identical source files, configuration, and tool versions.

Timestamps may differ between independent runs and must be excluded from deterministic content comparisons.

### 15.5 Provenance Requirements

Every generated record must identify:

- Research identifier: SH-01.
- Document version.
- Experiment attempt identifier.
- Library identifier.
- Source file.
- Source SHA-256.
- Source location when available.
- Extraction tool and version.
- Extraction timestamp.
- Output file.
- Output SHA-256.
- Metric-origin classification.
- Metric availability/evaluation status.
- Unit and conversion history, where applicable.

Derived data must remain traceable to the original source.

## 16. Execution Procedure

SH-01 must follow the sequential stages below.

No stage may be reported as completed without supporting execution evidence.

### Stage 0 — Preparation

Objective: Confirm that the experiment is authorized and that all mandatory inputs are identifiable.

Required activities:

- Confirm that the SH-01 specification is approved.
- Confirm the PDK source and version.
- Confirm upstream commit provenance.
- Confirm the standard-cell source files are present.
- Confirm source-file checksums.
- Confirm the analysis environment.
- Identify the extraction tools and versions.
- Record the experiment identifier.
- Record the execution-attempt identifier.

Missing critical inputs must prevent the experiment from entering execution.

### Stage 1 — Source Discovery

Objective: Establish the exact source files applicable to the experiment.

Required activities:

- Locate applicable Liberty files.
- Locate associated physical abstracts when available.
- Identify source library and cell-model identifiers.
- Identify available operating-condition declarations.
- Generate an immutable source inventory.
- Record unavailable expected components.
- Verify source-file hashes against the acquisition manifest.

The source inventory must distinguish discovered files from expected but unavailable files.

### Stage 2 — Liberty Extraction

Objective: Extract source-declared cell-model information.

Required activities:

- Parse each applicable Liberty file.
- Extract library metadata and units.
- Extract cell identities.
- Extract pin information.
- Extract functional expressions.
- Extract cell-area attributes.
- Extract timing models.
- Extract sequential declarations.
- Extract power models.
- Preserve units and operating conditions.
- Record unsupported or incomplete constructs.
- Record parser capability limitations.
- Preserve source locations and references.

Parsing failures must be retained in the execution logs.

### Stage 3 — Cell Classification

Objective: Assign cell-level functional classifications.

Required activities:

- Assign functional categories when supported.
- Identify sequential and combinational cells.
- Identify drive-strength variants.
- Identify physical-only cells.
- Preserve original source names.
- Record unclassified or ambiguous cells explicitly.

Classification must be supported by source information and must not rely exclusively on cell-name assumptions.

### Stage 4 — Cell-Level Consistency Validation

Objective: Verify that extracted cell data is structurally valid, numerically consistent, and traceable to its original sources.

Required activities:

- Perform source-to-extraction consistency checks.
- Perform Liberty structural validation.
- Perform numerical consistency validation.
- Validate cell and pin references.
- Validate timing-table dimensions.
- Validate sequential declarations.
- Validate individual Liberty and LEF cell identity when both representations are available.
- Validate source units and unit inheritance.
- Validate operating-condition associations.
- Generate a cell-level consistency report.

Every check must receive an explicit validation classification.

### Stage 5 — Table and Metric Interpretation

Objective: Establish reproducible interpretation of timing and power model tables.

Required activities:

- Preserve original table indices and values.
- Validate table dimensions.
- Identify table units.
- Record the source operating conditions.
- Apply direct lookup only for exact matching indices.
- Apply interpolation only within declared index ranges.
- Prohibit extrapolation.
- Preserve the calculation method and precision.
- Assign origin classifications to derived values.
- Assign availability/evaluation classifications independently.
- Evaluate timing and power comparability independently.
- Prevent unsupported power-component aggregation.

Every derived value must be reproducible from recorded source inputs.

### Stage 6 — Characterization Data Generation

Objective: Generate deterministic, machine-readable characterization records from verified source inputs.

Required activities:

- Generate the cell inventory.
- Generate pin-characterization records.
- Generate timing-arc records.
- Generate sequential-cell records.
- Generate power and leakage records.
- Generate operating-condition records.
- Generate table-interpretation records.
- Generate the missing-data report.
- Generate the extraction summary.
- Preserve source provenance for every record.
- Calculate output SHA-256 hashes.

Cells with incomplete or unsupported declarations must remain identifiable.

Missing attributes must be represented explicitly as unavailable, not assigned invented values.

### Stage 7 — Automated Validation and Regression

Objective: Ensure that extraction and validation remain stable across repeated executions.

#### 7.1 Automated Checks

The SH-01 validation suite must verify:

1. All declared source files are accounted for.
2. All source hashes match the acquisition manifest.
3. Every extracted cell maps to a source cell.
4. Cell identifiers are unique within their respective source libraries.
5. Extracted areas match source declarations.
6. Pin directions are preserved.
7. Timing arcs retain their source references.
8. Lookup-table dimensions are valid.
9. Sequential declarations are preserved.
10. Units and operating-condition metadata are preserved.
11. Missing or unsupported attributes are reported.
12. Output JSON files are valid and schema-compliant.
13. Every generated record has source provenance.
14. Metric-origin classifications are valid.
15. Metric availability/evaluation classifications are valid.
16. No prohibited extrapolation has occurred.
17. Calculated values can be reproduced from recorded inputs.

#### 7.2 Regression Testing

The regression suite must include:

- Known valid Liberty input.
- Known invalid Liberty input.
- Input with unsupported constructs.
- Input containing multiple cells.
- Input containing combinational cells.
- Input containing sequential cells.
- Input containing timing lookup tables.
- Input containing multidimensional tables.
- Input with missing optional attributes.
- Input with malformed numerical values.
- Input with inconsistent references.
- Input with ambiguous operating-condition declarations.
- Input with missing unit declarations.
- Input with out-of-range interpolation requests.

Test fixtures must be clearly separated from acquired PDK source files.

Synthetic test data must not be presented as actual ASAP7 characterization results.

#### 7.3 Determinism Testing

Execute the extraction pipeline at least twice using identical inputs and configuration.

Compare generated outputs after excluding explicitly non-deterministic metadata such as execution timestamps.

The comparison must identify:

- Missing records.
- Additional records.
- Changed cell attributes.
- Changed pin attributes.
- Changed timing arcs.
- Changed table dimensions.
- Changed numerical values.
- Changed provenance information.
- Changed metric-origin classifications.
- Changed availability/evaluation classifications.
- Changed calculation results.

Any unexplained difference must prevent a reproducibility PASS classification.

#### 7.4 Failure Handling

The pipeline must:

- Return a non-zero exit code for fatal validation failures.
- Preserve diagnostic logs.
- Identify the failing source file and cell when possible.
- Avoid silently generating incomplete output as a successful result.
- Preserve previous verified outputs until replacement outputs pass validation.
- Distinguish execution failures from engineering validation failures.

### Stage 8 — Reporting and Evidence Generation

Objective: Produce an auditable report of the SH-01 execution and its results.

#### 8.1 Required Reports

The SH-01 execution must generate:

```text
research/asap7/shared/sh01/reports/
├── SH01_EXECUTION_REPORT.md
├── SH01_CONSISTENCY_REPORT.md
├── SH01_CELL_INVENTORY_REPORT.md
├── SH01_TIMING_ARC_REPORT.md
├── SH01_POWER_DATA_REPORT.md
├── SH01_OPERATING_CONDITIONS_REPORT.md
├── SH01_TABLE_INTERPRETATION_REPORT.md
└── SH01_REPRODUCIBILITY_REPORT.md
```

Each report must distinguish:

- Verified source facts.
- Source-declared model data.
- Model-extracted data.
- Calculated values.
- Estimated values.
- Physical measurements, if separately authorized and available.
- Unavailable information.
- Unsupported model sections.
- Engineering interpretations.

#### 8.2 Evidence Requirements

The evidence package must include:

- Source repository and revision.
- Source Liberty file inventory.
- Source SHA-256 manifest.
- Acquisition and extraction configuration.
- Tool versions.
- Parser capability report.
- Execution logs.
- Validation logs.
- Regression results.
- Determinism comparison.
- Generated JSON files.
- Table-interpretation records.
- Calculation scripts and parameters.
- Report checksums.

Evidence must be sufficient for an independent engineer to reproduce the extraction process without relying on undocumented manual steps.

#### 8.3 Result Integrity

The following statements must not be made without corresponding evidence:

- All expected ASAP7 libraries were successfully acquired.
- All expected cell families are available.
- All cells were successfully characterized.
- All timing arcs were extracted.
- All power attributes were available.
- All validation tests passed.
- SH-01 is complete.

The absence of a source attribute must be reported as unavailable, not interpreted as zero.

### Stage 9 — SH-01 Acceptance Criteria

SH-01 may be considered technically complete only when all mandatory acceptance criteria have been evaluated.

| ID | Acceptance criterion |
|---|---|
| SH01-AC-01 | Actual ASAP7 source libraries and revisions are identified. |
| SH01-AC-02 | Source files and SHA-256 hashes are recorded. |
| SH01-AC-03 | Liberty files pass structural validation or have documented exceptions. |
| SH01-AC-04 | Cell inventory is generated and traceable to source files. |
| SH01-AC-05 | Cell area and pin declarations are extracted and validated. |
| SH01-AC-06 | Available timing arcs and lookup tables are extracted. |
| SH01-AC-07 | Available sequential-cell declarations are extracted. |
| SH01-AC-08 | Available power and leakage attributes are extracted. |
| SH01-AC-09 | Missing and unsupported attributes are explicitly documented. |
| SH01-AC-10 | Automated regression tests pass or have formally dispositioned failures. |
| SH01-AC-11 | Deterministic extraction is demonstrated. |
| SH01-AC-12 | Reports and evidence are generated and checksummed. |
| SH01-AC-13 | An independent reproduction attempt is documented. |
| SH01-AC-14 | All limitations and unresolved issues are documented. |
| SH01-AC-15 | Metric-origin classifications are preserved. |
| SH01-AC-16 | Liberty units and operating-condition metadata are validated. |
| SH01-AC-17 | Timing and power table dimensions are validated. |
| SH01-AC-18 | Interpolation is bounded to source table ranges. |
| SH01-AC-19 | Extrapolation is prohibited and checked. |
| SH01-AC-20 | Power interpretation and double-counting controls are documented. |
| SH01-AC-21 | Parser support and unsupported constructs are explicitly reported. |

A criterion must not be marked PASS without supporting evidence.

A blocked criterion must remain BLOCKED. It must not be converted into PASS merely because the remaining criteria passed.

A criterion with a detected violation must remain FAIL until the violation is corrected and the relevant validation is repeated successfully.

#### Mandatory Closure Gate

- Any mandatory criterion classified as FAIL prevents SH-01 closure.
- Any mandatory criterion classified as BLOCKED prevents SH-01 closure.
- An exception may be accepted only through a formal, traceable engineering disposition identifying the affected criterion, technical justification, impact, approving authority, and supporting evidence.
- A formal exception does not convert a FAIL or BLOCKED result into PASS.
- All mandatory criteria must have an explicit final disposition before closure.

The overall acceptance report must preserve the original result and any approved exception separately.

### Stage 10 — SH-01 Classification and Closure

SH-01 closure must use independent classification dimensions.

#### 10.1 Execution Status

Permitted values:

- `PLANNED`
- `READY`
- `IN_PROGRESS`
- `COMPLETED`

#### 10.2 Engineering Validation Result

Permitted values:

- `NOT_EVALUATED`
- `PASS`
- `FAIL`
- `BLOCKED`
- `NOT_APPLICABLE`

#### 10.3 Reproducibility Classification

Permitted values:

- `REPRODUCIBLE`
- `PARTIALLY_REPRODUCIBLE`
- `NOT_REPRODUCIBLE`
- `NOT_TESTED`

#### 10.4 Metric Origin and Availability Classification

Every metric must be assigned two independent classifications.

**Metric origin:**

- `SOURCE_DECLARED`
- `MODEL_EXTRACTED`
- `CALCULATED`
- `ESTIMATED`
- `MEASURED`

**Metric availability/evaluation:**

- `AVAILABLE`
- `NOT_MEASURED`
- `NOT_AVAILABLE`
- `NOT_APPLICABLE`
- `NOT_EVALUATED`

Metric origin identifies where a value comes from and how it was obtained.

Metric availability/evaluation identifies whether the required information exists and whether the relevant evaluation has been performed.

These dimensions must not be combined into a single classification.

A metric with origin `MODEL_EXTRACTED` may have availability `AVAILABLE`, but it must never be described as a physical measurement solely on that basis.

A calculated metric must preserve its inputs, method, units, precision, and provenance.

A metric that has not been examined must remain `NOT_EVALUATED`.

A missing source value must not be represented as zero.

#### 10.5 Initial Classification

Before the actual experiment has been executed and its evidence reviewed, the initial classification must remain:

| Dimension | Initial classification |
|---|---|
| Execution Status | PLANNED |
| Engineering Validation Result | NOT_EVALUATED |
| Reproducibility Classification | NOT_TESTED |
| Metric origin | NOT YET ASSIGNED |
| Metric availability/evaluation | NOT_EVALUATED |

This initial classification is a planning state, not an execution result.

#### 10.6 Closure Decision

SH-01 may be closed only after:

1. All mandatory acceptance criteria have been evaluated.
2. Required evidence is present and internally consistent.
3. Unresolved failures and blocked items are explicitly documented and formally dispositioned where permitted.
4. Reproducibility evidence has been reviewed.
5. The final classification has been assigned independently for each dimension.
6. The resulting documentation has been reviewed and approved.

The closure decision must distinguish methodology approval from experimental evidence approval.

The following approval states must be maintained independently:

| Approval dimension | Status |
|---|---|
| Methodology Approval Status | PENDING METHODOLOGY REVIEW |
| Experimental Evidence Approval Status | PENDING EXPERIMENTAL EVIDENCE |

Methodology approval confirms that the experimental procedure, definitions, controls, and acceptance criteria have been reviewed.

Experimental evidence approval confirms that the actual execution outputs, validation records, reproducibility evidence, and reported results have been independently reviewed.

Approval of the methodology does not establish that the experiment has been executed.

Successful execution does not automatically establish formal approval of the experimental evidence.

SH-02 must not begin until SH-01 has been formally closed under the N200 ASAP7 program's governance process.

## 17. Limitations and Interpretation

SH-01 characterizes standard-cell information available from the acquired ASAP7 Liberty and associated physical-library sources.

Its results must be interpreted within the limitations of the predictive academic PDK.

SH-01 does not establish:

- Fabricated silicon performance.
- Commercial process qualification.
- Manufacturing yield.
- Production-ready foundry signoff.
- Complete chip-level power consumption.
- Complete physical timing after routing.
- Thermal behavior of a fabricated device.
- Packaging or board-level electrical behavior.
- Commercial availability of the characterized cells.

Liberty timing and power information is model data associated with declared library conditions.

Its accuracy and applicability depend on the source models, process corners, voltage, temperature, characterization methodology, and tool interpretation.

SH-01 results must be used as standard-cell characterization evidence for subsequent N200 ASAP7 research, not as proof of manufactured N200 silicon performance.

A calculated or interpolated value remains a derived model result. It must not be described as a physical measurement.

An estimated value remains an estimate and must not be promoted to a source-declared or measured value.

## 18. Relationship with Other ASAP7 Research Lines

SH-01 establishes a standard-cell characterization baseline for subsequent shared ASAP7 research lines and N200-specific experiments.

Its outputs may be consumed by other research lines only after their provenance, integrity, completeness, and technical validity have been verified.

SH-01 does not replace or automatically complete any other characterization activity.

| Research line | Relationship with SH-01 |
|---|---|
| SH-02 — Process Corner Characterization | Uses validated cell inventory and source provenance to support independent process-corner evaluation. |
| SH-03 — Voltage Scaling | Uses validated cell models and operating-condition metadata as inputs for voltage-dependent analysis. |
| SH-04 — Temperature Corner Evaluation | Uses verified cell-model and PVT metadata as supporting inputs for temperature-dependent evaluation. |
| SH-05 — Library Characterization | Performs broader library-level characterization. SH-01 remains focused on individual standard cells. |
| SH-06 — Logic Synthesis Optimization | Uses validated cell availability, area, timing, and electrical metadata when supported by the selected synthesis flow. |
| SH-07 — Physical Verification Infrastructure | Uses validated cell inventory and physical-library provenance to support physical verification setup. |
| SH-08 — Parasitic Extraction | Uses validated cell and physical-library references as supporting inputs where required. |
| SH-09 — Automated PPA Evaluation | Consumes validated characterization data when corresponding metrics are available and traceable. |
| SH-10 — Experiment Reproducibility | Uses SH-01 manifests, hashes, tool versions, logs, and evidence to support independent reproduction. |
| SH-11 — Regression Testing Infrastructure | Uses validated SH-01 outputs as regression inputs where applicable. |
| SH-12 — Benchmark Infrastructure | Uses validated characterization data as supporting evidence without treating cell-level model data as measured N200 system performance. |
| N200-specific research lines | May consume SH-01 outputs when technically relevant, with explicit provenance and applicability checks. |

### 18.1 Data Reuse Requirements

Any research line consuming SH-01 outputs must:

1. Identify the exact source artifact and its SHA-256 hash.
2. Record the SH-01 document version and experiment status.
3. Verify that referenced cell and operating-condition metadata match the consuming experiment.
4. Preserve original units and metric definitions.
5. Distinguish measured, calculated, estimated, source-declared, model-extracted, and unavailable values.
6. Avoid treating missing or unverified data as valid characterization results.
7. Record any transformation, filtering, conversion, or normalization applied to source data.
8. Preserve traceability to original Liberty files, LEF files, extraction scripts, tool versions, and execution logs.
9. Verify that any interpolated result remains within the original table ranges.
10. Verify that the consuming methodology does not introduce unsupported extrapolation or double counting.

### 18.2 Dependency and Approval Restrictions

The existence of an SH-01 specification does not establish that experimental outputs are available.

Downstream research lines must not claim SH-01 validation solely because this document has been published.

SH-01 may be considered a validated input only after its required execution stages, acceptance criteria, evidence checks, and formal closure have been completed.

If SH-01 is PLANNED, IN_PROGRESS, BLOCKED, or has failed mandatory acceptance criteria, dependent research activities must explicitly identify that limitation.

No downstream line may silently convert unavailable, incomplete, or failed SH-01 results into a PASS.

### 18.3 N200 and Future Architecture Reuse

The initial execution belongs to the N200 AI-NATIVE research program.

Future reuse by N300 AI-CONCURRENT or another architecture requires an independent validation of:

- Source applicability.
- Library configuration.
- Operating conditions.
- Tool versions.
- Cell availability.
- Metric definitions.
- Experimental configuration.
- Result provenance.

N200 results must not be represented as N300 experimental results.

Shared methodology does not imply shared validation status.

## 19. Final Technical Principle

SH-01 establishes a traceable and reproducible methodology for characterizing individual standard cells in the selected ASAP7 library environment.

The experiment must prioritize:

- Verified PDK and source provenance.
- Accurate extraction of Liberty and physical-library cell data.
- Consistent metric definitions and units.
- Explicit operating-condition identification.
- Reproducible interpretation of multidimensional tables.
- Strict prohibition of unsupported extrapolation.
- Machine-readable outputs.
- SHA-256 integrity verification.
- Reproducible execution and independent verification.
- Strict separation between specification, execution, validation, and experimental results.
- Strict separation between individual-cell characterization and library-level qualification.
- Explicit distinction between model data and physical measurements.

All reported characterization values must be supported by actual source artifacts and execution evidence.

No cell area, timing, capacitance, leakage, internal power, or other characterization value may be invented, assumed, or presented as measured without supporting evidence.

ASAP7 is a predictive academic and research PDK. Results obtained using this platform must not be represented as proof of commercial silicon performance, manufacturing readiness, production yield, or guaranteed physical implementation results.

SH-01 must be formally closed before SH-02 is authorized to use its outputs as validated experimental inputs.

---

## Document Status

| Field | Value |
|---|---|
| Document ID | SH-01 |
| Document Title | Standard Cell Characterization |
| Document Version | 1.2.1 |
| Previous Version | 1.2.0 |
| Research Program | ASAP7 v1.7 |
| Architecture Context | N200 AI-NATIVE — initial execution |
| Future Reuse | N300 AI-CONCURRENT — independent validation |
| Experiment Status | PLANNED — EXPERIMENT NOT YET EXECUTED |
| Execution Status | NOT STARTED |
| Methodology Approval Status | PENDING METHODOLOGY REVIEW |
| Experimental Evidence Approval Status | PENDING EXPERIMENTAL EVIDENCE |
| Methodology Reference | `research/asap7/methodology/EXPERIMENT_PROTOCOL.md` |
| Metrics Reference | `research/asap7/methodology/PPA_METRICS.md` |
| Reproducibility Reference | `research/asap7/methodology/REPRODUCIBILITY.md` |

### Approval Conditions

SH-01 may be marked as completed only after:

1. The experiment has been executed using the approved ASAP7 v1.7 environment.
2. The exact standard-cell library and cell identities have been verified.
3. Required characterization measurements have been collected or explicitly classified as unavailable.
4. Measurement conditions, tool versions, scripts, and source provenance have been recorded.
5. Raw outputs and derived results have been preserved.
6. Reproducibility checks have been completed.
7. Results have been reviewed against the approved experiment protocol and metric definitions.
8. The final report has been reviewed and formally approved.

Methodology approval and experimental evidence approval must be evaluated independently.

Methodology approval alone does not authorize a claim that experimental characterization has been completed.

Experimental evidence approval must be based on actual execution records and supporting artifacts.

Until all applicable conditions are satisfied, the experiment must remain in the planned state.

### Change Control

Any modification to this specification must:

- Preserve the SH-01 research-line identifier.
- Increment the document version when technically substantive.
- Record the reason for the change.
- Preserve the distinction between standard-cell characterization and library-level characterization.
- Remain consistent with the approved ASAP7 research methodology.
- Avoid presenting proposed measurements as completed experimental results.

Changes to the N200 ISA, approved architecture, or RTL are outside the scope of this document.

### Version 1.2.1 Change Record

This revision incorporates the following methodological improvements over version 1.2.0:

- Establishes five exclusive metric-origin classifications: `SOURCE_DECLARED`, `MODEL_EXTRACTED`, `CALCULATED`, `ESTIMATED`, and `MEASURED`.
- Separates metric origin from metric availability and evaluation status.
- Defines independent availability/evaluation classifications: `AVAILABLE`, `NOT_MEASURED`, `NOT_AVAILABLE`, `NOT_APPLICABLE`, and `NOT_EVALUATED`.
- Expands Liberty unit discovery and metadata preservation.
- Defines explicit operating-condition and default-condition handling.
- Strengthens parser capability and semantic validation requirements.
- Defines reproducible multidimensional table interpretation.
- Allows interpolation only within source-declared ranges.
- Prohibits extrapolation.
- Defines precision and rounding requirements.
- Strengthens timing and power comparability criteria.
- Defines switching-power activity conventions and effective-capacitance interpretation.
- Prevents unsupported power-component double counting.
- Strengthens machine-readable output and evidence requirements.
- Separates methodology approval from experimental evidence approval.
- Strengthens downstream data-reuse and closure controls.
- Corrects the SH-05 and SH-06 relationship table formatting.

No experimental results are introduced by this document revision.

### Final Status Declaration

SH-01 defines the standard-cell characterization procedure for the initial N200 AI-NATIVE ASAP7 v1.7 research phase.

It establishes the experimental scope, cell-level characterization requirements, provenance rules, reproducibility expectations, data organization, model interpretation rules, and approval conditions.

It does not claim that characterization has already been executed, that all required libraries are available, or that any particular PPA result has been achieved.

The initial execution belongs to the N200 research program. Future use in N300 AI-CONCURRENT requires an independent validation in the N300 architecture context.

**Current authoritative status: PLANNED — EXPERIMENT NOT YET EXECUTED.**

---

**END OF SH-01 STANDARD CELL CHARACTERIZATION SPECIFICATION**

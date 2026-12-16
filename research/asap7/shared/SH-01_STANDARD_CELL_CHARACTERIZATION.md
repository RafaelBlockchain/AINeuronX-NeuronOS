SH-01 — Standard Cell Characterization

Program: AINeuronX N200 AI-NATIVE — ASAP7 Research Program
Research ID: SH-01
Document: "research/asap7/shared/SH-01_STANDARD_CELL_CHARACTERIZATION.md"
Document Version: 1.0.0
Status: "PLANNED — EXPERIMENT NOT YET EXECUTED"
Technology: ASAP7 Predictive 7nm FinFET
PDK Target: ASAP7 v1.7
Current Architecture Priority: N200 AI-NATIVE
Research Classification: Shared Research Infrastructure

---

1. Purpose

This document defines the experimental methodology for SH-01 Standard Cell Characterization.

The objective is to establish a traceable, technically consistent characterization of the standard-cell libraries supplied by the ASAP7 v1.7 predictive Process Design Kit.

The characterization must identify and document the electrical, timing, functional, and physical properties of the available standard cells.

The resulting data will establish a verified cell-level reference for subsequent N200 ASAP7 synthesis, timing, power, and physical-design experiments.

SH-01 is a shared research line. Its methodology may be reused by future architecture projects, but each architecture must independently validate its implementation and experimental results.

No cell characteristic may be reported as verified without supporting source data and reproducible evidence.

2. Research Objective

SH-01 must establish:

1. An inventory of available standard-cell libraries.
2. Identification of individual standard cells and their functional categories.
3. Identification of available drive-strength variants.
4. Extraction of physical cell-area information.
5. Extraction of timing models and timing arcs.
6. Extraction of input capacitance and output-related constraints.
7. Extraction of leakage and internal-power information when available.
8. Identification of supported process, voltage, and temperature conditions.
9. Validation of Liberty model integrity and consistency.
10. A reproducible cell-characterization database.
11. An explicit record of missing, incomplete, unavailable, or unsupported information.

The final deliverable must provide a traceable characterization of the available ASAP7 standard-cell models.

It must not claim independent transistor-level characterization unless such simulations have actually been executed and validated.

3. Scope

The initial SH-01 scope covers the standard-cell libraries identified by the ASAP7 v1.7 project manifest.

3.1 Expected Library Families

Library| Track configuration| Library version
"asap7sc6t_26"| 6-track| 26
"asap7sc7p5t_27"| 7.5-track| 27
"asap7sc7p5t_28"| 7.5-track| 28

The actual availability of these libraries must be confirmed against the acquired upstream repository and its pinned revision.

The names above identify expected components. They do not establish that their files have already been downloaded or verified.

3.2 Included Characterization

SH-01 includes:

- Combinational standard cells.
- Sequential standard cells.
- Buffer and inverter cells.
- Logic gates.
- Multiplexers.
- Arithmetic-related cells when present.
- Clock-related cells when present.
- Tie cells.
- Filler and physical-only cells when supported by the available physical abstracts.
- Drive-strength variants.
- Available timing and power models.

3.3 Excluded Activities

The following activities are outside the direct scope of SH-01:

- Full N200 RTL synthesis.
- N200 architecture-specific timing analysis.
- N200 floorplanning.
- N200 placement and routing.
- Full process-corner characterization.
- Voltage-scaling experiments.
- Temperature-scaling experiments.
- Full library-level benchmarking across architectures.
- Commercial silicon qualification.
- Foundry signoff.

These activities belong to their respective research lines.

4. Boundary with SH-05 — Library Characterization

SH-01 and SH-05 must remain technically distinguishable.

SH-01 — Standard Cell Characterization

Focuses on individual standard-cell properties:

- Cell functionality.
- Cell area.
- Input capacitance.
- Timing arcs.
- Transition behavior.
- Sequential constraints.
- Leakage information.
- Internal-power information.
- Drive-strength variants.

SH-05 — Library Characterization

Focuses on the broader library as an implementation resource:

- Library organization.
- Technology compatibility.
- Library configuration.
- Available operating conditions.
- Model completeness.
- Library consistency.
- Cross-library comparison.
- Library selection and applicability.

SH-01 produces cell-level characterization records.

SH-05 evaluates the broader library-level implications of those records.

An SH-01 PASS does not automatically establish an SH-05 PASS.

5. PDK Provenance Requirements

No SH-01 execution may begin without identifying the exact source of the standard-cell data.

5.1 Mandatory Provenance Information

Item| Requirement
PDK identity| ASAP7
PDK version| 1.7
Upstream repository| "The-OpenROAD-Project/asap7"
Upstream commit| Complete Git commit SHA
Submodule revisions| Complete revisions where applicable
Library directory| Exact upstream path
Liberty file| Exact source filename
Physical abstract| Exact LEF filename, when available
File integrity| SHA-256
Acquisition record| Traceable manifest
License information| Identified and reviewed

Authoritative upstream repository:

"https://github.com/The-OpenROAD-Project/asap7"

Official project documentation:

"https://asap.asu.edu/"

5.2 Source Integrity

The experiment must preserve the original upstream library files.

No official Liberty, LEF, or technology file may be silently modified.

If a conversion or adaptation is necessary:

1. Preserve the original file.
2. Generate a separate derived file.
3. Record the original SHA-256.
4. Record the derived SHA-256.
5. Document the transformation.
6. Identify the tool and version used.
7. Preserve the transformation command or script.

A locally generated checksum proves consistency with the recorded local file. It does not independently authenticate the file against a vendor-provided checksum.

5.3 Acquisition Gate

The existing ASAP7 acquisition audit must establish:

- Upstream identity.
- Version and commit provenance.
- Required submodule availability.
- File inventory.
- SHA-256 evidence.
- Licensing information.
- Project isolation.

The acquisition audit's successful execution must not be confused with complete library qualification.

SH-01 must independently verify that the actual standard-cell model files required by the experiment are present and usable.

6. Experimental Environment

The experiment must execute in an isolated environment within the N200 ASAP7 research program.

The approved N200 RTL and existing ICS55 V2 implementation must remain untouched.

6.1 Required Environment Information

Record:

- Operating system and version.
- CPU architecture.
- Python version.
- Liberty parsing tool and version.
- Supporting scripts and dependencies.
- Git version.
- Repository commit.
- PDK upstream commit.
- Library file checksums.
- Execution date and time.
- Experiment attempt identifier.

6.2 Recommended Analysis Tools

The initial model-extraction stage may use a deterministic Python-based Liberty parser.

Any parser selected must:

- Support the Liberty constructs present in the source files.
- Preserve cell and pin names.
- Preserve timing-arc relationships.
- Preserve units and operating-condition metadata.
- Detect malformed or unsupported constructs.
- Produce machine-readable output.
- Report parsing failures explicitly.

A parser must not silently discard unsupported data.

Additional simulation tools may be introduced only when their versions, models, assumptions, and applicability are documented.

7. Standard-Cell Classification

Every discovered standard cell must be assigned a functional category.

7.1 Functional Categories

Category| Examples
Inverters| INV
Buffers| BUF
NAND gates| NAND2, NAND3, NAND4
NOR gates| NOR2, NOR3, NOR4
AND gates| AND2, AND3
OR gates| OR2, OR3
XOR gates| XOR2
XNOR gates| XNOR2
Multiplexers| MUX2 and available variants
AO cells| AO21, AO22 and available variants
OA cells| OA21, OA22 and available variants
Flip-flops| Available DFF variants
Latches| Available latch variants
Resettable sequential cells| Available resettable variants
Settable sequential cells| Available settable variants
Clock cells| Available clock buffers and clock gates
Tie cells| TIEHI and TIELO variants
Physical-only cells| Filler and other available physical cells

The examples are classification targets, not an assertion that every listed cell exists in every ASAP7 library.

Only cells actually discovered in the source libraries may enter the verified inventory.

7.2 Cell Identity

Each cell record must preserve:

- Library name.
- Cell name.
- Functional category.
- Source Liberty file.
- Source file SHA-256.
- Drive-strength designation, when identifiable.
- Sequential or combinational classification.
- Availability of physical abstracts.
- Availability of timing models.
- Availability of power models.

Original cell names must never be normalized in a way that destroys source traceability.

8. Required Characterization Metrics

Each available metric must be recorded with its original source, units, and availability classification.

8.1 Physical Metrics

Metric| Unit
Cell area| Source-defined area unit
Cell width| µm, when available
Cell height| µm, when available
Site compatibility| Source-defined physical information
Physical abstract availability| YES / NO

The area unit must be interpreted using the source library and associated physical data.

No area conversion may be applied without a documented conversion factor.

8.2 Electrical Metrics

Metric| Unit
Input pin capacitance| Source-defined capacitance unit
Output pin capacitance limits| Source-defined capacitance unit
Maximum transition| ns or source-defined time unit
Maximum capacitance| Source-defined capacitance unit
Maximum fanout| Number, only when explicitly supported

The experiment must distinguish between actual pin capacitance values and maximum permitted load constraints.

A maximum capacitance constraint must never be reported as measured input capacitance.

8.3 Timing Metrics

For applicable timing arcs, record:

- Related input pin.
- Related output pin.
- Timing sense.
- Timing type.
- Rise transition.
- Fall transition.
- Cell rise delay.
- Cell fall delay.
- Rise transition constraints.
- Fall transition constraints.
- Setup constraints.
- Hold constraints.
- Recovery constraints.
- Removal constraints.
- Minimum pulse-width constraints.

The availability of each timing arc must be documented.

Timing tables must preserve their original index definitions and units.

No single scalar delay may be substituted for a multidimensional timing table without an explicitly documented extraction or calculation method.

8.4 Leakage and Power Metrics

When supported by the Liberty models, record:

- Cell leakage power.
- Leakage conditions.
- Internal power groups.
- Related pins.
- Rise and fall power tables.
- Available operating conditions.
- Required input transition and output load conditions.

Power information must be associated with its actual operating assumptions.

A cell leakage value must not be interpreted as total circuit leakage.

Internal power must not be interpreted as total dynamic power.

Power metrics that lack sufficient conditions or model data must remain explicitly unavailable.

9. Liberty Model Extraction

The Liberty files are the primary source for the initial cell-level model characterization.

9.1 Mandatory Library Metadata

For each Liberty file, extract:

- Library identifier.
- Source filename.
- Source SHA-256.
- Library units.
- Time unit.
- Voltage unit.
- Current unit, when defined.
- Power unit.
- Capacitance unit.
- Resistance unit, when defined.
- Nominal process information, when present.
- Nominal voltage, when present.
- Nominal temperature, when present.
- Operating-condition definitions.
- Wire-load information, when present.
- Default input and output constraints, when present.

Missing metadata must be reported explicitly.

9.2 Cell-Level Data

For every cell:

1. Extract the exact cell name.
2. Extract its declared area.
3. Identify all pins.
4. Identify pin direction.
5. Identify pin functions.
6. Identify sequential functions, when applicable.
7. Extract timing groups.
8. Extract timing tables.
9. Extract power groups.
10. Extract leakage information.
11. Identify unsupported or incomplete model sections.

9.3 Pin-Level Data

For every pin, extract available information:

- Pin name.
- Pin direction.
- Function.
- Related power and ground attributes.
- Capacitance.
- Maximum capacitance.
- Maximum transition.
- Timing-related attributes.
- Three-state or special-function information.

The original Liberty representation must remain recoverable.

9.4 Sequential Cell Data

For sequential cells, identify:

- Clock pin.
- Data pin.
- Set and reset pins.
- Enable pins.
- Output pins.
- Next-state function.
- Clocked-on condition.
- Clear and preset behavior.
- Setup and hold constraints.
- Recovery and removal constraints.
- Minimum pulse-width constraints.

A sequential cell must not be considered fully characterized when essential sequential behavior or timing constraints are absent.

10. Functional Consistency Checks

The extracted cell inventory must undergo structural and functional consistency checks.

10.1 Cell Function

Verify that the declared cell functions are parseable and internally consistent.

For combinational cells, verify that the function expressions are available and can be interpreted.

For sequential cells, verify that the sequential function and relevant control pins can be identified.

10.2 Pin Consistency

Verify:

- Pin names are unique within each cell.
- Pin directions are valid.
- Related-pin references resolve.
- Timing arcs reference valid pins.
- Power groups reference valid pins where required.
- Function expressions reference identifiable signals.

10.3 Timing Consistency

Verify:

- Timing groups are structurally valid.
- Related pins exist.
- Timing types are identifiable.
- Table indices are present where required.
- Table dimensions are consistent with their values.
- Units are retained.
- Missing timing tables are reported.

10.4 Physical Consistency

Where both Liberty and LEF data exist, verify that:

- Cell identities can be matched.
- Physical dimensions are available.
- Physical dimensions are positive.
- Area information is internally consistent within documented tolerances.

A discrepancy between Liberty and LEF area must be reported and investigated.

The experiment must not silently select whichever value appears more favorable.

10.5 Validation Classification

Every validation check MUST receive an explicit result.

Result| Meaning
PASS| The check completed and satisfied its defined criteria.
FAIL| The check completed and detected a violation.
BLOCKED| The check could not be completed because a required input or dependency was unavailable.
NOT_APPLICABLE| The check does not apply to the examined source or cell.
NOT_EVALUATED| The check has not yet been executed.

The overall consistency report MUST preserve individual check results. A successful parser execution MUST NOT automatically imply that all consistency checks passed.

11. Drive-Strength Characterization

Drive-strength variants must be identified separately.

For each functional cell family:

1. Identify available drive-strength variants.
2. Preserve original cell names.
3. Record area by variant.
4. Record input capacitance by variant.
5. Record available timing models by variant.
6. Record available power models by variant.
7. Identify missing or unsupported variants.

Where meaningful equivalent functions exist, prepare comparative tables.

11.1 Example Comparison Structure

Cell function| Cell variant| Area| Input capacitance| Timing model
INV| Source cell name| Source value| Source value| Available / unavailable
NAND2| Source cell name| Source value| Source value| Available / unavailable
BUF| Source cell name| Source value| Source value| Available / unavailable

This table defines the reporting structure. It does not contain measured results.

A drive-strength comparison must not assume that larger cells always provide better system-level performance.

The effects of increased area, input loading, leakage, and internal power must be preserved in the analysis.

12. Process, Voltage, and Temperature Identification

SH-01 must identify the operating conditions represented by each library model.

The experiment must not invent process corners, nominal voltages, or temperatures.

For each source Liberty file, record the operating conditions actually declared by the source.

When multiple libraries or files represent different conditions, maintain separate records.

The following information must be preserved when available:

- Process corner identifier.
- Nominal voltage.
- Nominal temperature.
- Source library identifier.
- Timing model identity.
- Power model identity.

Full process-corner characterization belongs to SH-02.

Voltage scaling belongs to SH-03.

Temperature evaluation belongs to SH-04.

SH-01 identifies and records available conditions but does not replace those independent experiments.

13. Data Integrity and Machine-Readable Output

The experiment must generate structured outputs suitable for automated analysis.

13.1 Required Outputs

1. Standard-cell inventory.
2. Library metadata inventory.
3. Cell physical metrics.
4. Cell electrical metrics.
5. Timing-arc inventory.
6. Sequential-cell inventory.
7. Power-model inventory.
8. Missing-data report.
9. Parser validation report.
10. SHA-256 source manifest.

13.2 Recommended Formats

- JSON for machine-readable characterization records.
- CSV for tabular cell inventories.
- Markdown for human-readable reports.
- Original Liberty and LEF files retained as immutable source evidence.

13.3 Provenance Requirements

Every generated record must identify:

- SH-01.
- Experiment attempt identifier.
- Library identifier.
- Source file.
- Source SHA-256.
- Extraction tool and version.
- Extraction timestamp.
- Output file.
- Output SHA-256.

Derived data must remain traceable to the original source.

14. Proposed Repository Organization

The SH-01 experiment must use the following logical organization:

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

The directory tree defines the intended organization.

Directories must be created only when their corresponding files or experiment artifacts are ready.

Original upstream PDK files must remain in their controlled acquisition location.

SH-01 must reference those files using their exact source paths and integrity identifiers.

15. Execution Procedure

The SH-01 experiment must follow the sequence below.

Stage 0 — Preparation

- Confirm the SH-01 specification is approved.
- Confirm the PDK source and version.
- Confirm upstream commit provenance.
- Confirm the standard-cell libraries are present.
- Confirm the source file checksums.
- Confirm the analysis environment.
- Record the experiment attempt identifier.

Stage 1 — Library Discovery

- Locate all applicable Liberty files.
- Locate associated physical abstracts.
- Identify library families.
- Identify available operating conditions.
- Generate an immutable source inventory.
- Record unavailable expected components.

Stage 2 — Liberty Extraction

- Parse each applicable Liberty file.
- Extract library metadata.
- Extract cell identities.
- Extract pin information.
- Extract functional expressions.
- Extract physical metrics.
- Extract timing models.
- Extract power models.
- Preserve units and conditions.

Stage 3 — Cell Classification

- Assign functional categories.
- Identify sequential and combinational cells.
- Identify drive-strength variants.
- Identify physical-only cells.
- Preserve original source names.

Stage 4 — Consistency Validation

Objective: Verify that the extracted standard-cell characterization data is internally consistent, traceable to its original Liberty sources, and compatible with the declared ASAP7 library configuration.

The validation process MUST NOT modify, normalize destructively, or silently replace source Liberty data.

4.1 Source-to-Extraction Consistency

For every extracted cell:

1. Confirm that the cell name exists in the source Liberty file.
2. Confirm that the cell belongs to the expected library and library family.
3. Preserve the original cell identifier.
4. Verify that the extracted area matches the source declaration.
5. Verify that pin names and directions match the source.
6. Verify that timing-related groups and their associated pin references are preserved.
7. Verify that sequential-cell declarations are represented correctly.
8. Verify that the original source file SHA-256 matches the acquisition manifest.

Any discrepancy MUST be recorded with the source file, cell name, affected attribute, expected value, extracted value, and validation status.

4.2 Liberty Structural Validation

Validate the structural integrity of the Liberty inputs.

The validation MUST check:

- Liberty syntax and parse completion.
- Library declarations and identifiers.
- Cell declarations and uniqueness within each library.
- Pin declarations and direction attributes.
- Timing groups and timing-related attributes.
- Sequential constructs, including flip-flop and latch declarations.
- Power and leakage-related groups when present.
- Lookup-table templates and their declared indices.
- Units and operating-condition declarations.
- Internal references between cells, pins, templates, and timing groups.

Unsupported Liberty constructs MUST be reported explicitly. They MUST NOT be silently discarded or interpreted using undocumented defaults.

4.3 Numerical Consistency

For each extracted numerical attribute:

1. Preserve the original source value and unit.
2. Validate numeric parsing and representation.
3. Reject malformed, non-finite, or structurally invalid values.
4. Verify lookup-table dimensions against their declared templates.
5. Verify that table indices and values have consistent dimensions.
6. Preserve the original precision of extracted values.
7. Record any unit conversion separately from the original source value.

No numerical value may be substituted with an estimate and presented as a measured or source-declared value.

4.4 Cross-Library and Liberty/LEF Consistency

When multiple ASAP7 library variants are available, compare their characterization data without assuming that they are interchangeable.

The comparison MUST identify:

- Cells shared between library variants.
- Cells available only in individual variants.
- Differences in cell area.
- Differences in pin structure.
- Differences in timing arcs.
- Differences in sequential behavior declarations.
- Differences in leakage and power attributes.
- Differences in drive-strength naming and availability.

A difference between library variants is not automatically a failure. It MUST be classified and documented according to its technical significance.

Where both Liberty and LEF data exist, area comparison MUST follow this procedure:

1. Identify the exact Liberty cell and matching LEF macro.
2. Extract the original Liberty area value and its applicable unit or interpretation.
3. Extract the LEF width and height and the LEF database-unit and manufacturing-grid information required for interpretation.
4. Establish the applicable physical area calculation and conversion factors.
5. Confirm that the two values use compatible units and comparable area definitions before comparing them.
6. Record the original values, converted values, conversion method, and any applicable tolerance.
7. Classify discrepancies and preserve the supporting source references.

A Liberty area value and a LEF-derived geometric area MUST NOT be compared directly until their units, scale, and area definitions have been checked.

If the area definitions are not demonstrably comparable, record the comparison as "BLOCKED" or "NOT_APPLICABLE", as appropriate. Do not force an equivalence or silently select one value.

4.5 Validation Classification

Every validation check MUST receive an explicit result.

Result| Meaning
PASS| The check completed and satisfied its defined criteria.
FAIL| The check completed and detected a violation.
BLOCKED| The check could not be completed because a required input or dependency was unavailable.
NOT_APPLICABLE| The check does not apply to the examined source or cell.
NOT_EVALUATED| The check has not yet been executed.

The overall consistency report MUST preserve individual check results.

A successful parser execution MUST NOT automatically imply that all consistency checks passed.

Stage 5 — Characterization Data Extraction

Objective: Generate deterministic, machine-readable characterization records from the verified Liberty sources.

5.1 Cell Inventory

Generate a complete inventory of all successfully parsed cells.

Each record MUST include, when available:

- Library name.
- Library family.
- Cell name.
- Cell area.
- Source Liberty file.
- Source file SHA-256.
- Pin count.
- Input pin count.
- Output pin count.
- Sequential-cell classification.
- Available timing arcs.
- Available power attributes.
- Extraction status.

Cells with incomplete or unsupported declarations MUST remain identifiable in the inventory.

5.2 Pin Characterization

For each cell pin, extract:

- Pin name.
- Pin direction.
- Related bus declaration, when applicable.
- Capacitance attributes, when declared.
- Maximum capacitance constraints, when declared.
- Maximum transition constraints, when declared.
- Function or Boolean expression, when declared.
- Related timing and power groups.

Missing attributes MUST be represented explicitly as unavailable, not assigned invented values.

5.3 Timing Arc Characterization

Extract the timing arcs declared in the Liberty source.

For each arc, preserve:

- Cell name.
- Source pin.
- Destination pin.
- Timing type.
- Timing sense.
- Related timing condition.
- Related timing tables.
- Transition and timing model information.
- Table template references.
- Original units.
- Source file and source hash.

Lookup-table data MUST preserve the original index and value arrays.

The extraction process MUST NOT assume that every cell has the same timing arcs or table dimensions.

5.4 Sequential Cell Characterization

Identify sequential cells and extract their declared sequential behavior.

Where present, preserve:

- Clock pin.
- Clock edge or polarity.
- Data input.
- Output pins.
- Clear and preset controls.
- Enable conditions.
- Next-state expressions.
- Setup constraints.
- Hold constraints.
- Clock-to-output timing.
- Recovery and removal constraints.
- Minimum pulse-width constraints.

A sequential declaration MUST NOT be inferred solely from a cell name.

5.5 Power and Leakage Characterization

Extract power-related attributes when they exist in the source Liberty data.

The extraction MUST distinguish:

- Leakage power.
- Internal power.
- Switching-related power information.
- Related power tables.
- Related pin and transition conditions.
- Operating-condition metadata.

The report MUST identify whether each value is directly declared in Liberty or derived through a documented calculation.

Liberty power models MUST NOT be presented as complete physical-chip power measurements.

5.6 Machine-Readable Output

Generate deterministic output in JSON.

The recommended output structure is:

research/asap7/shared/sh01/extracted/
├── cell_inventory.json
├── cell_characterization.json
├── pin_characterization.json
├── timing_arcs.json
├── sequential_cells.json
├── power_characterization.json
└── extraction_summary.json

These filenames define the expected deliverables. They MUST NOT be treated as existing files until generated and verified.

Every JSON document MUST include:

- Schema version.
- Extraction tool version.
- Extraction timestamp in UTC.
- Source library identifiers.
- Source file hashes.
- Extraction status.
- Validation status.
- Explicit missing-data representation.

The extraction output MUST be deterministic for identical source files, configuration, and tool versions.

Timestamps MAY differ between independent runs and MUST be excluded from deterministic content comparisons.

Stage 6 — Automated Validation and Regression

Objective: Ensure that extraction and validation remain stable across repeated executions and future changes.

6.1 Automated Checks

The SH-01 validation suite MUST verify:

1. All declared source files are accounted for.
2. All source hashes match the acquisition manifest.
3. Every extracted cell maps to a source cell.
4. Cell identifiers are unique within their respective libraries.
5. Extracted areas match source declarations.
6. Pin directions are preserved.
7. Timing arcs retain their source references.
8. Lookup-table dimensions are valid.
9. Sequential declarations are preserved.
10. Missing or unsupported attributes are reported.
11. Output JSON files are valid and schema-compliant.
12. Every generated record has source provenance.

6.2 Regression Testing

The regression suite MUST include:

- Known valid Liberty input.
- Known invalid Liberty input.
- Input with unsupported constructs.
- Input containing multiple cells.
- Input containing combinational cells.
- Input containing sequential cells.
- Input containing timing lookup tables.
- Input with missing optional attributes.
- Input with malformed numerical values.
- Input with inconsistent references.

Test fixtures MUST be clearly separated from acquired production PDK sources.

Synthetic test data MUST NOT be presented as actual ASAP7 characterization results.

6.3 Determinism Testing

Execute the extraction pipeline at least twice using identical inputs and configuration.

Compare generated outputs after excluding explicitly non-deterministic metadata such as execution timestamps.

The comparison MUST identify:

- Missing records.
- Additional records.
- Changed cell attributes.
- Changed pin attributes.
- Changed timing arcs.
- Changed table dimensions.
- Changed numerical values.
- Changed provenance information.

Any unexplained difference MUST prevent a reproducibility PASS classification.

6.4 Failure Handling

The pipeline MUST:

- Return a non-zero exit code for fatal validation failures.
- Preserve diagnostic logs.
- Identify the failing source file and cell when possible.
- Avoid silently generating incomplete output as a successful result.
- Preserve previous verified outputs until replacement outputs pass validation.
- Distinguish execution failures from engineering validation failures.

Stage 7 — Reporting and Evidence Generation

Objective: Produce an auditable report of the SH-01 execution and its results.

7.1 Required Reports

The SH-01 execution MUST generate:

research/asap7/shared/sh01/reports/
├── SH01_EXECUTION_REPORT.md
├── SH01_CONSISTENCY_REPORT.md
├── SH01_LIBRARY_INVENTORY_REPORT.md
├── SH01_TIMING_ARC_REPORT.md
├── SH01_POWER_DATA_REPORT.md
└── SH01_REPRODUCIBILITY_REPORT.md

Each report MUST distinguish verified source facts, extracted data, calculated values, unavailable information, and engineering interpretations.

7.2 Evidence Requirements

The evidence package MUST include:

- Source repository and revision.
- Source Liberty file inventory.
- Source SHA-256 manifest.
- Acquisition and extraction configuration.
- Tool versions.
- Execution logs.
- Validation logs.
- Regression results.
- Determinism comparison.
- Generated JSON files.
- Report checksums.

Evidence MUST be sufficient for an independent engineer to reproduce the extraction process without relying on undocumented manual steps.

7.3 Result Integrity

The following statements MUST NOT be made without corresponding evidence:

- All ASAP7 libraries were successfully acquired.
- All expected cell families are available.
- All cells were successfully characterized.
- All timing arcs were extracted.
- All power attributes were available.
- All validation tests passed.
- SH-01 is complete.

The absence of a source attribute MUST be reported as unavailable, not interpreted as zero.

Stage 8 — SH-01 Acceptance Criteria

SH-01 may be considered technically complete only when all mandatory acceptance criteria have been evaluated.

ID| Acceptance criterion
SH01-AC-01| Actual ASAP7 source libraries and revisions are identified.
SH01-AC-02| Source files and SHA-256 hashes are recorded.
SH01-AC-03| Liberty files pass structural validation or have documented exceptions.
SH01-AC-04| Cell inventory is generated and traceable to source files.
SH01-AC-05| Cell area and pin declarations are extracted and validated.
SH01-AC-06| Available timing arcs and lookup tables are extracted.
SH01-AC-07| Available sequential-cell declarations are extracted.
SH01-AC-08| Available power and leakage attributes are extracted.
SH01-AC-09| Missing and unsupported attributes are explicitly documented.
SH01-AC-10| Automated regression tests pass or have formally dispositioned failures.
SH01-AC-11| Deterministic extraction is demonstrated.
SH01-AC-12| Reports and evidence are generated and checksummed.
SH01-AC-13| An independent reproduction attempt is documented.
SH01-AC-14| All limitations and unresolved issues are documented.

A criterion MUST NOT be marked PASS without supporting evidence.

A blocked criterion MUST remain BLOCKED. It MUST NOT be converted into PASS merely because the remaining criteria passed.

A criterion with a detected violation MUST remain FAIL until the violation is corrected and the relevant validation is repeated successfully.

Mandatory closure gate:

- Any mandatory criterion classified as FAIL prevents SH-01 closure.
- Any mandatory criterion classified as BLOCKED prevents SH-01 closure.
- An exception may be accepted only through a formal, traceable engineering disposition identifying the affected criterion, technical justification, impact, approving authority, and supporting evidence.
- A formal exception does not convert a FAIL or BLOCKED result into PASS.
- All mandatory criteria must have an explicit final disposition before closure.

The overall acceptance report MUST preserve the original result and any approved exception separately.

Stage 9 — SH-01 Classification and Closure

SH-01 closure MUST use the four independent classification dimensions defined in the N200 ASAP7 methodology.

9.1 Execution Status

Permitted values:

- "PLANNED"
- "READY"
- "IN_PROGRESS"
- "COMPLETED"

9.2 Engineering Validation Result

Permitted values:

- "NOT_EVALUATED"
- "PASS"
- "FAIL"
- "BLOCKED"
- "NOT_APPLICABLE"

9.3 Reproducibility Classification

Permitted values:

- "REPRODUCIBLE"
- "PARTIALLY_REPRODUCIBLE"
- "NOT_REPRODUCIBLE"
- "NOT_TESTED"

9.4 Individual Metric Availability

Permitted values:

- "MEASURED"
- "CALCULATED"
- "ESTIMATED"
- "NOT_MEASURED"
- "NOT_AVAILABLE"
- "NOT_APPLICABLE"

Metric availability MUST be assigned individually to each metric or attribute.

The existence of a Liberty value does not make it a physical measurement.

Source-declared Liberty values MUST be identified as source-declared data, not as measurements obtained from fabricated silicon.

9.5 Initial Classification

Before the actual experiment has been executed and its evidence reviewed, the initial classification MUST remain:

Dimension| Initial classification
Execution Status| PLANNED
Engineering Validation Result| NOT_EVALUATED
Reproducibility Classification| NOT_TESTED
Individual Metric Availability| NOT_MEASURED

This initial classification is a planning state, not an execution result.

9.6 Closure Decision

SH-01 may be closed only after:

1. All mandatory acceptance criteria have been evaluated.
2. Required evidence is present and internally consistent.
3. Unresolved failures and blocked items are explicitly documented and formally dispositioned where permitted.
4. Reproducibility evidence has been reviewed.
5. The final classification has been assigned independently for each dimension.
6. The resulting documentation has been reviewed and approved.

SH-02 MUST NOT begin until SH-01 has been formally closed under the N200 ASAP7 program's governance process.

Stage 10 — Limitations and Interpretation

SH-01 characterizes standard-cell information available from the acquired ASAP7 Liberty and associated library sources.

Its results MUST be interpreted within the limitations of the predictive academic PDK.

SH-01 does not establish:

- Fabricated silicon performance.
- Commercial process qualification.
- Manufacturing yield.
- Production-ready foundry sign-off.
- Complete chip-level power consumption.
- Complete physical timing after routing.
- Thermal behavior of a fabricated device.
- Packaging or board-level electrical behavior.
- Commercial availability of the characterized cells.

Liberty timing and power information is model data associated with declared library conditions. Its accuracy and applicability depend on the source models, process corners, voltage, temperature, characterization methodology, and tool interpretation.

SH-01 results MUST be used as standard-cell characterization evidence for subsequent N200 ASAP7 research, not as proof of manufactured N200 silicon performance.

Stage 11 — Relationship with Other ASAP7 Research Lines

SH-01 establishes the standard-cell characterization baseline required by subsequent shared ASAP7 research lines and N200-specific experiments.

Its outputs may be consumed by other research lines only after their provenance, integrity, completeness, and technical validity have been verified.

SH-01 does not replace or automatically complete any other characterization activity.

Research line| Relationship with SH-01
SH-02 — Process Corner Characterization| Uses the validated standard-cell inventory and Liberty provenance to identify and characterize process-corner models.
SH-03 — Voltage Scaling| Uses validated cell models and operating-condition metadata as inputs for voltage-dependent analysis.
SH-04 — Temperature Corner Evaluation| Uses verified library and PVT metadata to establish the characterization baseline for temperature-dependent evaluation.
SH-05 — Library Characterization| Performs broader library-level characterization. SH-01 remains focused on individual standard-cell characterization and must not be treated as a substitute for SH-05.
SH-06 — Logic Synthesis Optimization| Uses validated cell availability, area, timing, and electrical metadata when supported by the selected synthesis flow.
SH-07 — Physical Verification Infrastructure| Uses the validated cell inventory and associated physical-library provenance to support physical verification setup.
SH-08 — Parasitic Extraction| Uses the validated cell and physical-library references as supporting inputs where required by the extraction flow.
SH-09 — Automated PPA Evaluation| Consumes validated characterization data when the corresponding metrics are available and their provenance is traceable.
SH-10 — Experiment Reproducibility| Uses SH-01 manifests, hashes, tool versions, logs, and evidence to support independent reproduction.
SH-11 — Regression Testing Infrastructure| Uses validated SH-01 outputs as regression inputs where applicable.
SH-12 — Benchmark Infrastructure| Uses validated characterization data as supporting evidence for benchmark interpretation, without treating library-level metrics as measured N200 system performance.
N200-specific research lines| May consume SH-01 outputs when technically relevant, with explicit provenance and applicability checks.

11.1 Data Reuse Requirements

Any research line consuming SH-01 outputs must:

1. Identify the exact source artifact and its SHA-256 hash.
2. Record the SH-01 document version and experiment status.
3. Verify that the referenced library, cell, process corner, voltage, and temperature metadata match the consuming experiment.
4. Preserve the original units and metric definitions.
5. Distinguish measured, calculated, estimated, and unavailable values.
6. Avoid treating missing or unverified data as valid characterization results.
7. Record any transformation, filtering, conversion, or normalization applied to the source data.
8. Preserve traceability to the original Liberty, LEF, extraction scripts, tool versions, and execution logs.

11.2 Dependency and Approval Restrictions

The existence of an SH-01 specification does not establish that its experimental outputs are available.

Downstream research lines must not claim SH-01 validation solely because this document has been published.

SH-01 may be considered a validated input only after its required execution stages, acceptance criteria, evidence checks, and formal closure have been completed.

If SH-01 is PLANNED, IN_PROGRESS, BLOCKED, or has failed mandatory acceptance criteria, dependent research activities must explicitly identify that limitation.

No downstream line may silently convert an unavailable, incomplete, or failed SH-01 result into a PASS.

---

Stage 12 — Final Technical Principle

SH-01 establishes a traceable and reproducible methodology for characterizing individual standard cells in the selected ASAP7 library environment.

The experiment must prioritize:

- Verified PDK and library provenance.
- Accurate extraction of Liberty and physical-library data.
- Consistent metric definitions and units.
- Explicit PVT identification.
- Machine-readable outputs.
- SHA-256 integrity verification.
- Reproducible execution and independent verification.
- Strict separation between specification, execution, validation, and experimental results.

All reported characterization values must be supported by actual source artifacts and execution evidence.

No cell area, timing, capacitance, leakage, internal power, or other characterization value may be invented, assumed, or presented as measured without supporting evidence.

ASAP7 is a predictive academic and research PDK. Results obtained using this platform must not be represented as proof of commercial silicon performance, manufacturing readiness, production yield, or guaranteed physical implementation results.

SH-01 must be formally closed before SH-02 is authorized to use its outputs as validated experimental inputs.

Document Status

Field| Value
Document| SH-01 — Standard Cell Characterization
Document version| 1.0.0
Research program| AINeuronX N200 ASAP7
Repository| RafaelBlockchain/AINeuronX-NeuronOS
Document path| "research/asap7/shared/SH-01_STANDARD_CELL_CHARACTERIZATION.md"
Experiment execution status| PLANNED — EXPERIMENT NOT YET EXECUTED
Engineering validation result| NOT_EVALUATED
Reproducibility classification| NOT_TESTED
Individual metric availability| NOT_MEASURED
Next research line| SH-02 — Process Corner Characterization
Authorization condition| Formal SH-01 experimental closure

END OF SH-01 STANDARD CELL CHARACTERIZATION SPECIFICATION

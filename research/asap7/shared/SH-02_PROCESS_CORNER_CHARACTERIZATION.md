SH-02 — Process Corner Characterization

Program: AINeuronX N200 AI-NATIVE — ASAP7 Research Program
Research ID: SH-02
Document: "research/asap7/shared/SH-02_PROCESS_CORNER_CHARACTERIZATION.md"
Document Version: 1.0.0
Status: PLANNED — EXPERIMENT NOT YET EXECUTED
Technology: ASAP7 Predictive 7nm FinFET
PDK Target: ASAP7 v1.7
Current Architecture Priority: N200 AI-NATIVE
Research Classification: Shared Research Infrastructure

---

1. Purpose

This document defines the experimental methodology for SH-02 Process Corner Characterization.

The objective is to establish a traceable and technically consistent evaluation of process-dependent variations represented by the applicable ASAP7 v1.7 technology and standard-cell library models.

The characterization must identify the process-corner models actually available, verify their provenance and operating-condition declarations, and evaluate the differences in their source-declared timing and power characteristics under controlled and comparable conditions.

SH-02 establishes a common process-corner characterization methodology for the N200 ASAP7 research program.

The experiment must distinguish process-dependent effects from voltage-dependent and temperature-dependent effects.

The existence of this specification does not establish that the experiment has been executed, that any process corner has been validated, or that a particular corner is suitable for an implementation.

No process-corner characteristic may be reported as verified without supporting source data, documented conditions, and reproducible evidence.

2. Research Objectives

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

The experiment must preserve the distinction between source-declared model information, calculated comparisons, tool-generated estimates, and unavailable information.

3. Scope

The initial SH-02 scope covers process-corner identification and characterization using the applicable ASAP7 v1.7 source models.

The research must use only source files whose provenance can be established through the approved PDK acquisition and provenance records.

3.1 Expected Library Families

The following library families are discovery targets:

Library family| Track configuration| Version identifier
"asap7sc6t_26"| 6-track| 26
"asap7sc7p5t_27"| 7.5-track| 27
"asap7sc7p5t_28"| 7.5-track| 28

These entries identify expected library families, not verified process-corner coverage.

Actual availability must be established from the acquired upstream source, pinned repository revision, submodule revisions, source-file inventory, and local SHA-256 evidence.

The experiment must not assume that every library family provides an identical set of process corners.

3.2 Included Activities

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

3.3 Excluded Activities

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

3.4 Research Boundary

SH-02 evaluates process-corner model variation.

It does not establish that an individual library family is universally superior or that a particular corner represents every possible physical implementation condition.

A process-corner result must always identify the exact source library, operating conditions, analysis configuration, and applicable limitations.

4. Relationship with SH-01, SH-03, SH-04, and SH-05

SH-02 depends on source traceability and cell-model information established by the shared research methodology.

4.1 Relationship with SH-01 — Standard Cell Characterization

SH-01 characterizes individual standard-cell properties.

SH-02 uses the applicable cell inventory and source-model traceability to identify and compare process-dependent model variations.

SH-01 provides cell-level identity and source information.

SH-02 evaluates how available model characteristics differ across process corners.

An SH-01 PASS does not automatically establish an SH-02 PASS.

An SH-02 PASS does not automatically establish complete library qualification.

4.2 Relationship with SH-03 — Voltage Scaling

SH-03 evaluates voltage-dependent behavior.

SH-02 must not attribute a timing or power difference exclusively to process variation when the compared models also use different voltage conditions.

For process-only comparisons, voltage must be held constant whenever compatible source models permit it.

If voltage cannot be held constant, the comparison must be identified as a combined PVT comparison rather than an isolated process-corner result.

4.3 Relationship with SH-04 — Temperature Corner Evaluation

SH-04 evaluates temperature-dependent behavior.

SH-02 must not attribute a difference exclusively to process variation when the compared models use different temperature conditions.

For process-only comparisons, temperature must be held constant whenever compatible source models permit it.

If temperature cannot be held constant, the comparison must be identified as a combined PVT comparison.

4.4 Relationship with SH-05 — Library Characterization

SH-05 evaluates broader library organization, completeness, compatibility, and implementation-resource characteristics.

SH-02 records process-corner availability and model-level observations.

SH-02 must not produce library rankings or broad library-selection conclusions.

An SH-02 PASS does not establish an SH-05 PASS.

4.5 Separation Rules

The following boundaries are mandatory:

Research line| Primary responsibility
SH-01| Individual standard-cell characterization
SH-02| Process-corner characterization
SH-03| Voltage-scaling evaluation
SH-04| Temperature-corner evaluation
SH-05| Broader library characterization

Shared source files and evidence may be referenced across these research lines.

Their experiment identifiers, acceptance decisions, and results must remain independent.

5. PDK Provenance Requirements

No SH-02 execution may begin without identifying the exact source of the models under evaluation.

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

The current acquisition record identifies the pinned upstream commit:

"d24f8b857ff74cf5b21ab18a7e1b11a3954c449b"

This identifier is the acquisition baseline documented by the current project manifest. Every SH-02 execution must verify that the active source revision matches its recorded experiment inputs rather than relying solely on this document.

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

5.3 Current Acquisition Qualification Boundary

The acquisition audit has established the upstream repository identity, pinned revision, submodule revisions, local file inventory, and local checksum inventory.

The current provenance manifest does not establish independent vendor checksum authentication or completed licensing review.

SH-02 must preserve these distinctions.

A successful acquisition audit is not equivalent to complete process-corner qualification.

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

A derived model must never replace the original source evidence.

A locally generated SHA-256 proves consistency with the recorded local file. It does not independently authenticate the file against a vendor-published checksum.

6. Process-Corner Identification

The experiment must discover process corners from actual source data.

It must not infer process-corner availability solely from directory names, filename fragments, or assumed industry conventions.

6.1 Discovery Sources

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

6.2 Process-Corner Identity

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

6.3 Corner Classification

Process-corner classifications may be assigned only when supported by source declarations or authoritative source documentation.

Possible classification labels include:

- "TYPICAL"
- "FAST"
- "SLOW"
- "MIXED"
- "OTHER"
- "UNCLASSIFIED"

These are classification labels, not assertions that any particular corner exists in the acquired ASAP7 libraries.

A corner must remain "UNCLASSIFIED" when its process interpretation cannot be established from available evidence.

Mixed process conditions must not be silently classified as a uniform fast or slow corner.

6.4 PVT Metadata Separation

Every corner record must distinguish:

- Process condition.
- Voltage condition.
- Temperature condition.

The experiment must never assume that a filename containing a process-related identifier proves the voltage and temperature used by the model.

If the source declares only a combined PVT identity and does not expose independently verifiable conditions, the record must preserve that limitation.

6.5 Missing or Ambiguous Metadata

Missing metadata must be represented explicitly.

Permitted classifications include:

- "AVAILABLE"
- "UNAVAILABLE"
- "NOT_DECLARED"
- "AMBIGUOUS"
- "UNSUPPORTED"
- "NOT_APPLICABLE"
- "NOT_VERIFIED"

The experiment must not substitute assumed nominal values for missing source declarations.

7. Controlled Comparison Conditions

Process-corner comparisons require controlled conditions.

A comparison is valid only when its relevant inputs and model assumptions are sufficiently equivalent to isolate the intended process variation.

7.1 Process-Only Comparison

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

If a source model does not permit the required condition matching, the experiment must document the limitation.

7.2 Combined PVT Comparison

When process, voltage, or temperature differ simultaneously, the result must be classified as a combined PVT comparison.

A combined PVT comparison must not be presented as an isolated process effect.

The report must identify every differing condition.

7.3 Cross-Library Comparison

Comparisons between different library families must be identified separately from same-family process-corner comparisons.

Differences in track configuration, library version, cell geometry, cell naming, drive strength, and characterization methodology may affect the result.

A cross-library comparison must not be used as proof of a process-only effect unless these differences have been controlled and justified.

7.4 Incompatible Models

When models are incompatible, the experiment must:

1. Preserve their source records.
2. Record the incompatibility.
3. Exclude the comparison from quantitative process-only conclusions.
4. Identify the reason for exclusion.
5. Retain any valid descriptive source information.

Missing data must never be replaced with zero or fabricated values.

8. Timing Characterization

Timing evaluation must use the source-declared Liberty models and documented analysis conditions.

8.1 Timing Data Inventory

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

8.2 Timing Comparison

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

8.3 Timing Difference Calculation

When comparable numeric values are available, the experiment may calculate:

[
\Delta t = t_{\mathrm{corner}}-t_{\mathrm{reference}}
]

Relative difference may be calculated as:

[
\Delta t_{%} =
\frac{t_{\mathrm{corner}}-t_{\mathrm{reference}}}
{t_{\mathrm{reference}}}\times100
]

The reference corner and comparison conditions must be explicitly identified.

If the reference value is zero, unavailable, or unsuitable for relative comparison, the percentage difference must be reported as unavailable.

The experiment must preserve original values and units alongside calculated differences.

8.4 Static Timing Analysis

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

9. Leakage and Internal-Power Characterization

Power-model comparison is permitted only when the applicable source models provide sufficient information.

9.1 Leakage Information

Record available:

- Cell leakage-power attributes.
- Leakage conditions.
- Related operating conditions.
- Process-corner identity.
- Voltage and temperature.
- Original units.
- Source Liberty file.
- Source SHA-256.

Leakage comparisons must identify the exact source conditions.

A cell leakage value must not be interpreted as total circuit leakage.

9.2 Internal-Power Information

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

Internal power must not be interpreted as total dynamic power.

9.3 Power Comparison Restrictions

Power comparisons must use equivalent operating conditions whenever the objective is to isolate process-dependent variation.

If source models use different voltage or temperature conditions, the result must be classified as a combined PVT comparison.

Missing power information must remain explicitly unavailable.

Liberty power information must not be represented as measured physical-chip power.

10. Cell and Model Coverage

The experiment must establish coverage for each discovered process corner.

10.1 Coverage Dimensions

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

10.2 Coverage Classification

 

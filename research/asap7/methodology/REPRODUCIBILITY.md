ASAP7 Experiment Reproducibility
      
Project: AINeuronX N200 AI-NATIVE
Research Program: ASAP7 Predictive Physical Design
Document: "research/asap7/methodology/REPRODUCIBILITY.md"
Document Version: 2.0.0
Status: APPROVED METHODOLOGY BASELINE
Architecture: AINeuronX N200 AI-NATIVE
ISA Baseline: N200 ISA v2.0.0
Technology Research Platform: ASAP7 Predictive 7nm FinFET PDK
Research Scope: 12 Shared Research Lines + 58 N200-Specific Research Lines
Total Research Lines: 70
Related Documents:

- "research/asap7/README.md"
- "research/asap7/methodology/EXPERIMENT_PROTOCOL.md" v2.0.0
- "research/asap7/methodology/PPA_METRICS.md" v2.0.0

---

1. Purpose

This document establishes the mandatory reproducibility requirements for all experiments conducted within the AINeuronX N200 AI-NATIVE ASAP7 research program.

Every experiment must preserve sufficient technical information and original evidence to allow another engineer to reconstruct its execution environment, inspect its inputs, repeat its procedures, and independently evaluate its results.

Reproducibility is a mandatory requirement for accepting experimental evidence.

A successful tool execution alone does not establish reproducibility.

This methodology defines the requirements for:

- Experiment identity and versioning.
- Repository and source-code integrity.
- PDK and standard-cell library traceability.
- Toolchain and dependency control.
- Execution-environment preservation.
- Input and output manifests.
- Cryptographic integrity.
- Configuration and constraint preservation.
- Random seed and deterministic execution control.
- Command and script capture.
- Original evidence preservation.
- Independent reproduction.
- Result comparison and tolerance management.
- Reproducibility classification.
- Reproduction review and acceptance.

This document must be applied together with the experiment lifecycle and status requirements defined in "EXPERIMENT_PROTOCOL.md" v2.0.0 and the measurement requirements defined in "PPA_METRICS.md" v2.0.0.

---

2. Scope

This methodology applies exclusively to the current N200 ASAP7 research program.

The authorized research scope consists of:

- All 12 shared ASAP7 research lines.
- All 58 N200-specific research lines.
- RTL synthesis and logic optimization.
- Standard-cell and process-corner characterization.
- Register and memory characterization.
- Arithmetic and numeric-format evaluation.
- Systolic-array experiments.
- Static timing analysis.
- Power and energy estimation.
- Floorplanning, placement, clock-tree synthesis, and routing.
- Parasitic extraction.
- Physical verification.
- Automated PPA evaluation.
- Benchmark and regression infrastructure.

The current execution priority is N200 AI-NATIVE.

N300 AI-CONCURRENT must remain outside the active experimental execution scope until N200 has completed its formal research closure and approval.

Shared methodology may be reused in a later N300 phase, but N300 results must be independently generated, evaluated, reproduced, and approved.

No N200 experiment result may be presented as evidence of N300 performance or reproducibility.

2.1 Authorized Research Scope

The shared research lines are:

- SH-01 Standard Cell Characterization.
- SH-02 Process Corner Characterization.
- SH-03 Voltage Scaling.
- SH-04 Temperature Corner Evaluation.
- SH-05 Library Characterization.
- SH-06 Logic Synthesis Optimization.
- SH-07 Physical Verification Infrastructure.
- SH-08 Parasitic Extraction.
- SH-09 Automated PPA Evaluation.
- SH-10 Experiment Reproducibility.
- SH-11 Regression Testing Infrastructure.
- SH-12 Benchmark Infrastructure.

The N200-specific research lines are:

- N200-01 through N200-58.

Every experiment must identify the research line to which it belongs.

The total authorized scope is 70 research lines.

2.2 Architecture and ISA Preservation

All experiments must preserve the approved N200 architecture and functional behavior.

The mandatory architectural baseline is:

- Architecture: AINeuronX N200 AI-NATIVE.
- ISA: N200 ISA v2.0.0.
- Official reference frequency: 75 MHz.
- Approved vector register width: 512 bits.

Experimental frequency targets may include:

- 100 MHz.
- 150 MHz.
- 200 MHz.
- 250 MHz.
- 300 MHz.

These targets are experimental evaluation points and do not replace the official 75 MHz reference frequency.

The reproducibility process must not authorize modifications to the approved ISA, functional architecture, or RTL behavior.

Any separately approved engineering change must have its own traceable authorization and experiment revision.

---

3. Reproducibility Principles

Every experiment must follow these principles:

1. Traceability: Every result must be linked to an identifiable experiment and revision.
2. Input integrity: All relevant input files must be identifiable and verifiable.
3. Environment integrity: Tool versions, libraries, dependencies, and execution conditions must be recorded.
4. Command transparency: Execution commands and relevant parameters must be preserved.
5. Evidence preservation: Original reports, logs, and generated artifacts must be retained.
6. Repeatability: The experiment must be executable again using its documented configuration.
7. Independent verification: Reproduction attempts must be distinguishable from the original execution.
8. Controlled comparison: Differences between executions must be evaluated using predefined criteria.
9. Change accountability: Any change to inputs, tools, libraries, or methodology must be documented.
10. No unsupported conclusions: Missing evidence must not be replaced with assumptions.

A reproducibility classification must be supported by actual evidence.

A successful original execution is not sufficient to establish independent reproducibility.

An experiment must not be classified as reproducible solely because its source code remains available.

---

4. Experiment Identity and Versioning

Every experiment must have a unique and stable identifier.

The identifier must remain associated with all related configurations, reports, logs, and artifacts.

Each experiment record must identify:

- Experiment ID.
- Experiment name.
- Research category.
- Research line identifier.
- Repository name.
- Repository URL or canonical repository identifier.
- Repository commit SHA.
- Git branch or reference.
- Experiment revision.
- Execution date and time in UTC.
- Execution operator or automation identity.
- Associated methodology revision.
- Applicable ISA version.
- Applicable architecture baseline.
- Applicable PDK and library revisions.

A modified experiment must receive a new revision identifier.

Previous experiment records must remain available for historical comparison.

An experiment must never silently overwrite its previous accepted evidence.

The experiment identity must remain stable across its original execution and independent reproduction attempts.

4.1 Experiment Revision Rules

A new experiment revision is required when a change affects:

- Source code.
- RTL configuration.
- Testbench configuration.
- Constraints.
- PDK or standard-cell library inputs.
- Toolchain versions.
- Execution scripts.
- Measurement procedures.
- Acceptance criteria.
- Comparison methodology.

A revision must identify the exact changes and their technical impact.

A reproduction attempt must reference the original experiment revision being reproduced.

---

5. Repository and Source-Code Integrity

The source-code revision used for an experiment must be recorded before execution.

The record must include:

- Git commit SHA.
- Repository URL or canonical repository identifier.
- Relevant source-code paths.
- Working-tree status.
- Uncommitted modifications, if any.
- Relevant configuration-file revisions.
- Git submodule revisions, when applicable.
- Relevant generated-source identifiers, when applicable.

For experiments using uncommitted changes, the exact modified source files must be preserved and identified.

A commit SHA alone is insufficient when the working tree contains uncommitted modifications.

The experiment must not be classified as fully reproducible if its actual source inputs cannot be reconstructed.

5.1 Repository Separation

The N200 and N300 architectures must remain independently traceable.

The N200 research repository is:

"RafaelBlockchain/AINeuronX-NeuronOS"

N300 AI-CONCURRENT must maintain its own repository, experiment records, source revisions, evidence, and approvals.

A shared methodology reference does not establish shared experimental results.

N200 evidence must not be copied or relabeled as N300 evidence.

---

6. PDK and Standard-Cell Library Version Control

ASAP7 PDK and library information must be recorded for every applicable experiment.

The experiment manifest must identify:

- PDK distribution and revision.
- PDK source or package identifier.
- Standard-cell library name.
- Standard-cell library revision.
- Liberty file versions.
- LEF file versions.
- Technology LEF versions.
- RC extraction model versions.
- Process-corner definitions.
- Voltage and temperature conditions.
- Relevant timing and power model configurations.

Where applicable, record the exact paths and SHA-256 hashes of the files used.

Different PDK or library revisions must not be treated as equivalent without an explicit compatibility assessment.

If a library or PDK update changes the experiment inputs, the resulting execution must be recorded as a new experiment revision or a new experiment.

6.1 PDK Integrity

The reproduction process must verify that the original PDK and library inputs are available and identifiable.

If an original PDK or library revision cannot be retrieved, the reproduction report must identify the missing dependency.

A substitute library or model must not be silently treated as identical to the original.

Any substitute must be documented as a deviation and evaluated separately.

---

7. Toolchain and Dependency Pinning

All tools used in an experiment must be identified by exact version whenever that information is available.

The record must include applicable versions of:

- RTL simulators.
- Logic synthesis tools.
- Static timing analysis tools.
- Physical implementation tools.
- Parasitic extraction tools.
- Physical verification tools.
- Programming languages and runtimes.
- Build systems.
- Python packages.
- Shell utilities.
- Automation dependencies.

For containerized environments, record:

- Container image name.
- Immutable image digest.
- Container runtime version.
- Relevant execution options.

For locally installed tools, record:

- Tool name.
- Exact version or build identifier.
- Installation source when available.
- Relevant configuration.

Version ranges such as "latest" must not be used as the sole toolchain identification.

If a tool does not expose a version identifier, record the available build information and explain the limitation.

7.1 Toolchain Integrity

A reproduction attempt must use the original toolchain whenever technically possible.

If the original toolchain is unavailable, the reproduction report must identify:

- The unavailable original tool.
- The substitute tool or version.
- The reason for substitution.
- The expected impact on the result.
- The comparison limitations.

A result generated using a different toolchain must not be represented as an exact reproduction without an explicit technical justification.

---

8. Execution Environment

The execution environment must be documented sufficiently to identify conditions that could affect the result.

Record, where applicable:

- Operating system and version.
- Kernel version.
- CPU architecture.
- Processor model.
- Available system memory.
- Available disk space.
- Container or virtual-machine configuration.
- Relevant environment variables.
- Locale and timezone.
- Parallel execution settings.
- Resource limits.
- Filesystem characteristics when relevant.

Hardware differences must be recorded when they can affect runtime, numerical behavior, tool determinism, or resource availability.

Execution-environment details must not be inferred after the experiment.

They must be captured during the actual execution.

8.1 Environment Equivalence

The reproduction environment must be compared with the original environment.

Differences must be classified as:

- Equivalent.
- Compatible with documented limitations.
- Non-equivalent.
- Not verifiable.

The classification must be supported by recorded information.

An environment difference that may affect the result must be documented and evaluated.

---

9. Input and Output Manifests

Every experiment must maintain an input and output manifest.

9.1 Input Manifest

The input manifest must identify all files and configurations required to execute the experiment.

Examples include:

- RTL source files.
- Testbenches.
- Constraints.
- Synthesis scripts.
- Timing libraries.
- Physical-design libraries.
- PDK configuration files.
- Floorplanning constraints.
- Technology files.
- Parameter definitions.
- Benchmark datasets.
- Automation scripts.

Each file entry should contain:

- Relative path.
- File name.
- File size.
- SHA-256 checksum.
- File role.
- Revision or origin.

9.2 Output Manifest

The output manifest must identify all relevant generated artifacts.

Examples include:

- Synthesis reports.
- Timing reports.
- Area reports.
- Power reports.
- Energy reports.
- Placement reports.
- Routing reports.
- Parasitic extraction reports.
- DRC reports.
- LVS reports.
- Simulation logs.
- Benchmark results.
- Generated netlists.
- Configuration snapshots.

Generated outputs must not be confused with original inputs.

Both manifests must be retained with the experiment evidence.

9.3 Manifest Completeness

The manifest must identify all inputs necessary to reconstruct the experiment.

An incomplete manifest must be documented.

An experiment must not receive a fully reproducible classification if missing inputs prevent reconstruction.

---

10. Cryptographic Integrity

SHA-256 must be used as the default file-integrity hashing algorithm.

Each important input and output artifact must have a recorded checksum.

The checksum manifest must allow an independent reviewer to verify that a file has not changed since the original evidence was recorded.

Example:

File: synthesis/report/area.rpt
Algorithm: SHA-256
Checksum: <recorded_sha256_value>

The example above describes the required record format; the actual checksum must be calculated from the real file.

Checksums must never be fabricated or copied from unrelated experiment revisions.

When an artifact changes, its checksum must be recalculated and the change documented.

10.1 Checksum Verification

The reproduction process must calculate checksums from the actual retrieved files.

The comparison must identify:

- Matching checksums.
- Different checksums.
- Missing files.
- Files that could not be verified.

A checksum mismatch must be investigated.

A mismatch must not be silently accepted as an identical input.

---

11. Configuration and Constraint Preservation

All configurations that can influence experimental results must be preserved.

These include:

- Clock definitions.
- Clock uncertainty.
- Input and output delays.
- Timing exceptions.
- False paths.
- Multicycle paths.
- Operating conditions.
- Process corners.
- Voltage settings.
- Temperature settings.
- Synthesis options.
- Optimization settings.
- Placement density.
- Floorplan dimensions.
- Routing options.
- Parasitic extraction settings.
- Power-analysis assumptions.

The exact configuration used by the tool must be retained.

A description of the intended configuration is not a substitute for the actual configuration file.

Changes to constraints must produce identifiable experiment revisions.

11.1 Configuration Comparison

Original and reproduction configurations must be compared.

Differences must be recorded with:

- Configuration file.
- Parameter or setting.
- Original value.
- Reproduction value.
- Reason for the difference.
- Expected technical impact.

A reproduction must not be classified as fully equivalent when relevant configuration differences remain unexplained.

---

12. Random Seeds and Deterministic Execution

Experiments involving randomization, randomized algorithms, or nondeterministic execution must record all controllable random seeds.

Record:

- Random seed values.
- Seed configuration files.
- Tool-specific randomization settings.
- Parallelism settings when relevant.
- Any known sources of nondeterminism.

When a tool provides deterministic execution modes, they should be enabled when technically appropriate.

However, deterministic execution must not be assumed merely because the same command is executed twice.

If a tool produces different results across identical executions, the variation must be documented and evaluated.

12.1 Nondeterministic Results

When exact output equality is not expected, the experiment must define the comparison methodology before execution.

The methodology must identify:

- Expected sources of variation.
- Relevant output metrics.
- Permitted comparison criteria.
- Statistical or structural comparison methods, when applicable.
- Conditions that invalidate the comparison.

A result must not be classified as reproducible merely because its differences are considered small after execution.

---

13. Command-Line and Script Capture

The exact commands used to execute an experiment must be preserved.

This includes:

- Shell commands.
- Tool invocation parameters.
- Script entry points.
- Build commands.
- Environment setup commands.
- Configuration arguments.
- Input and output locations.
- Relevant execution options.

Automation scripts must be stored under version control whenever practical.

Execution logs must include the actual commands or provide an unambiguous reference to the scripts and parameters used.

Manually summarized commands are insufficient when the actual execution command can be captured.

13.1 Script Integrity

Scripts used during the original execution must be identifiable by repository revision or checksum.

A modified script must be associated with a new experiment revision.

A reproduction attempt must not silently replace the original script with a modified implementation.

---

14. Logs and Original Evidence

Original execution logs must be preserved.

Logs should include:

- Execution start and completion times.
- Tool identification.
- Configuration identification.
- Commands or script references.
- Warnings.
- Errors.
- Exit codes.
- Relevant resource failures.
- Generated artifact locations.

Where tools generate separate reports, the original reports must be retained.

A manually edited summary must never replace the original tool-generated report.

If logs are incomplete, corrupted, or unavailable, the limitation must be recorded in the experiment report.

14.1 Evidence Authenticity

Original evidence must remain distinguishable from:

- Reproduction evidence.
- Manually generated summaries.
- Post-processed reports.
- Derived calculations.
- Engineering interpretations.

Any transformation or post-processing applied to an original report must be documented.

The original report must remain preserved.

---
15. Artifact Retention and Storage

15.1 Purpose

All artifacts generated during an ASAP7 experiment must be retained according to a defined storage and retention policy.

Artifact retention must support:

- Independent experiment reproduction.
- Technical audit and verification.
- Historical comparison.
- Regression analysis.
- Traceability between source code, configuration, tools, libraries, and results.
- Long-term preservation of validated engineering evidence.

An experiment must not be classified as reproducible if its required artifacts are missing or cannot be accessed.

15.2 Required Artifacts

Each experiment must preserve, as applicable:

1. Source RTL and related source files.
2. Experiment configuration files.
3. Tool versions and execution environment information.
4. PDK and standard-cell library references.
5. Library and configuration checksums.
6. Synthesis scripts and configuration.
7. Timing constraints and clock definitions.
8. Physical-design scripts and configuration.
9. Parasitic extraction configuration and outputs.
10. Simulation and verification logs.
11. Synthesis reports.
12. Static Timing Analysis (STA) reports.
13. Power analysis reports.
14. Physical verification reports.
15. PPA measurement outputs.
16. Machine-readable experiment summaries.
17. Reproduction instructions.
18. Failure logs and diagnostic evidence.

Only artifacts applicable to the experiment need to be generated. Missing artifacts must be explicitly classified rather than silently omitted.

15.3 Artifact Integrity

Every retained artifact must preserve its original content and be traceable to its originating experiment.

Where applicable, use SHA-256 checksums to verify artifact integrity.

The experiment manifest must identify:

- Artifact filename.
- Relative repository path or storage location.
- Artifact type.
- Generation date.
- Associated experiment identifier.
- SHA-256 checksum.
- Relevant tool or process that generated it.

A checksum mismatch invalidates the integrity verification until the discrepancy is investigated and resolved.

15.4 Storage Organization

Artifacts must follow a consistent directory structure.

Recommended structure:

research/
└── asap7/
    ├── experiments/
    │   └── N200-XX/
    │       ├── config/
    │       ├── manifests/
    │       ├── scripts/
    │       ├── logs/
    │       ├── reports/
    │       ├── results/
    │       └── reproduction/
    └── archives/

The actual experiment identifier must replace "N200-XX".

The directory structure may be adapted to the repository implementation, provided that traceability, completeness, and reproducibility are preserved.

15.5 Retention Policy

Experiment artifacts must be retained for the lifetime of the N200 ASAP7 research program and its subsequent formal audit.

Validated results and their supporting evidence must not be deleted or overwritten without an auditable reason.

When an experiment is superseded, its previous artifacts must remain identifiable and accessible for historical comparison.

If storage limitations require external archival, the repository must preserve:

- Archive location.
- Archive identifier.
- Artifact manifest.
- Checksums.
- Access instructions.
- Retention status.

An external archive must not become an undocumented dependency.

---

16. Experiment Comparison and Regression Analysis

16.1 Purpose

Experiment comparison establishes whether changes in RTL, configuration, synthesis, physical implementation, or tool settings produce measurable engineering differences.

Regression analysis identifies unexpected degradation and verifies whether improvements are supported by reproducible evidence.

16.2 Baseline Definition

Each experiment must identify its comparison baseline.

A baseline must specify:

- Experiment identifier.
- Source revision.
- Configuration revision.
- PDK and library revision.
- Toolchain versions.
- Timing constraints.
- Measurement stage.
- Relevant environmental parameters.

Comparisons between experiments with incompatible configurations must be identified as non-equivalent.

16.3 Comparison Requirements

Where applicable, compare:

- Cell area.
- Sequential cell area.
- Combinational cell area.
- Critical path delay.
- Maximum operating frequency.
- Setup timing slack.
- Hold timing slack.
- Dynamic power.
- Leakage power.
- Clock power.
- SRAM power.
- Energy per operation.
- Signal-metal area.
- Buffer count.
- Cell count.
- Routing congestion.
- DRC and LVS results.

Only metrics with compatible definitions, units, measurement stages, and configurations may be compared directly.

16.4 Regression Classification

Each comparison must classify the observed result as one of the following:

- IMPROVED: a verified improvement relative to the baseline.
- REGRESSED: a verified degradation relative to the baseline.
- UNCHANGED: no significant difference within the applicable measurement tolerance.
- INCONCLUSIVE: available evidence is insufficient for a reliable conclusion.
- NOT_COMPARABLE: experiment configurations or measurement conditions are incompatible.

A regression classification must identify the affected metric and provide supporting evidence.

16.5 Regression Thresholds

Thresholds must be defined before evaluating an experiment whenever quantitative regression limits are required.

Thresholds must not be retroactively changed to make an unfavorable result appear acceptable.

Any change to a threshold must be documented with:

- Previous threshold.
- New threshold.
- Technical justification.
- Applicable experiment scope.
- Approval reference.

16.6 Historical Traceability

Regression reports must preserve references to both the baseline and the evaluated experiment.

A regression report must not replace the original experiment results.

Historical results must remain available to support independent review and future architectural decisions.

---

17. Experiment Reporting

17.1 Reporting Objectives

Every executed experiment must produce a structured report that describes what was tested, how it was tested, what evidence was generated, and what conclusions can be supported.

Reports must distinguish measured results from calculated values, estimates, and unavailable data.

17.2 Mandatory Report Information

Each report must contain:

1. Experiment identifier.
2. Experiment title.
3. ASAP7 research line.
4. Experiment objective.
5. Source revision.
6. Configuration revision.
7. PDK and library identification.
8. Toolchain versions.
9. Execution environment.
10. Execution date.
11. Measurement stage.
12. Applied timing constraints.
13. Generated artifacts.
14. Artifact integrity information.
15. Measured metrics.
16. Calculated metrics.
17. Estimated metrics.
18. Unavailable metrics.
19. Engineering validation evidence.
20. Reproducibility evidence.
21. Known limitations.
22. Final classifications.

17.3 Measurement Provenance

Every reported metric must identify its provenance.

The report must state whether a metric is:

- MEASURED: obtained directly from a documented tool or measurement process.
- CALCULATED: derived mathematically from documented input values.
- ESTIMATED: inferred using an explicitly documented estimation method.
- NOT_MEASURED: not measured during the experiment.
- NOT_AVAILABLE: the required information or capability was unavailable.
- NOT_APPLICABLE: the metric does not apply to the experiment.

A calculated or estimated value must never be presented as a direct measurement.

17.4 Reporting Unsupported Results

Reports must not contain fabricated or assumed experimental results.

When a metric has not been measured, the report must state its availability classification and explain the reason when relevant.

A missing result must not be interpreted as a successful validation.

17.5 Report Approval

An experiment report may be considered technically approved only after its supporting evidence has been reviewed.

Report approval must not automatically approve the entire ASAP7 research line or the N200 architecture.

Program-level approval requires the formal closure procedure defined in the experiment protocol.

---

18. Experiment Status and Result Classification

18.1 Purpose

The ASAP7 research program must maintain independent classifications for execution progress, engineering validation, reproducibility, and individual metric availability.

These classifications represent different properties and must never be merged into a single status.

18.2 Execution Status

Execution Status identifies the lifecycle stage of an experiment.

Allowed values:

- PLANNED
- READY
- IN_PROGRESS
- COMPLETED

Definitions:

- PLANNED: experiment scope and objective are defined, but execution prerequisites are not yet satisfied.
- READY: prerequisites and required configurations are available for execution.
- IN_PROGRESS: experiment execution has started but is not yet complete.
- COMPLETED: the defined execution procedure has finished and the required execution artifacts have been generated or explicitly classified.

COMPLETED does not imply successful engineering validation.

18.3 Engineering Validation Result

Engineering Validation Result identifies the outcome of the applicable technical verification.

Allowed values:

- NOT_EVALUATED
- PASS
- FAIL
- BLOCKED
- NOT_APPLICABLE

Definitions:

- NOT_EVALUATED: engineering validation has not yet been performed.
- PASS: the applicable engineering acceptance criteria have been satisfied with supporting evidence.
- FAIL: one or more applicable engineering acceptance criteria have not been satisfied.
- BLOCKED: validation cannot proceed because a required dependency, input, tool, or prerequisite is unavailable.
- NOT_APPLICABLE: engineering validation does not apply to the experiment.

A PASS result requires documented acceptance criteria and supporting evidence.

18.4 Reproducibility Classification

Reproducibility Classification identifies whether an experiment can be independently reproduced.

Allowed values:

- REPRODUCIBLE
- PARTIALLY_REPRODUCIBLE
- NOT_REPRODUCIBLE
- NOT_TESTED

Definitions:

- REPRODUCIBLE: the experiment has been independently reproduced under the documented conditions with results within applicable tolerances.
- PARTIALLY_REPRODUCIBLE: only part of the experiment or its results could be independently reproduced.
- NOT_REPRODUCIBLE: an independent reproduction attempt failed to reproduce the documented experiment.
- NOT_TESTED: independent reproduction has not been attempted.

A REPRODUCIBLE classification requires documented reproduction evidence.

18.5 Individual Metric Availability

Each reported metric must have its own availability classification.

Allowed values:

- MEASURED
- CALCULATED
- ESTIMATED
- NOT_MEASURED
- NOT_AVAILABLE
- NOT_APPLICABLE

Metric availability must be evaluated independently from execution status, engineering validation result, and reproducibility classification.

For example, an experiment may be COMPLETED while some metrics remain NOT_MEASURED.

Likewise, an experiment may have an Engineering Validation Result of PASS while a metric unrelated to its acceptance criteria remains NOT_AVAILABLE.

18.6 Independent Classification Requirements

The experiment summary must report the following separately:

1. Execution Status.
2. Engineering Validation Result.
3. Reproducibility Classification.
4. Individual Metric Availability.

No classification may be inferred automatically from another classification.

Examples:

- COMPLETED does not imply PASS.
- PASS does not imply REPRODUCIBLE.
- REPRODUCIBLE does not imply PASS.
- NOT_TESTED does not imply NOT_REPRODUCIBLE.
- NOT_MEASURED does not imply FAIL.
- NOT_APPLICABLE must not be used to conceal missing measurements.

18.7 Status History

Changes to experiment classifications must be traceable.

The experiment record must preserve:

- Previous classification.
- New classification.
- Date of change.
- Responsible reviewer or process.
- Supporting evidence.
- Reason for the change.

A classification must never be changed solely to improve the apparent status of the research program.

---

19. Limitations and Interpretation of ASAP7 Results

19.1 Predictive Technology Limitations

ASAP7 is a predictive academic FinFET process-design kit.

Its results must be interpreted as technology-model-based research outputs, not as proof of commercial silicon manufacturing capability.

19.2 Physical Implementation Limitations

Results depend on the available predictive libraries, technology models, design rules, extraction models, tool capabilities, and implementation assumptions.

Differences between the research environment and a real manufacturing process may affect:

- Cell characteristics.
- Timing.
- Power consumption.
- Interconnect parasitics.
- Physical density.
- Routing behavior.
- Manufacturing variability.
- Yield.
- Thermal behavior.

19.3 Frequency Interpretation

The official N200 reference frequency remains 75 MHz.

Experimental evaluations at 100, 150, 200, 250, and 300 MHz are research targets only.

They must not be interpreted as guaranteed operating frequencies.

Any proposed change to the official frequency requires separate technical evaluation and formal approval.

19.4 Manufacturing and Commercial Claims

ASAP7 research results alone do not establish:

- Commercial manufacturability.
- Production yield.
- Tape-out readiness.
- Packaging feasibility.
- Commercial power specifications.
- Commercial thermal specifications.
- Guaranteed silicon performance.
- Commercial availability of an N200 physical chip.

All external technical and commercial communications must respect these limitations.

---

20. Independent Review and Audit

20.1 Audit Objectives

Independent review must verify that experiment results are supported by traceable evidence and that the documented methodology has been followed.

The audit must evaluate both technical correctness and research-process integrity.

20.2 Audit Scope

An audit may include:

- Source revision verification.
- Configuration verification.
- PDK and library identification.
- Toolchain verification.
- Script inspection.
- Manifest inspection.
- Checksum validation.
- Log inspection.
- Report inspection.
- Metric provenance verification.
- Timing constraint verification.
- Reproducibility assessment.
- Engineering acceptance criteria.
- Classification consistency.

20.3 Audit Findings

Audit findings must be classified as:

- PASS: requirement satisfied with supporting evidence.
- FAIL: requirement not satisfied.
- BLOCKED: audit cannot proceed because required evidence or dependencies are unavailable.
- NOT_APPLICABLE: requirement does not apply to the audited scope.

Every FAIL or BLOCKED finding must include a description and supporting evidence.

20.4 Corrective Actions

Identified issues must be documented and resolved through traceable corrective actions.

Corrective actions must identify:

- Finding identifier.
- Description.
- Root cause, when established.
- Required correction.
- Responsible party or process.
- Supporting evidence.
- Verification outcome.

A corrected artifact must undergo verification before the associated finding is closed.

20.5 Audit Independence

Where practical, independent reviewers must verify results without relying exclusively on the original experiment operator's conclusions.

The review must use retained artifacts and documented reproduction procedures.

An audit must not be considered successful merely because the experiment completed without reporting execution errors.

---

21. Experiment Record Template

Every experiment must maintain a structured record containing the information required to identify, execute, evaluate, reproduce, and audit it.

The following template defines the minimum record structure.

experiment:
  id: "N200-XX"
  title: ""
  research_line: ""
  architecture: "N200 AI-NATIVE"
  technology: "ASAP7"
  isa_version: "N200 ISA v2.0.0"

  source:
    repository: "RafaelBlockchain/AINeuronX-NeuronOS"
    branch: "main"
    commit: ""
    source_revision: ""

  configuration:
    configuration_revision: ""
    pdk_revision: ""
    library_revision: ""
    toolchain_versions: {}

  execution:
    execution_date: ""
    environment: ""
    commands: []
    random_seeds: []

  timing:
    official_reference_frequency_mhz: 75
    experimental_frequency_targets_mhz:
      - 100
      - 150
      - 200
      - 250
      - 300

  artifacts:
    manifest: ""
    checksums: {}
    logs: []
    reports: []
    results: []
    reproduction_instructions: ""

  classifications:
    execution_status: "PLANNED"
    engineering_validation_result: "NOT_EVALUATED"
    reproducibility_classification: "NOT_TESTED"

  metric_availability:
    cell_area: "NOT_MEASURED"
    critical_path_delay: "NOT_MEASURED"
    maximum_frequency: "NOT_MEASURED"
    dynamic_power: "NOT_MEASURED"
    leakage_power: "NOT_MEASURED"
    clock_power: "NOT_MEASURED"
    energy_per_operation: "NOT_MEASURED"
    routing_congestion: "NOT_MEASURED"

  validation:
    acceptance_criteria: []
    evidence: []
    findings: []

  reproducibility:
    independent_attempted: false
    independent_environment: ""
    comparison_tolerances: {}
    reproduction_evidence: []

  review:
    reviewer: ""
    review_date: ""
    audit_findings: []
    approval_reference: ""

21.1 Template Classification Requirements

The following fields must remain independent:

A. Execution Status

Identifies whether the experiment is planned, ready, in progress, or completed.

B. Engineering Validation Result

Identifies whether the applicable engineering acceptance criteria have been satisfied.

C. Reproducibility Classification

Identifies whether the experiment has been independently reproduced.

D. Individual Metric Availability

Identifies the evidence status of each reported metric.

These four dimensions must not be merged, inferred from one another, or represented by a single global status.

21.2 Template Completion Requirements

The template must be populated using actual experiment information.

Unknown values must remain explicitly empty or receive the appropriate classification.

The template must not contain invented commit identifiers, execution dates, measurements, tool versions, or validation outcomes.

---

22. Classification Validation Rules

22.1 Validation Objective

The experiment record must be checked to ensure that all classifications are valid, internally consistent, and supported by evidence.

22.2 Execution Status Validation

Execution Status must contain exactly one of:

- PLANNED
- READY
- IN_PROGRESS
- COMPLETED

The classification must correspond to the actual experiment lifecycle.

22.3 Engineering Validation Validation

Engineering Validation Result must contain exactly one of:

- NOT_EVALUATED
- PASS
- FAIL
- BLOCKED
- NOT_APPLICABLE

PASS requires documented acceptance criteria and supporting evidence.

22.4 Reproducibility Validation

Reproducibility Classification must contain exactly one of:

- REPRODUCIBLE
- PARTIALLY_REPRODUCIBLE
- NOT_REPRODUCIBLE
- NOT_TESTED

REPRODUCIBLE requires a documented independent reproduction attempt and results within the defined tolerances.

22.5 Metric Availability Validation

Each metric must contain exactly one of:

- MEASURED
- CALCULATED
- ESTIMATED
- NOT_MEASURED
- NOT_AVAILABLE
- NOT_APPLICABLE

The availability classification must correspond to the actual evidence and measurement process.

22.6 Cross-Classification Validation

The validation process must verify that:

- Execution Status does not determine Engineering Validation Result.
- Engineering Validation Result does not determine Reproducibility Classification.
- Reproducibility Classification does not determine Engineering Validation Result.
- Metric availability remains independently classified.
- Missing measurements are not silently represented as successful results.
- Unsupported classifications are rejected.

22.7 Classification Audit

Any invalid or unsupported classification must be reported as an audit finding.

The experiment record must be corrected and revalidated before approval.

---

23. Relationship Between Reproducibility and Engineering Correctness

Reproducibility and engineering correctness are independent evaluation dimensions.

An experiment may be reproducible while failing its engineering acceptance criteria.

An experiment may satisfy its engineering acceptance criteria while independent reproduction has not yet been performed.

Therefore:

- Reproducibility does not establish engineering correctness.
- Engineering correctness does not establish reproducibility.
- Execution completion does not establish either property.
- Metric availability does not establish either property.

Final technical conclusions must consider all applicable dimensions independently.

---

24. ASAP7 Research Limitations

All findings produced by this methodology must be interpreted within the capabilities and limitations of the ASAP7 predictive technology environment.

The research program must distinguish:

- Predictive technology results.
- Tool-generated implementation results.
- Calculated engineering metrics.
- Estimated engineering metrics.
- Independently reproduced results.
- Experimentally validated engineering conclusions.

No ASAP7 result alone constitutes proof of commercial silicon performance or manufacturability.

Any future silicon implementation must undergo its own technology-specific design, verification, physical implementation, and manufacturing validation process.

---

25. N200 Program Closure Requirement

The N200 ASAP7 research program must complete all applicable shared and N200-specific research lines before formal closure.

The closure process must verify:

1. Completion of the 12 shared research lines.
2. Completion of the 58 N200-specific research lines.
3. Integrity of all required experiment artifacts.
4. Traceability of source code and configurations.
5. Consistency of PPA measurement methodology.
6. Compliance with reproducibility requirements.
7. Completion of applicable engineering validation.
8. Resolution or explicit documentation of audit findings.
9. Consistency of experiment classifications.
10. Formal review and approval of the complete N200 research program.

The total N200 ASAP7 scope is 70 research lines.

N300 AI-CONCURRENT must not begin its independent ASAP7 research phase until N200 has completed this closure process and received formal approval.

---

26. Final Objective

The objective of this reproducibility methodology is to ensure that every N200 ASAP7 experiment is traceable, auditable, independently reproducible where applicable, and supported by verifiable engineering evidence.

The methodology establishes a consistent framework for preserving experimental integrity, evaluating technical results, comparing implementations, and supporting future architectural decisions.

All experiment records must distinguish execution progress, engineering validation, reproducibility, and individual metric availability.

The N200 ASAP7 research program must be completed and formally approved before the independent N300 AI-CONCURRENT ASAP7 research phase begins.

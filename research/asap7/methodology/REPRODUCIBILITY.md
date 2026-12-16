ASAP7 Experiment Reproducibility

Project: AINeuronX N200 AI-NATIVE
Research Program: ASAP7 Predictive Physical Design
Document: Reproducibility Methodology
Status: Approved Methodology Baseline
Scope: Shared Infrastructure (SH-01 to SH-12) and N200 Experiments (N200-01 to N200-58)

---

1. Purpose

This document establishes the mandatory reproducibility requirements for all experiments conducted within the AINeuronX N200 AI-NATIVE ASAP7 research program.

Every experiment must preserve sufficient technical information and original evidence to allow another engineer to reconstruct its execution environment, inspect its inputs, repeat its procedures, and independently evaluate its results.

Reproducibility is a mandatory requirement for accepting experimental evidence.

A successful tool execution alone does not establish reproducibility.

---

2. Scope

This methodology applies to:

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

Shared methodology may be reused in a later N300 phase, but N300 results must be independently generated and validated.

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

---

4. Experiment Identity and Versioning

Every experiment must have a unique and stable identifier.

The identifier must remain associated with all related configurations, reports, logs, and artifacts.

Each experiment record must identify:

- Experiment ID.
- Experiment name.
- Research category.
- Repository name.
- Repository commit SHA.
- Git branch or reference.
- Experiment revision.
- Execution date and time in UTC.
- Execution operator or automation identity.
- Experiment status.
- Associated methodology revision.

A modified experiment must receive a new revision identifier.

Previous experiment records must remain available for historical comparison.

An experiment must never silently overwrite its previous accepted evidence.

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

For experiments using uncommitted changes, the exact modified source files must be preserved and identified.

A commit SHA alone is insufficient when the working tree contains uncommitted modifications.

The experiment must not be classified as fully reproducible if its actual source inputs cannot be reconstructed.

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

---

15. Artifact Retention and Storage

All accepted experiment evidence must remain available for subsequent review.

The evidence package should contain:

experiment/
├── manifest/
│   ├── experiment_manifest.json
│   ├── input_manifest.json
│   ├── output_manifest.json
│   └── checksums.sha256
├── configuration/
├── scripts/
├── logs/
├── reports/
├── artifacts/
├── reproduction/
└── README.md

The directory structure may be adapted to the experiment, provided that the same information remains traceable.

Large artifacts may be stored outside the Git repository when necessary.

In such cases, the experiment record must identify:

- Storage location or repository reference.
- Artifact name.
- Artifact size.
- SHA-256 checksum.
- Access or retrieval instructions.
- Retention status.

A reference to an artifact that cannot be retrieved is not sufficient evidence for reproducibility.

---

16. Independent Reproduction Procedure

A reproduction attempt must be distinguishable from the original execution.

The reproduction process must:

1. Identify the original experiment and revision.
2. Retrieve the original source-code revision.
3. Verify input checksums.
4. Reconstruct the documented environment.
5. Restore the identified PDK and library revisions.
6. Restore the toolchain and dependencies.
7. Apply the original configuration and constraints.
8. Execute the documented commands.
9. Preserve all new logs and generated artifacts.
10. Calculate checksums for the reproduction outputs.
11. Compare the reproduction results with the original results.
12. Document all differences and limitations.

Whenever practical, reproduction should be performed independently by a different operator or execution environment.

The reproduction report must identify whether it was performed by the original operator or an independent reviewer.

---

17. Result Comparison and Tolerance Policy

Original and reproduced results must be compared using metrics relevant to the experiment.

Examples include:

- Cell area.
- Core area.
- Cell count.
- Critical-path delay.
- Setup slack.
- Hold slack.
- Maximum operating frequency.
- Dynamic power.
- Leakage power.
- Clock power.
- Energy per operation.
- Memory utilization.
- Systolic throughput.
- Routing metrics.
- Parasitic values.
- DRC and LVS outcomes.

17.1 Exact Comparisons

Where exact equality is expected, the reproduced result must match the original result.

Examples include:

- Source revision.
- Input checksums.
- Configuration files.
- Experiment identifiers.
- Fixed deterministic outputs.

17.2 Numerical Comparisons

Numerical tolerances must be defined before execution whenever a metric is expected to vary.

Tolerance definitions must be specific to the experiment and measurement method.

They must identify:

- Metric.
- Reference value.
- Absolute tolerance, if applicable.
- Relative tolerance, if applicable.
- Comparison method.
- Technical justification.

No universal numerical tolerance is imposed by this document.

A tolerance must not be introduced retrospectively merely to make a failed reproduction appear acceptable.

17.3 Structural Comparisons

For generated netlists, layouts, and physical-design artifacts, byte-for-byte equality may not always be technically appropriate.

In those cases, the experiment must define the structural or metric-based comparison method in advance.

---

18. Reproducibility Classification

Every experiment must receive one of the following classifications.

REPRODUCIBLE

The documented environment, inputs, configurations, and procedures were successfully reconstructed.

The reproduced outputs satisfy the predefined comparison criteria.

Required evidence is available and verifiable.

PARTIALLY_REPRODUCIBLE

The main experimental procedure was reconstructed, but one or more documented elements could not be reproduced completely.

The limitations and affected results must be explicitly identified.

NOT_REPRODUCIBLE

The original result could not be reproduced within the documented methodology, or critical evidence required for reconstruction is missing.

The reason must be documented.

NOT_TESTED

No independent or repeat execution has been performed.

This classification must not be presented as evidence of reproducibility.

---

19. Toolchain, PDK, and Source Updates

Changes to the execution environment must be handled through controlled experiment revisions.

19.1 Tool Updates

A new tool version must not silently replace the version used in an accepted experiment.

The new version must be recorded and evaluated through a separate execution.

Results generated using different tool versions must be identified accordingly.

19.2 PDK and Library Updates

A PDK or standard-cell library update requires a new identifiable experiment revision or experiment.

The original results must remain preserved.

Comparisons must identify the exact library and model revisions used.

19.3 RTL and Architecture Updates

Any change to RTL, constraints, architecture-related configuration, or functional behavior must be documented.

A changed RTL revision must not be represented as an identical reproduction of the previous RTL revision.

The approved N200 ISA v2.0.0 and functional architecture must remain unchanged during experiments unless a separate, explicitly approved engineering change authorizes modifications.

19.4 Methodology Updates

Changes to measurement procedures, scripts, acceptance criteria, or comparison methods must be versioned.

Historical results must remain associated with the methodology version under which they were generated.

---

20. Reproducibility Evidence Checklist

Before assigning a final reproducibility classification, verify the following:

- [ ] Experiment ID and revision are recorded.
- [ ] Repository and commit SHA are recorded.
- [ ] Working-tree state is documented.
- [ ] Input manifest is complete.
- [ ] Input checksums are verified.
- [ ] PDK and library versions are recorded.
- [ ] Toolchain versions are recorded.
- [ ] Execution environment is documented.
- [ ] Constraints and configuration files are preserved.
- [ ] Random seeds are recorded where applicable.
- [ ] Execution commands and scripts are preserved.
- [ ] Original logs are retained.
- [ ] Original reports are retained.
- [ ] Output manifest is complete.
- [ ] Output checksums are calculated.
- [ ] Reproduction attempt is documented.
- [ ] Comparison criteria were defined.
- [ ] Differences and deviations are explained.
- [ ] Reproducibility classification is assigned.
- [ ] Reviewer approval is recorded.

A missing mandatory item must be identified as a limitation and must not be silently treated as satisfied.

---

21. Reproduction Report Template

Every independent reproduction attempt must produce a report containing the following information:

Experiment ID:
Experiment Revision:
Experiment Name:

Original Repository Commit:
Reproduction Repository Commit:

Original Execution Date:
Reproduction Execution Date:

Original Toolchain:
Reproduction Toolchain:

Original PDK Revision:
Reproduction PDK Revision:

Original Configuration:
Reproduction Configuration:

Input Checksum Verification:
Output Checksum Verification:

Original Result:
Reproduced Result:

Comparison Method:
Defined Tolerances:
Observed Differences:

Execution Logs:
Generated Reports:
Artifact Locations:

Reproduction Operator:
Independent Reviewer:

Reproducibility Classification:
REPRODUCIBLE /
PARTIALLY_REPRODUCIBLE /
NOT_REPRODUCIBLE /
NOT_TESTED

Limitations:
Deviations:
Technical Conclusions:

Review Status:
Approval Date:

All fields must be populated with actual information before the report is accepted.

Unavailable information must be explicitly identified rather than replaced with assumed values.

---
22. Reproducibility Review and Acceptance
Reproducibility acceptance requires technical review of the complete evidence package.
The reviewer must verify:
The original experiment is uniquely identifiable.
Its inputs and execution conditions are sufficiently documented.
The source and toolchain revisions are traceable.
The original evidence is preserved.
The reproduction procedure is technically valid.
The comparison criteria are appropriate.
All deviations are documented.
The assigned classification is supported by evidence.
An experiment classified as NOT_TESTED cannot be described as independently reproduced.
An experiment classified as PARTIALLY_REPRODUCIBLE cannot be presented as fully reproducible.
Final acceptance must be recorded explicitly.
23. Reproducibility Versus Correctness
Reproducibility and correctness are separate engineering properties.
An experiment can be reproducible while containing an incorrect design, incorrect configuration, or invalid assumption.
Likewise, a technically correct result may be difficult to reproduce if its execution evidence is incomplete.
Therefore:
Reproducibility does not establish functional correctness.
Reproducibility does not establish ISA compliance.
Reproducibility does not establish timing closure.
Reproducibility does not establish physical-design signoff.
Reproducibility does not establish manufacturability.
Reproducibility does not establish commercial silicon performance.
Each property requires its own verification and evidence.
24. ASAP7 Predictive-Model Limitations
All ASAP7 results must be interpreted within the limitations of the predictive research platform.
Reproducibility of an ASAP7 experiment establishes that its modeled procedure and results can be reconstructed under documented conditions.
It does not establish:
Production-foundry process qualification.
Commercial silicon fabrication.
Manufacturing yield.
Real silicon timing.
Real silicon power consumption.
Complete thermal behavior.
Package-level performance.
Production reliability.
Reports must clearly distinguish predictive PDK evidence from measured silicon evidence.
25. N200 Research Closure Requirements
Before the N200 ASAP7 program can receive final approval, reproducibility evidence must be reviewed across all applicable research lines.
The closure review must cover:
SH-01 through SH-12.
N200-01 through N200-58.
Shared infrastructure revisions.
Experiment manifests.
Source and toolchain traceability.
Original reports and logs.
Reproduction attempts.
Reproducibility classifications.
Outstanding limitations.
Final engineering approvals.
Experiments classified as NOT_TESTED must remain explicitly identified.
Unresolved reproducibility failures must not be hidden by aggregate program-level success statements.
N200 research closure must be completed and formally approved before the N300 AI-CONCURRENT ASAP7 research phase begins.
N300 must maintain its own independent experiment records, evidence, and reproducibility approvals.
26. Final Objective
This methodology establishes a rigorous reproducibility framework for the AINeuronX N200 AI-NATIVE ASAP7 research program.
The objective is to ensure that every accepted experimental result can be traced to its exact source, environment, tools, libraries, configurations, commands, and original evidence.
A result is not considered fully reproducible because it was executed successfully once. It must be independently reconstructable, verifiable, and supported by preserved technical evidence.

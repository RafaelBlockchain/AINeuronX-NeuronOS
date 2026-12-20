
# ASAP7 Experiment Reproducibility

**Project:** AINeuronX N200 AI-NATIVE  
**Research Program:** N200 Full-Architecture Redesign and ASAP7 Predictive Physical Design  
**Document:** `research/asap7/methodology/REPRODUCIBILITY.md`  
**Document Version:** 3.0.0  
**Status:** ACTIVE REPRODUCIBILITY METHODOLOGY  
**Architecture Baseline:** N200 AI-NATIVE — Full 512-bit Architecture Redesign  
**ISA Baseline:** N200 ISA v3.0.0 — Proposed Engineering Baseline  
**Technology Research Platform:** ASAP7 Predictive 7nm FinFET PDK, Version 1.7  
**Primary Frequency Objective:** 300 MHz — Design Target, Not Yet Achieved  
**Vector Register Width:** 512 bits  
**Research Scope:** 12 Shared Research Lines + 58 N200-Specific Research Lines  
**Total Research Lines:** 70

**Related Documents:**

- `research/asap7/README.md`
- `research/asap7/methodology/EXPERIMENT_PROTOCOL.md` v3.0.0
- `research/asap7/methodology/PPA_METRICS.md` v3.0.0
- `N200-ASAP7/docs/architecture/N200_ASAP7_MASTER_PLAN.md` v2.0.0
- `Docs/architecture/AINeuronX_GLOBAL_ARCHITECTURE_AND_COMPETITIVENESS_REQUIREMENTS.md`

---

## 1. Purpose

This document establishes the mandatory reproducibility requirements for all experiments conducted within the AINeuronX N200 AI-NATIVE ASAP7 research program.

Every experiment must preserve sufficient technical information and original evidence to allow another engineer to reconstruct its execution environment, inspect its inputs, repeat its procedures, and independently evaluate its results.

Reproducibility is mandatory for accepting experimental evidence.

A successful tool execution alone does not establish reproducibility.

A successful GitHub Actions workflow alone does not establish reproducibility.

A documented architectural target alone does not establish that the target has been achieved.

This methodology defines requirements for:

- Experiment identity and versioning.
- Architecture and ISA revision traceability.
- Repository and source-code integrity.
- RTL, compiler, runtime, and verification input preservation.
- PDK and standard-cell library traceability.
- Toolchain and dependency control.
- Execution-environment preservation.
- Input and output manifests.
- Cryptographic integrity.
- Configuration and timing-constraint preservation.
- Random seed and deterministic execution control.
- Command and script capture.
- Original evidence preservation.
- Independent reproduction.
- Result comparison and tolerance management.
- Reproducibility classification.
- Reproduction review and acceptance.
- Historical evidence preservation.
- Engineering-change traceability.

This document must be applied together with the experiment lifecycle and status requirements defined in `EXPERIMENT_PROTOCOL.md` v3.0.0 and the measurement requirements defined in `PPA_METRICS.md` v3.0.0.

When requirements conflict, the newer approved program-level architecture and methodology baselines take precedence over historical methodology text. Historical experiment records must nevertheless remain unchanged.

## 2. Scope

This methodology applies to the N200 AI-NATIVE ASAP7 research program, including the authorized full-architecture redesign.

The research scope includes:

- All 12 shared ASAP7 research lines.
- All 58 N200-specific research lines.
- Architectural redesign and implementation traceability.
- N200 ISA v3.0.0 engineering specification and conformance.
- Full-width 512-bit vector datapath evaluation.
- Scalar and vector execution.
- Numeric-format and arithmetic evaluation.
- Tensor and systolic-array experiments.
- Register-file and memory-subsystem evaluation.
- Data movement and interconnect evaluation.
- RTL simulation and formal or differential verification.
- Synthesis and logic optimization, when separately authorized.
- Static timing analysis.
- Power and energy estimation.
- Floorplanning, placement, clock-tree synthesis, and routing.
- Parasitic extraction.
- Physical verification.
- Automated PPA evaluation.
- Benchmark and regression infrastructure.
- Runtime, compiler, emulator, and software-stack conformance where relevant to architectural claims.

The active technology research platform is ASAP7 v1.7.

ASAP7 is used as a predictive research platform. Results must not be represented as proof of commercial silicon performance or manufacturability.

### 2.1 Authorized Research Lines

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

The total authorized research-line structure remains 70 lines.

The research-line count does not restrict the number of experiments, revisions, test configurations, or evidence artifacts that may be associated with each line.

### 2.2 N200 Architecture Redesign Scope

The N200 architecture is undergoing a formally authorized engineering redesign to prepare the platform for AI-oriented execution and ASAP7 research.

The redesign may modify:

- Architectural state.
- Instruction-set architecture.
- Instruction encoding.
- Scalar execution behavior.
- Vector execution behavior.
- Tensor execution behavior.
- Memory and register interfaces.
- Datapath organization.
- Execution pipelines.
- Systolic-array organization.
- Data movement and interconnect.
- Control and scheduling logic.
- RTL implementation.
- Compiler and assembler.
- Emulator and reference models.
- Runtime interfaces.
- Verification infrastructure.
- Architecture documentation.

No historical experiment may be silently rewritten to appear as if it used the redesigned architecture.

Every architecture-changing experiment must identify the exact architecture and ISA revision used.

### 2.3 Full 512-bit Functional Requirement

The architectural vector width is 512 bits.

Reproducibility evidence must distinguish between:

1. A 512-bit register declaration.
2. A 512-bit interface.
3. A 512-bit datapath implementation.
4. A 512-bit operation executed correctly.
5. End-to-end 512-bit architectural conformance.

These are different verification claims.

A design must not be described as fully 512-bit capable solely because its vector registers or interfaces are declared as 512 bits.

Evidence must cover all applicable components, including:

- Vector register storage.
- Read and write paths.
- Operand selection.
- Arithmetic and logical datapaths.
- Lane organization.
- Numeric-format handling.
- Mask operations.
- Tail handling.
- Memory load and store paths.
- Data alignment.
- Execution control.
- Result writeback.
- Compiler and runtime representation.
- Reference-model agreement.
- End-to-end verification.

The applicable experiment must record the exact width, lane configuration, operation, data type, mask configuration, and verification method.

### 2.4 Frequency Objective

The N200 research program uses 300 MHz as its primary frequency design objective.

The nominal clock period corresponding to this objective is:

`3.333333 ns`

The 300 MHz value is a target for engineering evaluation, not an achieved or guaranteed operating frequency.

Frequency claims must identify the measurement stage and supporting evidence.

A target clock constraint does not establish that the design meets timing.

A synthesis estimate does not establish post-route timing closure.

A result at one process, voltage, and temperature condition does not establish performance across all required corners.

The reproducibility record must distinguish:

- Target frequency.
- Applied clock constraint.
- Synthesis-estimated timing.
- Post-placement timing.
- Post-CTS timing.
- Post-route timing.
- Final timing acceptance.

No experiment may report 300 MHz as achieved without the corresponding evidence required by the applicable PPA and timing-acceptance methodology.

### 2.5 Historical Baselines

The following items are historical references:

- N200 ISA v2.0.0.
- Earlier ICS55 V2 implementation and verification records.
- Earlier 75 MHz reference-frequency documentation.
- Previously accepted simulation and conformance reports.
- Historical source revisions, workflows, commits, and experiment artifacts.

These records must remain traceable and must not be silently altered.

The current redesign does not require historical ICS55 V2 evidence to be deleted, rewritten, or relabeled.

ICS55 V2 is not the active implementation priority for the current ASAP7 redesign program.

Historical ICS55 results must not be used as evidence that the redesigned N200 implementation meets its new 512-bit or 300 MHz objectives.

### 2.6 Synthesis Authorization Boundary

This methodology does not grant synthesis or physical-design execution authorization.

The existence of reproducibility procedures, complete manifests, available libraries, or successful acquisition audits does not authorize synthesis.

Before synthesis is initiated, the program must separately establish and document:

- PDK provenance and integrity.
- Applicable license and usage conditions.
- Standard-cell library availability.
- Timing-library integrity.
- Physical-library integrity.
- Technology-file compatibility.
- Toolchain availability and compatibility.
- RTL input qualification.
- Constraint qualification.
- Reproducible execution configuration.
- Required approval for the synthesis stage.

The current program authorization state remains:

`SYNTHESIS AUTHORIZATION: NOT APPROVED`

This status may change only through an explicit, traceable authorization decision.

## 3. Reproducibility Principles

Every experiment must follow these principles:

1. **Traceability:** Every result must be linked to an identifiable experiment, revision, and research line.
2. **Input integrity:** All relevant input files must be identifiable and verifiable.
3. **Environment integrity:** Tool versions, libraries, dependencies, and execution conditions must be recorded.
4. **Command transparency:** Execution commands and relevant parameters must be preserved.
5. **Evidence preservation:** Original reports, logs, and generated artifacts must be retained.
6. **Repeatability:** The experiment must be executable again using its documented configuration.
7. **Independent verification:** Reproduction attempts must be distinguishable from the original execution.
8. **Controlled comparison:** Differences between executions must be evaluated using predefined criteria.
9. **Change accountability:** Any change to inputs, tools, libraries, architecture, or methodology must be documented.
10. **No unsupported conclusions:** Missing evidence must not be replaced with assumptions.
11. **Stage transparency:** Results from different implementation stages must not be treated as equivalent.
12. **Architecture transparency:** Declared architectural capabilities must not be confused with verified implementation capabilities.
13. **Historical preservation:** Previously generated evidence must remain identifiable and unmodified.
14. **Authorization separation:** Reproducibility does not grant permission to execute a restricted engineering stage.
15. **Claim discipline:** Every technical claim must be limited to what the recorded evidence actually demonstrates.

A reproducibility classification must be supported by actual evidence.

A successful original execution is not sufficient to establish independent reproducibility.

An experiment must not be classified as reproducible solely because its source code remains available.

An experiment must not be classified as reproducible solely because its workflow completed successfully.

A result must be independently reconstructable within the limits and deviations documented by this methodology.

## 4. Experiment Identity and Versioning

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
- Applicable architecture revision.
- Applicable ISA version.
- Applicable RTL revision.
- Applicable compiler or runtime revision, when relevant.
- Applicable PDK and library revisions.
- Applicable toolchain revision.
- Measurement stage.
- Authorization reference, when the experiment requires one.

A modified experiment must receive a new revision identifier.

Previous experiment records must remain available for historical comparison.

An experiment must never silently overwrite its previous accepted evidence.

The experiment identity must remain stable across its original execution and independent reproduction attempts.

### 4.1 Experiment Revision Rules

A new experiment revision is required when a change affects:

- Source code.
- RTL configuration.
- Architectural behavior.
- ISA specification or encoding.
- Testbench configuration.
- Reference models.
- Compiler or assembler behavior.
- Runtime behavior relevant to the experiment.
- Constraints.
- PDK or standard-cell library inputs.
- Toolchain versions.
- Execution scripts.
- Measurement procedures.
- Acceptance criteria.
- Comparison methodology.
- Random seeds where they affect the experiment.
- Physical implementation configuration.

A revision must identify the exact changes and their technical impact.

A reproduction attempt must reference the original experiment revision being reproduced.

A change introduced specifically to correct a failed experiment must not be hidden inside the original revision.

### 4.2 Architecture and ISA Identification

Every experiment involving N200 architectural behavior must record:

- Architecture identifier.
- Architecture document revision.
- ISA version.
- ISA specification commit or file revision.
- RTL implementation revision.
- Relevant microarchitecture configuration.
- Vector width.
- Register configuration.
- Supported numeric formats.
- Lane configuration.
- Mask and tail behavior.
- Relevant memory behavior.
- Applicable execution configuration.

For experiments using the redesigned architecture, the proposed engineering baseline is:

`N200 ISA v3.0.0`

This identifier is a proposed engineering baseline until the specification, implementation, and conformance evidence have completed their required review and approval.

An experiment using N200 ISA v2.0.0 must identify it explicitly as a historical or compatibility baseline.

The two ISA versions must never be treated as interchangeable.

### 4.3 Experiment Identity Integrity

Experiment identifiers must not be reused for unrelated objectives.

A new experiment must receive a new identifier when its purpose, research line, or fundamental configuration changes sufficiently that comparison with the original experiment would be misleading.

The experiment registry must preserve relationships between:

- Original experiment.
- Revised experiment.
- Follow-up experiment.
- Independent reproduction.
- Regression experiment.
- Corrective experiment.

These relationships must be explicit and machine-readable whenever the repository infrastructure supports it.


## 5. Repository and Source-Code Integrity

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
- Workflow file revision, when execution uses GitHub Actions.
- Workflow run identifier and job identifiers, when available.
- Artifact identifiers and download references, when available.

For experiments using uncommitted changes, the exact modified source files must be preserved and identified.

A commit SHA alone is insufficient when the working tree contains uncommitted modifications.

The experiment must not be classified as fully reproducible if its actual source inputs cannot be reconstructed.

### 5.1 Repository Separation

The N200 research repository is:

`RafaelBlockchain/AINeuronX-NeuronOS`

N300 SINGULARITY must maintain its own repository, experiment records, source revisions, evidence, and approvals.

A shared methodology reference does not establish shared experimental results.

N200 evidence must not be copied or relabeled as N300 evidence.

### 5.2 Source Integrity for the Full N200 Stack

When an experiment evaluates end-to-end architectural behavior, the source manifest must include every relevant layer.

Depending on experiment scope, this may include:

- ISA specification.
- RTL modules.
- Package and parameter files.
- Testbenches.
- Assertions.
- Formal properties.
- Reference models.
- Emulator.
- Compiler.
- Assembler.
- Runtime.
- Memory models.
- Verification scripts.
- Benchmark workloads.
- CI workflows.
- Build and configuration scripts.

A partial source manifest must explicitly identify which layers are excluded and why.

### 5.3 GitHub Actions Evidence

When GitHub Actions is used as the execution environment, preserve:

- Repository and commit SHA.
- Workflow filename and revision.
- Workflow run ID.
- Job ID.
- Runner operating-system information.
- Action versions.
- Runtime versions.
- Environment variables relevant to execution.
- Exact commands executed.
- Exit status.
- Workflow logs.
- Generated artifacts.
- Artifact checksums.
- Run URL.

A green workflow is evidence that the configured workflow completed successfully.

It is not, by itself, proof of architectural correctness, physical-design validity, timing closure, or independent reproducibility.

The workflow must execute the actual verification or measurement procedure required by the experiment.

### 5.4 Source and Artifact Immutability

Accepted experiment evidence must remain immutable.

Corrections must generate a new artifact or experiment revision.

A corrected report must retain a reference to the original report and explain the correction.

A new source revision must not retroactively change the source identity of an earlier experiment.

---

## 6. PDK and Standard-Cell Library Version Control

ASAP7 PDK and library information must be recorded for every applicable experiment.

The experiment manifest must identify:

- PDK distribution and revision.
- PDK source repository or package identifier.
- Upstream commit.
- Standard-cell library name.
- Standard-cell library revision.
- Liberty file versions.
- LEF file versions.
- Technology LEF versions.
- RC extraction model versions.
- Process-corner definitions.
- Voltage and temperature conditions.
- Relevant timing and power model configurations.
- Relevant physical-design technology files.
- Applicable SRAM or memory macro resources.
- Any modifications or local patches.

Where applicable, record the exact paths and SHA-256 hashes of the files used.

Different PDK or library revisions must not be treated as equivalent without an explicit compatibility assessment.

If a library or PDK update changes experiment inputs, the resulting execution must be recorded as a new experiment revision or a new experiment.

### 6.1 N200 ASAP7 Provenance Baseline

The current research provenance reference is:

- Upstream repository: `https://github.com/The-OpenROAD-Project/asap7`
- PDK release: ASAP7 v1.7
- Pinned upstream commit: `d24f8b857ff74cf5b21ab18a7e1b11a3954c449b`

Recorded submodule revisions:

- `asap7_pdk_r1p7`: `58d72c9d291e186a77468586ab0c43d8a21eda6a`
- `asap7_sram_0p0`: `522eeccbccefcd66e61893fa1059df24d95e9f86`
- `asap7sc6t_26`: `390b49923f5e9acb4f0a945c2590c5627c89bcdb`
- `asap7sc7p5t_27`: `adb6d0d354e76e46a782ad06498f1977257d5742`
- `asap7sc7p5t_28`: `f970bd3c3292b79ae4d022a3ec80533534614066`

These values identify the currently documented acquisition baseline.

Every experiment must still record the exact PDK and library files it actually consumed.

The existence of a provenance manifest does not prove that every required library is qualified for a specific synthesis or physical-design flow.

### 6.2 PDK Integrity

The reproduction process must verify that the original PDK and library inputs are available and identifiable.

If an original PDK or library revision cannot be retrieved, the reproduction report must identify the missing dependency.

A substitute library or model must not be silently treated as identical to the original.

Any substitute must be documented as a deviation and evaluated separately.

### 6.3 PDK Qualification and Authorization Separation

PDK acquisition, provenance verification, license review, library qualification, and synthesis authorization are separate activities.

A successful acquisition audit proves only the checks explicitly performed by that audit.

It does not automatically prove:

- Complete timing-library qualification.
- Complete physical-library qualification.
- Tool compatibility.
- Correct corner mapping.
- Valid extraction models.
- Legal authorization for every use.
- Synthesis readiness.
- Physical-design readiness.

The experiment record must preserve the exact qualification evidence and its scope.

No reproducibility classification may be used to bypass the program's synthesis authorization boundary.

---

## 7. Toolchain and Dependency Pinning

All tools used in an experiment must be identified by exact version whenever that information is available.

The record must include applicable versions of:

- RTL simulators.
- Formal verification tools.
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
- Benchmark and analysis tools.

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

Version ranges such as `latest` must not be used as the sole toolchain identification.

If a tool does not expose a version identifier, record the available build information and explain the limitation.

### 7.1 Toolchain Integrity

A reproduction attempt must use the original toolchain whenever technically possible.

If the original toolchain is unavailable, the reproduction report must identify:

- The unavailable original tool.
- The substitute tool or version.
- The reason for substitution.
- The expected impact on the result.
- The comparison limitations.

A result generated using a different toolchain must not be represented as an exact reproduction without an explicit technical justification.

### 7.2 Runtime and Software Toolchain

Experiments involving the N200 compiler, emulator, or runtime must record:

- Compiler version.
- Assembler version.
- Runtime version.
- Emulator version.
- Programming-language compiler version.
- Build flags.
- Target architecture configuration.
- ISA feature configuration.
- Numeric-format configuration.
- Vector-width configuration.
- Dependency lockfiles.
- Test and benchmark versions.

A software-level simulation must not be described as physical RTL validation.

A software reference model and an RTL implementation are independent evidence sources and must be identified separately.

### 7.3 Toolchain Updates

A toolchain update that can affect generated netlists, timing, area, power, simulation behavior, or numerical results requires a new experiment revision.

The record must state whether the change is:

- A maintenance-only update with no expected result impact.
- A compatible update requiring comparison.
- A behavior-changing update.
- An incompatible update requiring a new baseline.

The classification must be justified with evidence.

---

## 8. Execution Environment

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
- Runner type and image revision.
- Network or dependency availability when relevant.

Hardware differences must be recorded when they can affect runtime, numerical behavior, tool determinism, or resource availability.

Execution-environment details must not be inferred after the experiment.

They must be captured during the actual execution.

### 8.1 Environment Equivalence

The reproduction environment must be compared with the original environment.

Differences must be classified as:

- `EQUIVALENT`
- `COMPATIBLE_WITH_LIMITATIONS`
- `NON_EQUIVALENT`
- `NOT_VERIFIABLE`

The classification must be supported by recorded information.

An environment difference that may affect the result must be documented and evaluated.

### 8.2 GitHub-Hosted Execution

For GitHub-hosted execution, preserve the runner label and the actual runner image or environment information exposed by the workflow.

Do not assume that a runner label permanently identifies an immutable machine image.

Where the platform does not expose a stable hardware identifier, record the limitation.

If a workflow is rerun on a different runner image, the reproduction record must identify that difference.

### 8.3 Resource Constraints

Record memory, CPU, disk, and execution-time limits whenever they can affect experiment completion or results.

An experiment terminated because of resource exhaustion must not be classified as a successful reproduction.

Resource-related failures must remain distinguishable from engineering failures.

---

## 9. Input and Output Manifests

Every experiment must maintain an input and output manifest.

### 9.1 Input Manifest

The input manifest must identify all files and configurations required to execute the experiment.

Examples include:

- RTL source files.
- ISA specifications.
- Testbenches.
- Formal properties.
- Reference models.
- Compiler and runtime sources.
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
- Tool configuration files.

Each file entry should contain:

- Relative path.
- File name.
- File size.
- SHA-256 checksum.
- File role.
- Revision or origin.
- Whether it is generated or source-controlled.
- Whether it is mandatory or optional for the experiment.

### 9.2 Output Manifest

The output manifest must identify all relevant generated artifacts.

Examples include:

- Simulation reports.
- Formal verification reports.
- Differential conformance reports.
- Synthesis reports.
- Timing reports.
- Area reports.
- Power reports.
- Energy reports.
- Placement reports.
- Clock-tree reports.
- Routing reports.
- Parasitic extraction reports.
- DRC reports.
- LVS reports.
- Benchmark results.
- Generated netlists.
- Configuration snapshots.
- Machine-readable experiment summaries.
- Reproduction logs.

Generated outputs must not be confused with original inputs.

Both manifests must be retained with the experiment evidence.

### 9.3 Manifest Completeness

The manifest must identify all inputs necessary to reconstruct the experiment.

An incomplete manifest must be documented.

An experiment must not receive a fully reproducible classification if missing inputs prevent reconstruction.

### 9.4 Generated and Derived Artifacts

Generated files must identify:

- Generating tool.
- Tool version.
- Source inputs.
- Configuration inputs.
- Generation command.
- Generation date.
- Output checksum.

Derived metrics must identify their source measurements and calculation procedure.

A derived report must never replace the original tool output.

---

## 10. Cryptographic Integrity

SHA-256 must be used as the default file-integrity hashing algorithm.

Each important input and output artifact must have a recorded checksum.

The checksum manifest must allow an independent reviewer to verify that a file has not changed since the original evidence was recorded.

Example:

```text
File: synthesis/report/area.rpt
Algorithm: SHA-256
Checksum: <actual_sha256_value>
```

The example above describes the required record format; the actual checksum must be calculated from the real file.

Checksums must never be fabricated or copied from unrelated experiment revisions.

When an artifact changes, its checksum must be recalculated and the change documented.

### 10.1 Checksum Verification

The reproduction process must calculate checksums from the actual retrieved files.

The comparison must identify:

- Matching checksums.
- Different checksums.
- Missing files.
- Files that could not be verified.

A checksum mismatch must be investigated.

A mismatch must not be silently accepted as an identical input.

### 10.2 Manifest Integrity

The manifest itself must be versioned and checksummed.

When a manifest is updated, the new version must preserve a traceable relationship to the previous version.

A manifest must not be edited after experiment acceptance without generating a new manifest revision.

### 10.3 Artifact Authenticity

A checksum establishes file identity relative to a recorded digest.

It does not independently prove:

- Correctness of the file.
- Authenticity of the generating process.
- Validity of a measurement.
- Correctness of an engineering conclusion.

Those properties require their own evidence and review.

---

## 11. Configuration and Constraint Preservation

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
- RTL parameters.
- Vector-width parameters.
- Lane configuration.
- Numeric-format configuration.
- Memory and register configuration.
- Systolic-array dimensions.
- Benchmark parameters.

The exact configuration used by the tool must be retained.

A description of the intended configuration is not a substitute for the actual configuration file.

Changes to constraints must produce identifiable experiment revisions.

### 11.1 Configuration Comparison

Original and reproduction configurations must be compared.

Differences must be recorded with:

- Configuration file.
- Parameter or setting.
- Original value.
- Reproduction value.
- Reason for the difference.
- Expected technical impact.
- Approval reference, when required.

A reproduction must not be classified as fully equivalent when relevant configuration differences remain unexplained.

### 11.2 Clock Constraint Integrity

For experiments targeting 300 MHz, the nominal clock period is:

`3.333333 ns`

The experiment must preserve the exact clock constraint and all associated timing assumptions.

The record must identify:

- Clock period.
- Clock waveform.
- Clock uncertainty.
- Clock transition.
- Input delays.
- Output delays.
- Generated clocks.
- Clock groups.
- Timing exceptions.
- Operating corner.
- Analysis mode.

A 3.333333 ns clock constraint is an experiment input, not proof of timing closure.

### 11.3 Configuration of 512-bit Operations

Experiments claiming full-width vector behavior must record:

- Architectural vector width.
- Physical datapath width.
- Number and width of vector registers.
- Element width.
- Lane count.
- Mask width and behavior.
- Tail policy.
- Memory transaction width.
- Alignment rules.
- Operation identifier.
- Input and output test vectors.

Where an operation is internally decomposed into multiple execution cycles, the experiment must record that implementation behavior.

A 512-bit architectural operation does not necessarily require a single-cycle 512-bit physical datapath. Any multi-cycle implementation must nevertheless preserve the specified architectural semantics and must be reported accurately.


## 12. Random Seeds and Deterministic Execution

Experiments involving randomization, randomized algorithms, or nondeterministic execution must record all controllable random seeds.

Record:

- Random seed values.
- Seed configuration files.
- Tool-specific randomization settings.
- Parallelism settings when relevant.
- Any known sources of nondeterminism.
- Relevant simulator or implementation-tool options.

When a tool provides deterministic execution modes, they should be enabled when technically appropriate.

However, deterministic execution must not be assumed merely because the same command is executed twice.

If a tool produces different results across identical executions, the variation must be documented and evaluated.

### 12.1 Nondeterministic Results

When exact output equality is not expected, the experiment must define the comparison methodology before execution.

The methodology must identify:

- Expected sources of variation.
- Relevant output metrics.
- Permitted comparison criteria.
- Statistical or structural comparison methods, when applicable.
- Conditions that invalidate the comparison.
- Required number of independent runs, when applicable.

A result must not be classified as reproducible merely because its differences are considered small after execution.

### 12.2 Numerical Determinism

Experiments involving arithmetic, vector execution, tensor operations, or numeric formats must document whether exact bitwise equality is expected.

When exact equality is not expected, the experiment must define:

- Numeric format.
- Rounding mode.
- Overflow behavior.
- Saturation or modular arithmetic behavior.
- Accumulation precision.
- Reduction order.
- Denormal handling, where applicable.
- NaN and infinity behavior, where applicable.
- Permitted numerical tolerance.
- Reference-model implementation.

Tolerance values must be defined before the reproduction comparison.

A tolerance must not be changed retroactively to make a failed comparison appear successful.

### 12.3 Randomized Verification

Randomized verification must preserve:

- Generator version.
- Seed.
- Constraints.
- Distribution parameters.
- Test count.
- Coverage configuration.
- Failure reproduction data.
- Minimized failing test case, when available.

A passing randomized test without its seed and configuration is insufficient for exact reproduction.

---

## 13. Command-Line and Script Capture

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
- Test selection.
- Random seed arguments.
- Parallelism settings.

Automation scripts must be stored under version control whenever practical.

Execution logs must include the actual commands or provide an unambiguous reference to the scripts and parameters used.

Manually summarized commands are insufficient when the actual execution command can be captured.

### 13.1 Script Integrity

Scripts used during the original execution must be identifiable by repository revision or checksum.

A modified script must be associated with a new experiment revision.

A reproduction attempt must not silently replace the original script with a modified implementation.

### 13.2 Workflow Command Capture

For GitHub Actions experiments, preserve:

- Workflow filename.
- Workflow revision.
- Trigger event.
- Workflow inputs.
- Job definition.
- Step definitions.
- Action references and versions.
- Shell commands.
- Environment configuration.
- Dependency installation commands.
- Build commands.
- Test commands.
- Artifact upload commands.

Where a workflow references a mutable external action or dependency, record the resolved version or commit whenever available.

### 13.3 Command Completeness

A command record must be sufficiently complete to allow another engineer to understand what was executed.

A command that depends on undocumented environment variables, local files, hidden configuration, or unrecorded tool options is incomplete.

Any unavailable execution detail must be explicitly classified as a reproducibility limitation.

---

## 14. Logs and Original Evidence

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
- Relevant environment information.
- Test summaries.
- Measurement-stage identification.

Where tools generate separate reports, the original reports must be retained.

A manually edited summary must never replace the original tool-generated report.

If logs are incomplete, corrupted, or unavailable, the limitation must be recorded in the experiment report.

### 14.1 Evidence Authenticity

Original evidence must remain distinguishable from:

- Reproduction evidence.
- Manually generated summaries.
- Post-processed reports.
- Derived calculations.
- Engineering interpretations.
- Review findings.
- Approval records.

Any transformation or post-processing of original evidence must be documented.

The original artifact must remain available whenever retention is technically and legally possible.

### 14.2 Evidence Required for Architectural Claims

An experiment that supports an architectural claim must retain evidence appropriate to that claim.

For 512-bit functionality, applicable evidence may include:

- RTL compilation logs.
- Simulation logs.
- Assertions.
- Directed test results.
- Randomized test results.
- Differential conformance reports.
- Reference-model outputs.
- Waveforms or trace artifacts.
- Compiler-generated test programs.
- Runtime execution logs.
- End-to-end result comparisons.

For frequency and physical-design claims, applicable evidence may include:

- Synthesis reports.
- Timing reports.
- Constraint files.
- Placement reports.
- Clock-tree reports.
- Routing reports.
- Parasitic extraction reports.
- Post-route STA reports.
- Process-corner results.
- Physical verification reports.

The exact evidence requirements must be defined by the experiment objective and the applicable acceptance criteria.

### 14.3 Failure Evidence

Failed experiments must preserve relevant diagnostic evidence.

This includes:

- Failure logs.
- Failing test cases.
- Error messages.
- Timing violations.
- Unmet constraints.
- Tool crashes.
- Resource exhaustion.
- Reproduction attempts.
- Corrective actions.

A failed experiment must not be deleted merely because a later revision succeeds.

The successful revision must reference the failed experiment when the relationship is technically relevant.

### 14.4 Evidence Completeness

Evidence completeness must be evaluated against the experiment's declared objective.

A report must identify any missing evidence that prevents a conclusion.

Missing evidence must not be interpreted as a passing result.

---

## 15. Artifact Retention and Storage

All experiment artifacts required for review and reproduction must be retained in a traceable repository location or an explicitly referenced artifact store.

The retained evidence must include, where applicable:

1. Source RTL and related source files.
2. Architecture and ISA revisions.
3. Experiment configuration files.
4. Tool versions and execution environment information.
5. PDK and standard-cell library references.
6. Library and configuration checksums.
7. Synthesis scripts and configuration.
8. Timing constraints and clock definitions.
9. Physical-design scripts and configuration.
10. Parasitic extraction configuration and outputs.
11. Simulation and verification logs.
12. Synthesis reports.
13. Static Timing Analysis reports.
14. Power analysis reports.
15. Physical verification reports.
16. PPA measurement outputs.
17. Machine-readable experiment summaries.
18. Reproduction instructions.
19. Failure logs and diagnostic evidence.
20. Independent reproduction evidence.
21. Review and approval records.

### 15.1 Repository Organization

Experiment records should use a stable and predictable directory structure.

A recommended structure is:

```text
research/
└── asap7/
    ├── experiments/
    │   └── N200-XX/
    │       ├── manifest/
    │       │   ├── input_manifest.json
    │       │   ├── output_manifest.json
    │       │   └── checksums.sha256
    │       ├── configuration/
    │       ├── commands/
    │       ├── logs/
    │       ├── reports/
    │       ├── artifacts/
    │       ├── reproduction/
    │       ├── review/
    │       └── experiment_record.yaml
    └── methodology/
```

The structure is a recommended organization model. An existing repository structure may be retained if it preserves equivalent traceability.

### 15.2 Retention Requirements

Accepted evidence must remain available for the lifetime of the research program and for subsequent audit or historical comparison, subject to repository and storage constraints.

If an artifact must be moved, the new location must be recorded.

If an artifact becomes unavailable, the experiment record must identify:

- Missing artifact.
- Original location.
- Last known checksum.
- Reason for unavailability, if known.
- Impact on reproduction.
- Corrective action, if applicable.

### 15.3 GitHub Actions Artifacts

Workflow artifacts must be retained for a period sufficient for the experiment's review and reproduction requirements.

If platform retention limits apply, important evidence must be preserved in a durable repository or approved storage location.

A workflow run URL alone is not a substitute for retaining required logs and reports.

Expired artifacts must not be described as available.

### 15.4 Historical Evidence Preservation

Historical N200 evidence, including ICS55 V2 and N200 ISA v2.0.0 records, must remain distinguishable from the new ASAP7 redesign evidence.

Historical evidence may be used for comparison or regression analysis only when the comparison explicitly identifies differences in architecture, ISA, implementation, tools, and measurement conditions.

Historical records must not be silently migrated into the new experiment baseline.

---

## 16. Independent Reproduction Procedure

Independent reproduction is the process of reconstructing and executing an experiment using its recorded inputs, configurations, commands, and methodology.

The reproduction must be distinguishable from the original execution.

### 16.1 Reproduction Preconditions

Before reproduction begins, the reviewer must identify:

- Original experiment ID.
- Original experiment revision.
- Original repository commit.
- Original source manifest.
- Original configuration manifest.
- Original PDK and library revisions.
- Original toolchain.
- Original execution environment.
- Original commands.
- Original output manifest.
- Original acceptance criteria.
- Original comparison tolerances.

Missing prerequisites must be documented before execution.

A reproduction attempt must not silently substitute missing inputs.

### 16.2 Reproduction Procedure

The reproduction process must follow these steps:

1. Retrieve the original experiment record.
2. Verify the original source revision.
3. Retrieve the original input manifest.
4. Verify input checksums.
5. Retrieve the original PDK and library references.
6. Verify applicable PDK and library checksums.
7. Reconstruct the execution environment.
8. Verify toolchain versions.
9. Restore the original configuration.
10. Restore random seeds and deterministic settings.
11. Execute the documented commands.
12. Preserve all reproduction logs.
13. Generate an output manifest.
14. Calculate output checksums.
15. Compare outputs using predefined criteria.
16. Record deviations and limitations.
17. Assign the reproduction classification.
18. Submit the result for review.

The reproduction record must identify the person or automation process responsible for the attempt.

### 16.3 Independent Execution

The reproduction must be performed as an independently identifiable execution.

When practical, it should use a separate workflow run, clean workspace, or isolated environment.

The reproduction must not reuse unverified generated outputs from the original experiment as if they had been independently regenerated.

Any reused artifact must be identified.

### 16.4 Reproduction Deviations

Every deviation from the original experiment must be documented.

A deviation record must include:

- Deviation identifier.
- Original value or condition.
- Reproduction value or condition.
- Reason.
- Expected impact.
- Observed impact, if measurable.
- Reviewer assessment.

Deviations must be evaluated against the experiment's objective and acceptance criteria.

An unexplained deviation that can affect the result prevents an exact-equivalence claim.

### 16.5 Reproduction Result

The reproduction report must identify:

- Whether the experiment completed.
- Whether the original inputs were recovered.
- Whether input checksums matched.
- Whether the environment was equivalent.
- Whether toolchain versions matched.
- Whether output metrics matched.
- Whether output artifacts matched.
- Whether deviations occurred.
- Whether acceptance criteria were satisfied.
- Whether independent reproduction was successful.

A reproduction attempt may complete successfully while failing to reproduce the original result.

Execution completion and reproduction success must remain separate classifications.

---

## 17. Experiment Comparison and Regression Analysis

Experiment comparisons must use documented and compatible configurations.

A comparison must identify the baseline experiment and the evaluated experiment.

### 17.1 Comparison Preconditions

Before comparing results, verify:

- Architecture revision.
- ISA version.
- RTL revision.
- Relevant source configuration.
- PDK revision.
- Library revision.
- Toolchain.
- Process corner.
- Voltage.
- Temperature.
- Timing constraints.
- Measurement stage.
- Relevant environmental parameters.

Comparisons between experiments with incompatible configurations must be identified as non-equivalent.

### 17.2 Comparison Requirements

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
- Vector execution correctness.
- Numeric accuracy.
- Throughput.
- Latency.
- Memory bandwidth.
- Systolic-array utilization.

Only metrics with compatible definitions, units, measurement stages, and configurations may be compared directly.

### 17.3 Measurement-Stage Compatibility

PPA comparisons must identify the exact measurement stage.

The stages defined by the PPA methodology are:

- S0 — RTL analysis.
- S1 — Post-synthesis.
- S2 — Post-placement.
- S3 — Post-CTS.
- S4 — Post-route.
- S5 — Post-layout.

A post-synthesis estimate must not be compared directly with a post-route result as if both represented the same implementation stage.

Any cross-stage comparison must be explicitly labeled and its limitations explained.

### 17.4 Regression Classification

Each comparison must classify the observed result as one of the following:

- `IMPROVED` — a verified improvement relative to the baseline.
- `REGRESSED` — a verified degradation relative to the baseline.
- `UNCHANGED` — no significant difference within the applicable measurement tolerance.
- `INCONCLUSIVE` — available evidence is insufficient for a reliable conclusion.
- `NOT_COMPARABLE` — experiment configurations or measurement conditions are incompatible.

A regression classification must identify the affected metric and provide supporting evidence.

### 17.5 Regression Thresholds

Thresholds must be defined before evaluating an experiment whenever quantitative regression limits are required.

Thresholds must not be retroactively changed to make an unfavorable result appear acceptable.

Any change to a threshold must be documented with:

- Previous threshold.
- New threshold.
- Technical justification.
- Applicable experiment scope.
- Approval reference.

### 17.6 Historical Traceability

Regression reports must preserve references to both the baseline and the evaluated experiment.

A regression report must not replace the original experiment results.

Historical results must remain available to support independent review and future architectural decisions.

### 17.7 Architectural Baseline Changes

When the N200 architecture or ISA changes, the new revision must be treated as a distinct comparison baseline.

A comparison between N200 ISA v2.0.0 and the proposed N200 ISA v3.0.0 must identify:

- Architectural differences.
- ISA differences.
- RTL differences.
- Compiler or runtime differences, when applicable.
- Test coverage differences.
- Measurement differences.
- Compatibility assumptions.

A result from the new architecture must not be presented as a direct regression or improvement over the historical architecture unless the compared workloads and measurement conditions are demonstrably compatible.


## 18. Experiment Reporting

### 18.1 Reporting Objectives

Every executed experiment must produce a structured report that describes what was tested, how it was tested, what evidence was generated, and what conclusions can be supported.

Reports must distinguish measured results from calculated values, estimates, and unavailable data.

### 18.2 Mandatory Report Information

Each report must contain:

1. Experiment identifier.
2. Experiment title.
3. ASAP7 research line.
4. Experiment objective.
5. Architecture revision.
6. ISA version, where applicable.
7. Source revision.
8. Configuration revision.
9. PDK and library identification.
10. Toolchain versions.
11. Execution environment.
12. Execution date.
13. Measurement stage.
14. Applied timing constraints.
15. Generated artifacts.
16. Artifact integrity information.
17. Measured metrics.
18. Calculated metrics.
19. Estimated metrics.
20. Unavailable metrics.
21. Engineering validation evidence.
22. Reproducibility evidence.
23. Known limitations.
24. Final classifications.
25. Authorization reference, when applicable.

### 18.3 Measurement Provenance

Every reported metric must identify its provenance.

The report must state whether a metric is:

- `MEASURED` — obtained directly from a documented tool or measurement process.
- `CALCULATED` — derived mathematically from documented input values.
- `ESTIMATED` — inferred using an explicitly documented estimation method.
- `NOT_MEASURED` — not measured during the experiment.
- `NOT_AVAILABLE` — the required information or capability was unavailable.
- `NOT_APPLICABLE` — the metric does not apply to the experiment.

A calculated or estimated value must never be presented as a direct measurement.

### 18.4 Reporting Unsupported Results

Reports must not contain fabricated or assumed experimental results.

When a metric has not been measured, the report must state its availability classification and explain the reason when relevant.

A missing result must not be interpreted as a successful validation.

### 18.5 Report Approval

An experiment report may be considered technically approved only after its supporting evidence has been reviewed.

Report approval must not automatically approve the entire ASAP7 research line or the N200 architecture.

Program-level approval requires the formal closure procedure defined in the experiment protocol.

### 18.6 Architectural Claim Traceability

Every report making an architectural capability claim must identify the evidence supporting that claim.

Examples:

- A 512-bit register declaration supports a declaration claim, not full-width execution conformance.
- A passing vector arithmetic test supports only the tested operation and configuration.
- A complete differential conformance suite supports only the ISA behavior covered by that suite.
- A 300 MHz timing constraint supports a target-configuration claim, not achieved frequency.
- A post-synthesis timing result does not establish post-route timing closure.

Reports must state the exact scope of each conclusion.

---

## 19. Experiment Status and Result Classification

### 19.1 Purpose

The ASAP7 research program must maintain independent classifications for execution progress, engineering validation, reproducibility, individual metric availability, and execution authorization.

These classifications represent different properties and must never be merged into a single status.

### 19.2 Execution Status

Execution Status identifies the lifecycle stage of an experiment.

Allowed values:

- `PLANNED`
- `READY`
- `IN_PROGRESS`
- `COMPLETED`

Definitions:

- `PLANNED`: experiment scope and objective are defined, but execution prerequisites are not yet satisfied.
- `READY`: prerequisites and required configurations are available for execution.
- `IN_PROGRESS`: experiment execution has started but is not yet complete.
- `COMPLETED`: the defined execution procedure has finished and the required execution artifacts have been generated or explicitly classified.

`COMPLETED` does not imply successful engineering validation.

### 19.3 Engineering Validation Result

Engineering Validation Result identifies the outcome of the applicable technical verification.

Allowed values:

- `NOT_EVALUATED`
- `PASS`
- `FAIL`
- `BLOCKED`
- `NOT_APPLICABLE`

Definitions:

- `NOT_EVALUATED`: engineering validation has not yet been performed.
- `PASS`: the applicable engineering acceptance criteria have been satisfied with supporting evidence.
- `FAIL`: one or more applicable engineering acceptance criteria have not been satisfied.
- `BLOCKED`: validation cannot proceed because a required dependency, input, tool, or prerequisite is unavailable.
- `NOT_APPLICABLE`: engineering validation does not apply to the experiment.

A `PASS` result requires documented acceptance criteria and supporting evidence.

### 19.4 Reproducibility Classification

Reproducibility Classification identifies whether an experiment can be independently reproduced.

Allowed values:

- `REPRODUCIBLE`
- `PARTIALLY_REPRODUCIBLE`
- `NOT_REPRODUCIBLE`
- `NOT_TESTED`

Definitions:

- `REPRODUCIBLE`: the experiment has been independently reproduced under the documented conditions with results within applicable tolerances.
- `PARTIALLY_REPRODUCIBLE`: only part of the experiment or its results could be independently reproduced.
- `NOT_REPRODUCIBLE`: an independent reproduction attempt failed to reproduce the documented experiment.
- `NOT_TESTED`: independent reproduction has not been attempted.

A `REPRODUCIBLE` classification requires documented reproduction evidence.

### 19.5 Individual Metric Availability

Each reported metric must have its own availability classification.

Allowed values:

- `MEASURED`
- `CALCULATED`
- `ESTIMATED`
- `NOT_MEASURED`
- `NOT_AVAILABLE`
- `NOT_APPLICABLE`

Metric availability must be evaluated independently from execution status, engineering validation result, and reproducibility classification.

For example, an experiment may be `COMPLETED` while some metrics remain `NOT_MEASURED`.

Likewise, an experiment may have an Engineering Validation Result of `PASS` while a metric unrelated to its acceptance criteria remains `NOT_AVAILABLE`.

### 19.6 Execution Authorization Status

Execution Authorization identifies whether a restricted engineering stage has received the required formal approval.

Allowed values:

- `NOT_REQUIRED`
- `NOT_APPROVED`
- `PENDING_REVIEW`
- `APPROVED`
- `REVOKED`

Definitions:

- `NOT_REQUIRED`: the experiment does not require a restricted-stage authorization.
- `NOT_APPROVED`: the required authorization has not been granted.
- `PENDING_REVIEW`: the authorization request is under formal review.
- `APPROVED`: the exact stage and scope have received documented authorization.
- `REVOKED`: a previously granted authorization has been withdrawn.

Authorization must identify its scope and validity.

An authorization for one stage does not automatically authorize later stages.

For example, synthesis authorization does not automatically establish authorization for placement, CTS, routing, or tape-out.

### 19.7 Independent Classification Requirements

The experiment summary must report the following separately:

1. Execution Status.
2. Engineering Validation Result.
3. Reproducibility Classification.
4. Individual Metric Availability.
5. Execution Authorization Status.

No classification may be inferred automatically from another classification.

Examples:

- `COMPLETED` does not imply `PASS`.
- `PASS` does not imply `REPRODUCIBLE`.
- `REPRODUCIBLE` does not imply `PASS`.
- `NOT_TESTED` does not imply `NOT_REPRODUCIBLE`.
- `NOT_MEASURED` does not imply `FAIL`.
- `NOT_APPLICABLE` must not be used to conceal missing measurements.
- `REPRODUCIBLE` does not imply `APPROVED`.
- `APPROVED` does not imply that the experiment has passed.
- A green CI workflow does not imply physical-design acceptance.

### 19.8 Status History

Changes to experiment classifications must be traceable.

The experiment record must preserve:

- Previous classification.
- New classification.
- Date of change.
- Responsible reviewer or process.
- Supporting evidence.
- Reason for the change.
- Authorization reference, when applicable.

A classification must never be changed solely to improve the apparent status of the research program.

---

## 20. Limitations and Interpretation of ASAP7 Results

### 20.1 Predictive Technology Limitations

ASAP7 is a predictive academic FinFET process-design kit.

Its results must be interpreted as technology-model-based research outputs, not as proof of commercial silicon manufacturing capability.

The PDK is a research platform and must not be represented as a production-qualified commercial manufacturing process.

### 20.2 Physical Implementation Limitations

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
- Electromigration.
- Reliability.
- Packaging behavior.

### 20.3 Frequency Interpretation

The primary N200 research frequency objective is 300 MHz.

The corresponding nominal clock period is 3.333333 ns.

This objective must not be interpreted as an achieved or guaranteed operating frequency.

A frequency claim requires evidence from the applicable implementation and measurement stage.

For a physical timing-closure claim, post-route timing analysis and applicable signoff-quality evidence must be available.

Results must identify process, voltage, and temperature conditions.

A result at one corner does not establish timing closure at all required corners.

### 20.4 Full 512-bit Interpretation

The N200 vector architecture targets 512-bit functional execution.

The following claims must remain distinct:

- 512-bit architectural state.
- 512-bit register implementation.
- 512-bit datapath.
- 512-bit memory interface.
- Correct execution of individual 512-bit operations.
- End-to-end 512-bit conformance.

The highest-level claim requires evidence across all applicable architectural and implementation layers.

A partial implementation must be reported as partial.

### 20.5 Manufacturing and Commercial Claims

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

The N200 ASAP7 research program must not be confused with the N200 AI-NATIVE Virtual Download product.

A virtual software implementation and a predictive physical-design research implementation are distinct deliverables with different validation requirements.

---

## 21. Independent Review and Audit

### 21.1 Audit Objectives

Independent review must verify that experiment results are supported by traceable evidence and that the documented methodology has been followed.

The audit must evaluate both technical correctness and research-process integrity.

### 21.2 Audit Scope

An audit may include:

- Source revision verification.
- Architecture and ISA revision verification.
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
- Authorization verification.
- Classification consistency.
- Historical evidence integrity.

### 21.3 Audit Findings

Audit findings must be classified as:

- `PASS`: requirement satisfied with supporting evidence.
- `FAIL`: requirement not satisfied.
- `BLOCKED`: audit cannot proceed because required evidence or dependencies are unavailable.
- `NOT_APPLICABLE`: requirement does not apply to the audited scope.

Every `FAIL` or `BLOCKED` finding must include a description and supporting evidence.

### 21.4 Corrective Actions

Identified issues must be documented and resolved through traceable corrective actions.

Corrective actions must identify:

- Finding identifier.
- Description.
- Root cause, when established.
- Required correction.
- Responsible party or process.
- Supporting evidence.
- Verification outcome.
- Corrected artifact revision.

A corrected artifact must undergo verification before the associated finding is closed.

### 21.5 Audit Independence

Where practical, independent reviewers must verify results without relying exclusively on the original experiment operator's conclusions.

The review must use retained artifacts and documented reproduction procedures.

An audit must not be considered successful merely because the experiment completed without reporting execution errors.

### 21.6 Authorization Audit

For experiments requiring synthesis or physical-design authorization, the audit must verify:

- Approval identity.
- Approval date.
- Approved repository and source scope.
- Approved PDK and library scope.
- Approved toolchain scope.
- Authorized implementation stage.
- Applicable constraints.
- Any restrictions.
- Whether authorization remains valid.

A missing approval must be recorded as `BLOCKED` or `NOT_APPROVED`, as applicable.

---

## 22. Experiment Record Template

Every experiment must maintain a structured record containing the information required to identify, execute, evaluate, reproduce, and audit it.

The following template defines the minimum record structure.

```yaml
experiment:
  id: "N200-XX"
  title: ""
  research_line: ""
  architecture: "N200 AI-NATIVE"
  architecture_revision: ""
  technology: "ASAP7"
  technology_revision: "v1.7"
  isa_version: "N200 ISA v3.0.0"
  isa_status: "PROPOSED_ENGINEERING_BASELINE"

  source:
    repository: "RafaelBlockchain/AINeuronX-NeuronOS"
    branch: "main"
    commit: ""
    source_revision: ""
    working_tree_status: ""
    workflow_file: ""
    workflow_run_id: ""
    workflow_job_id: ""

  configuration:
    configuration_revision: ""
    vector_width_bits: 512
    physical_datapath_width_bits: ""
    pdk_revision: ""
    library_revision: ""
    toolchain_versions: {}

  execution:
    execution_date_utc: ""
    execution_environment: ""
    commands: []
    random_seeds: []
    runner_information: ""

  timing:
    design_target_frequency_mhz: 300
    nominal_target_period_ns: 3.333333
    applied_clock_period_ns: ""
    measurement_stage: ""
    process_corner: ""
    voltage: ""
    temperature: ""
    timing_constraints: ""

  artifacts:
    input_manifest: ""
    output_manifest: ""
    checksums: {}
    logs: []
    reports: []
    results: []
    reproduction_instructions: ""

  classifications:
    execution_status: "PLANNED"
    engineering_validation_result: "NOT_EVALUATED"
    reproducibility_classification: "NOT_TESTED"
    execution_authorization_status: "NOT_APPROVED"

  metric_availability:
    cell_area: "NOT_MEASURED"
    critical_path_delay: "NOT_MEASURED"
    maximum_frequency: "NOT_MEASURED"
    dynamic_power: "NOT_MEASURED"
    leakage_power: "NOT_MEASURED"
    clock_power: "NOT_MEASURED"
    energy_per_operation: "NOT_MEASURED"
    routing_congestion: "NOT_MEASURED"
    vector_512_bit_conformance: "NOT_MEASURED"

  validation:
    acceptance_criteria: []
    evidence: []
    findings: []

  reproducibility:
    independent_attempted: false
    independent_environment: ""
    comparison_tolerances: {}
    reproduction_evidence: []
    deviations: []

  review:
    reviewer: ""
    review_date: ""
    audit_findings: []
    approval_reference: ""
```

### 22.1 Template Classification Requirements

The following fields must remain independent:

**A. Execution Status**

Identifies whether the experiment is planned, ready, in progress, or completed.

**B. Engineering Validation Result**

Identifies whether the applicable engineering acceptance criteria have been satisfied.

**C. Reproducibility Classification**

Identifies whether the experiment has been independently reproduced.

**D. Individual Metric Availability**

Identifies the evidence status of each reported metric.

**E. Execution Authorization Status**

Identifies whether the experiment has received the required authorization for its execution stage.

These dimensions must not be merged, inferred from one another, or represented by a single global status.

### 22.2 Template Completion Requirements

The template must be populated using actual experiment information.

Unknown values must remain explicitly empty or receive the appropriate classification.

The template must not contain invented commit identifiers, execution dates, measurements, tool versions, or validation outcomes.

The proposed ISA version must not be represented as a fully approved implementation baseline until its formal approval requirements are satisfied.

The 300 MHz target must not be populated as an achieved frequency without supporting evidence.

---

## 23. Classification Validation Rules

### 23.1 Validation Objective

The experiment record must be checked to ensure that all classifications are valid, internally consistent, and supported by evidence.

### 23.2 Execution Status Validation

Execution Status must contain exactly one of:

- `PLANNED`
- `READY`
- `IN_PROGRESS`
- `COMPLETED`

The classification must correspond to the actual experiment lifecycle.

### 23.3 Engineering Validation Validation

Engineering Validation Result must contain exactly one of:

- `NOT_EVALUATED`
- `PASS`
- `FAIL`
- `BLOCKED`
- `NOT_APPLICABLE`

`PASS` requires documented acceptance criteria and supporting evidence.

### 23.4 Reproducibility Validation

Reproducibility Classification must contain exactly one of:

- `REPRODUCIBLE`
- `PARTIALLY_REPRODUCIBLE`
- `NOT_REPRODUCIBLE`
- `NOT_TESTED`

`REPRODUCIBLE` requires a documented independent reproduction attempt and results within the defined tolerances.

### 23.5 Metric Availability Validation

Each metric must contain exactly one of:

- `MEASURED`
- `CALCULATED`
- `ESTIMATED`
- `NOT_MEASURED`
- `NOT_AVAILABLE`
- `NOT_APPLICABLE`

The availability classification must correspond to the actual evidence and measurement process.

### 23.6 Execution Authorization Validation

Execution Authorization Status must contain exactly one of:

- `NOT_REQUIRED`
- `NOT_APPROVED`
- `PENDING_REVIEW`
- `APPROVED`
- `REVOKED`

An `APPROVED` status requires a verifiable approval reference and an explicitly defined scope.

### 23.7 Cross-Classification Validation

The validation process must verify that:

- Execution Status does not determine Engineering Validation Result.
- Engineering Validation Result does not determine Reproducibility Classification.
- Reproducibility Classification does not determine Engineering Validation Result.
- Metric availability remains independently classified.
- Missing measurements are not silently represented as successful results.
- Unsupported classifications are rejected.
- Execution authorization is independently verified.
- A completed workflow is not automatically classified as engineering validation.
- A reproducible experiment is not automatically considered technically correct.
- A technically correct experiment is not automatically considered authorized for a later implementation stage.

### 23.8 Classification Audit

Any invalid or unsupported classification must be reported as an audit finding.

The experiment record must be corrected and revalidated before approval.

---

## 24. Relationship Between Reproducibility and Engineering Correctness

Reproducibility and engineering correctness are independent evaluation dimensions.

An experiment may be reproducible while failing its engineering acceptance criteria.

An experiment may satisfy its engineering acceptance criteria while independent reproduction has not yet been performed.

Therefore:

- Reproducibility does not establish engineering correctness.
- Engineering correctness does not establish reproducibility.
- Execution completion does not establish either property.
- Metric availability does not establish either property.
- Workflow success does not establish either property.
- Authorization does not establish either property.

Final technical conclusions must consider all applicable dimensions independently.

The same separation applies to architectural conformance and physical implementation.

A functionally correct RTL design does not automatically establish timing closure.

A physically implemented design does not automatically establish ISA conformance.

A reproducible result does not automatically establish commercial readiness.

---

## 25. ASAP7 Research Limitations

All findings produced by this methodology must be interpreted within the capabilities and limitations of the ASAP7 predictive technology environment.

The research program must distinguish:

- Predictive technology results.
- Tool-generated implementation results.
- Calculated engineering metrics.
- Estimated engineering metrics.
- Independently reproduced results.
- RTL-level verification results.
- Architectural conformance results.
- Physical implementation results.
- Experimentally validated engineering conclusions.

No ASAP7 result alone constitutes proof of commercial silicon performance or manufacturability.

Any future silicon implementation must undergo its own technology-specific design, verification, physical implementation, and manufacturing validation process.

### 25.1 No Unsupported Performance Claims

The research program must not claim:

- 300 MHz achieved without qualifying timing evidence.
- Full 512-bit conformance without end-to-end evidence.
- Physical-design closure based only on synthesis.
- Power closure based only on estimates.
- Commercial silicon readiness based only on predictive PDK results.

### 25.2 Research and Product Separation

N200 ASAP7 research concerns architectural and physical-design evaluation.

N200 AI-NATIVE Virtual Download is a separate software product.

The existence of a downloadable virtual implementation does not prove physical ASIC performance.

Likewise, predictive ASAP7 results do not establish the performance of the software runtime on arbitrary customer hardware.

Reports and external communications must preserve this distinction.

---

## 26. N200 Program Closure Requirement

The N200 ASAP7 research program must complete all applicable shared and N200-specific research lines before formal closure.

The closure process must verify:

1. Completion of the 12 shared research lines.
2. Completion of the 58 N200-specific research lines.
3. Integrity of all required experiment artifacts.
4. Traceability of source code and configurations.
5. Traceability of architecture and ISA revisions.
6. Consistency of PPA measurement methodology.
7. Compliance with reproducibility requirements.
8. Completion of applicable engineering validation.
9. Resolution or explicit documentation of audit findings.
10. Consistency of experiment classifications.
11. Preservation of historical evidence.
12. Completion of applicable physical-design evaluations.
13. Verification of the 512-bit architectural requirements.
14. Evaluation of the 300 MHz design objective.
15. Formal review and approval of the complete N200 research program.

The total N200 ASAP7 scope is 70 research lines.

Program closure must distinguish completed research from achieved engineering objectives.

Completion of all experiments does not automatically mean that every target has been achieved.

Any unmet objective must remain explicitly documented.

N300 SINGULARITY must maintain its own architecture, source, experiment records, evidence, reproducibility, and approval process.

Shared methodology may be reused, but N200 results must not be represented as N300 validation.

---

## 27. Final Objective

The objective of this reproducibility methodology is to ensure that every N200 ASAP7 experiment is traceable, auditable, independently reproducible where applicable, and supported by verifiable engineering evidence.

The methodology establishes a consistent framework for preserving experimental integrity, evaluating technical results, comparing implementations, and supporting future architectural decisions.

The redesigned N200 architecture must be evaluated with particular attention to:

- Complete 512-bit vector functionality.
- Architectural and ISA correctness.
- AI-oriented execution capabilities.
- Memory and data movement.
- Systolic and tensor execution.
- Timing performance.
- Power and energy.
- Physical implementation quality.
- Reproducibility across independent executions.

The 300 MHz frequency objective must be evaluated through progressively stronger implementation evidence and must not be represented as achieved before the applicable timing acceptance criteria are met.

All experiment records must distinguish execution progress, engineering validation, reproducibility, metric availability, and execution authorization.

The N200 ASAP7 research program must preserve historical evidence, complete its applicable research scope, and receive formal review before program closure.

**Document Version:** 3.0.0  
**Document Status:** ACTIVE REPRODUCIBILITY METHODOLOGY  
**Architecture:** N200 AI-NATIVE — Full 512-bit Redesign  
**ISA Baseline:** N200 ISA v3.0.0 — Proposed Engineering Baseline  
**Technology:** ASAP7 v1.7 Predictive Research PDK  
**Primary Frequency Objective:** 300 MHz — Not Yet Achieved  
**Synthesis Authorization:** NOT APPROVED
```

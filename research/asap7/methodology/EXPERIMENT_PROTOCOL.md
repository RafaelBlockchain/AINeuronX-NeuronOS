
# ASAP7 Experiment Protocol

AINeuronX N200 AI-NATIVE

Document: `research/asap7/methodology/EXPERIMENT_PROTOCOL.md`  
Program: AINeuronX N200 AI-NATIVE ASAP7 Research  
Protocol Version: 3.0.0  
Status: APPROVED METHODOLOGY BASELINE  
Research Scope: 12 Shared Lines + 58 N200-Specific Lines  
Architecture Baseline: N200 Global Redesign / N200 ISA v3.0.0 Proposed Baseline  
Vector Width: 512 Bits End-to-End  
Target Frequency: 300 MHz  
PDK: ASAP7 Predictive Research Platform, Version 1.7  
Synthesis Authorization: NOT APPROVED

---

# 1. Purpose

This document defines the mandatory engineering protocol for planning, preparing, executing, measuring, verifying, documenting, reproducing, and reviewing experiments conducted under the AINeuronX N200 AI-NATIVE ASAP7 Research Program.

The protocol governs the transition from the historical N200 implementation baseline toward a redesigned, fully AI-optimized N200 architecture.

The research program has the following primary engineering objectives:

1. Establish a complete and traceable N200 architectural baseline.
2. Develop and validate the proposed N200 ISA v3.0.0.
3. Implement and verify complete 512-bit vector execution.
4. Evaluate the redesigned scalar, vector, tensor, memory, and systolic execution structures.
5. Establish a 300 MHz design target and evaluate its feasibility through progressively more accurate timing analysis.
6. Characterize the relevant ASAP7 libraries and operating conditions.
7. Evaluate area, timing, power, energy, and physical-design characteristics.
8. Establish reproducible engineering evidence.
9. Preserve historical implementation and verification evidence without allowing historical restrictions to prevent authorized redesign.
10. Produce a technically defensible N200 implementation and research record.

The protocol establishes mandatory controls for:

- Technical reproducibility.
- Source and configuration traceability.
- Architectural change control.
- ISA version identification.
- Full-width vector verification.
- RTL synthesis readiness.
- PPA evaluation.
- Timing closure.
- Physical-design evaluation.
- Evidence preservation.
- Engineering acceptance.
- Research integrity.

A successful tool invocation alone does not constitute engineering validation.

An experiment must not receive a PASS result without applicable acceptance criteria, supporting evidence, and documented engineering review.

A calculated or estimated result must never be presented as a physically measured result.

A research target must never be represented as an achieved implementation capability without sufficient evidence.

# 2. Scope and Authority

This protocol governs the N200 AI-NATIVE ASAP7 research program.

The current research inventory consists of:

| Research group | Lines | Execution priority |
|---|---:|---|
| Shared research and infrastructure | 12 | First |
| N200-specific research | 58 | Second |
| Authorized research inventory | 70 | Sequential |

The methodology applies to:

- PDK acquisition and provenance.
- Standard-cell characterization.
- Process-corner evaluation.
- Voltage and temperature evaluation.
- Library characterization.
- RTL architecture and synthesis preparation.
- Logic synthesis and optimization.
- Scalar register architecture.
- 512-bit vector register architecture.
- Vector datapath implementation.
- Arithmetic and numeric-format evaluation.
- Tensor execution structures.
- Systolic architecture evaluation.
- Memory hierarchy and data movement.
- Clock and reset architecture.
- Static timing analysis.
- Power and energy estimation.
- Floorplanning and placement.
- Routing and parasitic extraction.
- Physical verification.
- Regression and conformance testing.
- Experiment reproducibility.
- Evidence and report management.

The scope includes architectural redesign where explicitly authorized by the N200 program governance.

The protocol does not assume that the historical implementation already satisfies the new architectural requirements.

Every capability must be evaluated against the actual source revision and implementation evidence.

## 2.1 Repository Independence

This document belongs exclusively to the N200 AI-NATIVE repository.

N300 SINGULARITY is maintained in a separate GitHub repository and is outside the current N200 execution authorization.

The methodology may be reused in a future N300 research phase, subject to independent validation.

Mandatory separation rules:

- N300 must maintain independent experiment configurations.
- N300 must generate its own execution records and evidence.
- N300 must independently validate its architecture and implementation.
- N200 results must never be presented as proof of N300 correctness or performance.
- No N300 experiment is authorized by this document.
- N200 and N300 PPA results must not be merged into a single architecture result.
- Shared methodology reuse does not imply shared implementation validation.

N300 research must follow its own repository governance and authorization process.

## 2.2 Document Authority

The following documents govern the N200 ASAP7 research program:

- `research/asap7/README.md`: program scope, inventory, execution sequence, status conventions, and governance.
- `research/asap7/methodology/EXPERIMENT_PROTOCOL.md`: experiment lifecycle, execution procedures, evidence, acceptance, and closure.
- `research/asap7/methodology/PPA_METRICS.md`: PPA definitions, equations, units, measurement stages, and comparison rules.
- `research/asap7/methodology/REPRODUCIBILITY.md`: experiment manifests, environment identification, integrity verification, and independent reproduction.
- `N200-ASAP7/docs/architecture/N200_ASAP7_MASTER_PLAN.md`: N200 ASAP7 technical plan, architectural redesign scope, implementation phases, and synthesis authorization gates.
- `Docs/architecture/AINeuronX_GLOBAL_ARCHITECTURE_AND_COMPETITIVENESS_REQUIREMENTS.md`: global N200 architectural and competitiveness requirements.

Each document governs its assigned technical subject.

If an inconsistency is identified, the affected experiment must not proceed until the inconsistency has been documented and resolved.

The architectural requirements and explicit redesign authorization take precedence over obsolete restrictions in historical research documents.

No methodology document independently grants synthesis authorization.

## 2.3 Historical Baseline and Redesign Authority

N200 ISA v2.0.0 and the historical ICS55 V2 implementation are retained as historical engineering references.

They are not immutable restrictions on the authorized N200 redesign.

The redesign may modify:

- ISA definitions.
- Instruction encoding.
- Architectural state.
- Scalar execution.
- Vector execution.
- Tensor execution.
- Register architecture.
- Memory architecture.
- Data movement.
- Systolic structures.
- RTL modules.
- Microarchitecture.
- Runtime.
- Emulator.
- Compiler interfaces.
- Verification infrastructure.
- Architectural documentation.

Every modification must be traceable and independently validated.

Historical source files, reports, commits, test results, and CI evidence must remain identifiable and recoverable.

The redesign must not silently overwrite historical evidence.

A new architecture must receive a new, explicit baseline identity.

## 2.4 Design Targets Are Not Achieved Results

The N200 program establishes the following design targets:

| Parameter | Program target | Evidence required |
|---|---|---|
| Vector register width | 512 bits | RTL and functional verification |
| Vector register count | 32 architectural registers | Architectural and implementation evidence |
| Vector datapath | Full 512-bit capability | End-to-end execution evidence |
| Target frequency | 300 MHz | Timing analysis and applicable physical evidence |
| Clock period | 3.333333 ns | Explicit clock constraint and timing reports |
| PDK | ASAP7 v1.7 | Provenance and qualification evidence |
| ISA | N200 ISA v3.0.0 | Approved specification and conformance evidence |

These values define engineering objectives and architectural requirements.

They do not establish that the current RTL, synthesis output, or physical implementation already satisfies them.

## 2.5 Synthesis Authorization Boundary

The redesign authorization does not automatically authorize synthesis.

Synthesis remains NOT APPROVED until all applicable qualification requirements have been satisfied and explicit approval has been recorded.

Required qualification areas include:

1. PDK provenance and integrity.
2. License and usage-condition review.
3. Standard-cell library completeness.
4. Liberty model identification and validation.
5. Physical library and LEF consistency.
6. Technology mapping configuration.
7. Tool availability and version identification.
8. Timing constraint completeness.
9. RTL elaboration and structural checks.
10. Clock and reset definition.
11. Memory and macro dependency identification.
12. Reproducible execution environment.
13. Required verification evidence.
14. Formal synthesis-readiness review.
15. Explicit synthesis authorization.

Until approval is recorded:

- PDK acquisition and integrity audits may continue.
- Documentation and methodology work may continue.
- RTL architecture and verification work may continue.
- Non-synthesis structural analysis may continue.
- Toolchain and library qualification may continue.
- Experimental synthesis must not be represented as authorized execution.

The synthesis readiness state must remain explicitly recorded.

A missing approval must never be interpreted as implicit authorization.

# 3. Mandatory Research Execution Sequence

The N200 research program must follow the sequence below.

## Stage 0 — Architectural and Research Baseline

Establish the controlled baseline for the redesign.

Required activities:

1. Review the global N200 architectural requirements.
2. Identify the historical N200 ISA and RTL references.
3. Define the proposed N200 ISA v3.0.0 baseline.
4. Identify the complete 512-bit execution requirements.
5. Identify the 300 MHz timing objective.
6. Audit the existing RTL and software implementation.
7. Identify architectural gaps and implementation dependencies.
8. Establish versioned redesign records.
9. Preserve historical evidence.
10. Establish verification and acceptance criteria.

Stage 0 must establish what exists, what is proposed, what is implemented, and what remains unverified.

A specification statement must not be treated as proof of implementation.

## Stage A — Shared Research Infrastructure

Execute and review the following 12 shared research lines:

1. SH-01 Standard Cell Characterization.
2. SH-02 Process Corner Characterization.
3. SH-03 Voltage Scaling.
4. SH-04 Temperature Corner Evaluation.
5. SH-05 Library Characterization.
6. SH-06 Logic Synthesis Optimization.
7. SH-07 Physical Verification Infrastructure.
8. SH-08 Parasitic Extraction.
9. SH-09 Automated PPA Evaluation.
10. SH-10 Experiment Reproducibility.
11. SH-11 Regression Testing Infrastructure.
12. SH-12 Benchmark Infrastructure.

These lines establish the common experimental methodology and infrastructure required by the N200 research program.

Shared infrastructure results do not automatically validate N200-specific architecture or implementation behavior.

Each shared line must have its own configuration, evidence, acceptance criteria, and final disposition.

## Stage B — N200-Specific Research

After the applicable shared infrastructure has been established and reviewed, execute the 58 N200-specific research lines defined in `research/asap7/README.md`.

The required technical groups include:

1. Architectural and RTL baseline.
2. Scalar and vector register structures.
3. Full-width vector datapath.
4. Arithmetic and numeric formats.
5. Tensor execution.
6. Systolic architecture.
7. Memory and data movement.
8. Clock and timing architecture.
9. Power and energy.
10. Physical design.
11. Software and execution-model integration.
12. Functional and structural verification.

Every experiment must preserve its permanent research identifier and maintain traceability to the exact N200 baseline used.

## Stage C — Full-Width and Architectural Verification

The redesigned architecture must be evaluated as an integrated system.

Required verification domains include:

- Architectural state.
- ISA instruction behavior.
- Scalar execution.
- Vector register access.
- Full 512-bit vector operations.
- Lane selection and data ordering.
- Masks and tail behavior.
- Vector memory operations.
- Tensor execution.
- Systolic dataflow.
- Clock and reset behavior.
- Exceptions and illegal operations.
- Runtime and emulator compatibility.
- Compiler and instruction interfaces.
- Regression and differential conformance.

A successful isolated module test does not establish full-system architectural conformance.

## Stage D — Synthesis and Physical Evaluation

This stage is conditional on explicit synthesis authorization.

After the authorization gate is passed, the approved experimental sequence may include:

1. RTL elaboration.
2. Logic synthesis.
3. Technology mapping.
4. Area evaluation.
5. Pre-layout timing analysis.
6. Floorplanning.
7. Placement.
8. Clock-tree synthesis, where applicable.
9. Routing.
10. Parasitic extraction.
11. Post-route timing analysis.
12. Power estimation.
13. Physical verification.
14. PPA comparison and engineering review.

Each stage must preserve its own reports and configuration.

A result from an earlier stage must not be represented as a result from a later stage.

## Stage E — N200 Final Verification and Program Closure

After the 70 research lines have documented final dispositions:

- Audit experiment records.
- Verify configuration and evidence completeness.
- Review failures and blocked experiments.
- Confirm reproducibility classifications.
- Audit full-width architectural conformance.
- Review ISA v3.0.0 implementation status.
- Audit PPA and physical-design results.
- Evaluate the 300 MHz target against the available timing evidence.
- Produce the consolidated N200 research report.
- Obtain explicit final engineering approval.

Program closure must accurately identify all limitations and unresolved conditions.

## Stage F — Future N300 Research

N300 research is outside this protocol's current execution scope.

Any future N300 ASAP7 program must independently establish its architecture, PDK qualification, experiment inventory, acceptance criteria, and execution authorization.

N200 results must not be transferred as proof of N300 correctness or performance.

# 4. Experiment Identification

Every experiment must have a unique and permanent identifier.

Shared research identifiers:

- `SH-01` through `SH-12`.

N200-specific research identifiers:

- `N200-01` through `N200-58`.

An identifier must remain associated with its original research objective throughout the program.

Identifiers must be preserved across:

- Experiment specifications.
- Configuration manifests.
- Execution logs.
- Generated reports.
- Verification records.
- Reproducibility records.
- Result summaries.
- GitHub commits.
- Associated evidence and artifacts.

An identifier must never be reassigned to a different research objective.

## 4.1 Execution Attempts

Each experiment may have multiple execution attempts.

Every attempt must have an identifiable attempt number or unique run identifier.

Examples:

- `N200-18-RUN-001`
- `N200-18-RUN-002`
- `N200-18-RUN-003`

A new execution attempt must not overwrite the original record.

The permanent research identifier remains unchanged when an experiment is corrected or repeated.

Each attempt must identify:

- Source commit.
- Experiment configuration.
- Execution environment.
- Start and completion timestamps.
- Execution result.
- Evidence location.
- Relationship to previous attempts.

## 4.2 Architecture and Configuration Identity

Every experiment must identify the architecture and configuration actually evaluated.

At minimum, record:

- Architecture name.
- Architecture baseline version.
- ISA version.
- RTL revision.
- Vector width.
- Register configuration.
- Numeric formats.
- Clock target.
- PDK revision.
- Library revision.
- Experiment identifier.
- Execution attempt.

The architecture label must not be used to conceal a configuration that differs from the declared baseline.

For example, an experiment using a reduced-width datapath must not be reported as proof of full 512-bit implementation.

# 5. Pre-Execution Requirements

No experiment may enter execution until its mandatory prerequisites have been reviewed.

## 5.1 Architecture Identification

Record the architecture:

`AINeuronX N200 AI-NATIVE`

Identify:

- Exact repository.
- Branch.
- Source revision.
- Git commit hash.
- Architecture baseline.
- ISA version.
- Applicable RTL files.
- Relevant software components.
- Experiment-specific configuration.

The experiment must identify the precise source files used.

## 5.2 Baseline Preservation

The historical N200 baseline and the redesigned N200 baseline must remain distinguishable.

Mandatory rules:

- Preserve historical source and reports.
- Preserve historical commits and CI evidence.
- Identify the new architectural baseline.
- Record all experimental modifications.
- Keep each experimental variant identifiable.
- Record the original source revision.
- Preserve the relationship between the historical baseline and each redesign revision.
- Never silently replace historical evidence.

Use controlled branches, commits, or dedicated experiment directories when modifications are necessary.

A redesigned implementation may become a new approved baseline only after the applicable engineering review and approval.

## 5.3 ISA and Functional Architecture Identification

The experiment must identify the ISA specification applicable to the evaluated source.

The historical N200 ISA v2.0.0 is a reference baseline.

The proposed N200 ISA v3.0.0 is the redesign target.

The experiment must explicitly distinguish:

- Historical specification.
- Proposed specification.
- Approved specification.
- Implemented instruction behavior.
- Verified instruction behavior.
- Unimplemented or pending features.

No experiment may claim ISA v3.0.0 conformance solely because the specification exists.

Architectural changes must be versioned and traceable.

## 5.4 Full 512-Bit Vector Requirements

Any experiment evaluating the N200 vector architecture must identify whether it evaluates:

- Architectural vector width.
- Physical or synthesized datapath width.
- Register storage width.
- Read and write paths.
- Arithmetic execution width.
- Memory transfer width.
- Mask handling.
- Tail handling.
- Lane configuration.
- Numeric format.
- Runtime representation.

The intended architectural configuration is:

- 32 vector registers.
- 512 bits per vector register.
- 64 bytes per vector register.
- Lane capacity determined by the selected element width.
- Explicit lane ordering and data representation.
- Defined mask and tail semantics.
- Full-width load and store behavior.

A four-lane or 16-bit implementation must not be treated as proof of a complete 512-bit datapath.

A design that stores 512-bit registers but executes only a narrower datapath must be classified accurately.

Full-width capability requires evidence across the complete relevant execution path.

## 5.5 Frequency and Timing Requirements

The N200 target frequency is:

`300 MHz`

The corresponding nominal clock period is:

`3.333333 ns`

Every timing experiment must identify:

- Target clock frequency.
- Clock period.
- Clock definition.
- Clock uncertainty.
- Input and output delays, where applicable.
- Clock transition assumptions.
- Operating corner.
- Voltage.
- Temperature.
- Parasitic assumptions.
- Analysis stage.

The 300 MHz target is an engineering objective.

It is not an achieved operating frequency until supported by the required timing and implementation evidence.

## 5.6 Tool and Library Identification

Record all applicable tools and versions:

- RTL simulation tools.
- Elaboration tools.
- Synthesis tools.
- Static timing analysis tools.
- Physical-design tools.
- Power estimation tools.
- Formal verification tools, when applicable.
- Physical verification tools.
- Parasitic extraction tools.
- Supporting scripts and dependencies.

Also record:

- ASAP7 PDK revision.
- Standard-cell library revision.
- Liberty model and configuration.
- Physical library revision.
- Process corner definitions.
- Technology mapping files.
- Relevant rule decks.
- License and usage conditions.
- Tool execution environment.

Different tool versions must not be assumed to produce identical results.

## 5.7 Configuration Validation

Before execution, verify:

- Required input files exist.
- Library files are accessible.
- Technology mappings are valid.
- Timing constraints are available.
- Process corner definitions are identified.
- Voltage assumptions are documented.
- Temperature assumptions are documented.
- Tool configuration is complete.
- Dependencies are available.
- Required output directories are accessible.
- Source revisions are identifiable.
- Configuration manifests are complete.
- Required permissions and license conditions are satisfied.

An experiment with missing critical inputs must not enter execution.

If a required dependency is unavailable, document the condition and assign the appropriate execution and validation classifications.

## 5.8 Synthesis Readiness Review

Before any synthesis execution, the responsible engineering review must verify:

1. PDK acquisition integrity.
2. PDK provenance.
3. Library completeness.
4. Liberty model compatibility.
5. Physical library compatibility.
6. Technology mapping.
7. Toolchain availability.
8. License and usage conditions.
9. RTL elaboration.
10. Clock and reset definitions.
11. Timing constraints.
12. Memory and macro dependencies.
13. Reproducibility configuration.
14. Required verification evidence.
15. Synthesis authorization.

The synthesis readiness decision must be recorded separately from experiment execution status.

Until explicit approval is recorded, synthesis authorization remains:

`NOT APPROVED`

A successful PDK acquisition audit alone does not satisfy the complete synthesis readiness gate.

# 6. Experimental Baseline

Every experiment must identify its reference configuration.

The baseline record must contain, as applicable:

1. Architecture baseline.
2. Approved or proposed ISA version.
3. RTL revision.
4. Git commit hash.
5. Vector width and register configuration.
6. Numeric formats.
7. ASAP7 PDK revision.
8. Standard-cell library and revision.
9. Process corner.
10. Voltage assumptions.
11. Temperature assumptions.
12. Clock constraints.
13. Synthesis constraints.
14. Physical-design constraints.
15. Tool names and versions.
16. Scripts and dependencies.
17. Relevant configuration files.
18. Verification baseline.
19. Experiment identifier.
20. Execution attempt identifier.

Results must be compared against an identifiable baseline.

A comparison is invalid when relevant configuration differences are omitted.

## 6.1 N200 Target Frequency

The N200 design target is:

`300 MHz`

The nominal clock period is:

`3.333333 ns`

The research may evaluate additional operating points to characterize timing margin and design behavior.

Any additional frequency point must be identified as an experimental configuration, not as an approved operating specification.

The 300 MHz target must be evaluated under documented timing constraints and applicable operating conditions.

A timing result at synthesis or pre-layout stage must not be presented as proof of post-route timing closure.

The program must distinguish:

- Target frequency.
- Constrained frequency.
- Estimated frequency.
- Pre-layout timing feasibility.
- Post-placement timing feasibility.
- Post-route timing feasibility.
- Validated operating frequency.

No frequency claim may exceed the evidence available for its measurement stage.

## 6.2 Frequency Calculation

When frequency is derived from a measured or reported clock period, document the period and its measurement stage.

The conversion is:

\[
f_{\mathrm{MHz}}=\frac{1000}{T_{\mathrm{ns}}}
\]

For the 300 MHz target:

\[
T_{\mathrm{ns}}=\frac{1000}{300}=3.333333\ \mathrm{ns}
\]

The calculated frequency must not be represented as a measured operating frequency unless the measurement method actually supports that claim.

## 6.3 Baseline Comparability

A comparison between two experiments is valid only when the relevant differences are explicitly identified.

Compare, as applicable:

- RTL revision.
- ISA version.
- Architectural configuration.
- Vector width.
- Register count.
- Numeric formats.
- Clock constraints.
- PDK revision.
- Standard-cell library.
- Process corner.
- Voltage.
- Temperature.
- Tool versions.
- Synthesis configuration.
- Physical-design stage.
- Parasitic assumptions.
- Power activity assumptions.

When configurations differ, document whether the comparison is:

- Directly comparable.
- Comparable after normalization.
- Informational only.
- Not comparable.

Do not conceal configuration differences to create an apparent improvement.


# 7. Experiment Lifecycle and Status Model

Execution status, engineering validation result, reproducibility classification, metric availability, and authorization status are independent dimensions.

They must be recorded separately.

A single status field must not combine these different concepts.

## 7.1 Execution Status

Use only the following execution statuses:

| Status | Definition |
|---|---|
| PLANNED | Research objective defined but not prepared for execution. |
| READY | Pre-execution requirements reviewed and satisfied. |
| IN_PROGRESS | Experiment execution is underway. |
| COMPLETED | Execution and required execution documentation have finished. |

COMPLETED means that the execution activity has ended and its required records have been prepared.

It does not mean that the experiment has passed engineering validation.

## 7.2 Engineering Validation Result

Use only the following engineering validation results:

| Result | Definition |
|---|---|
| NOT_EVALUATED | Acceptance criteria have not yet been evaluated. |
| PASS | Applicable acceptance criteria have been satisfied with supporting evidence. |
| FAIL | One or more applicable acceptance criteria have not been satisfied. |
| BLOCKED | An unresolved technical or external dependency prevents completion or evaluation. |
| NOT_APPLICABLE | The validation requirement does not apply, with documented justification. |

A successful synthesis, simulation, or tool invocation does not automatically establish a PASS result.

A BLOCKED result requires a documented explanation of the blocking condition, its impact, and its disposition.

A NOT_APPLICABLE result requires a technical justification. It must not be used to conceal an unexecuted or failed experiment.

## 7.3 Reproducibility Classification

Use only the following reproducibility classifications:

| Classification | Definition |
|---|---|
| REPRODUCIBLE | An independent rerun confirms results within predefined comparison criteria. |
| PARTIALLY_REPRODUCIBLE | The procedure or results can only be reconstructed in part, with documented limitations. |
| NOT_REPRODUCIBLE | The procedure or results cannot be reconstructed as required, or critical evidence is missing. |
| NOT_TESTED | No independent reproduction attempt has been performed. |

Reproducibility must be evaluated independently of execution status and engineering validation.

A completed experiment is not automatically reproducible.

## 7.4 Metric Availability and Applicability

Individual metrics must use the following classifications where applicable:

| Classification | Definition |
|---|---|
| NOT_MEASURED | The metric applies, but it has not been measured or calculated. |
| NOT_APPLICABLE | The metric does not apply to the experiment, with a documented reason. |
| NOT_AVAILABLE | The required data, model, tool capability, or measurement capability is unavailable. |

These classifications apply to individual metrics and must not replace the experiment-level engineering validation result.

They are not numerical values.

Never replace a missing metric with zero or an inferred value.

## 7.5 Authorization Status

Authorization must be tracked independently from execution and validation.

Use the following values:

| Status | Definition |
|---|---|
| NOT_REQUESTED | No authorization request has been submitted. |
| PENDING_REVIEW | Required information has been submitted and awaits review. |
| APPROVED | Explicit authorization has been recorded for the defined scope. |
| REJECTED | Authorization was reviewed and denied. |
| REVOKED | Previously granted authorization has been withdrawn. |
| EXPIRED | Authorization is no longer valid under its defined conditions. |

Authorization must identify:

- Authorized activity.
- Repository and source revision.
- Applicable experiment or experiment group.
- PDK and library configuration.
- Toolchain.
- Approval authority.
- Approval date.
- Conditions and limitations.
- Expiration or review condition, where applicable.

Approval for one experiment does not automatically authorize unrelated experiments.

Synthesis authorization must remain NOT APPROVED until the required qualification and explicit approval are complete.

## 7.6 Required Status Separation

Every experiment record must contain separate fields for:

- Execution Status.
- Engineering Validation Result.
- Reproducibility Classification.
- Authorization Status, where applicable.
- Individual Metric Availability, where applicable.

Example:

| Field | Example value |
|---|---|
| Execution Status | COMPLETED |
| Engineering Validation Result | NOT_EVALUATED |
| Reproducibility Classification | NOT_TESTED |
| Authorization Status | APPROVED |
| Critical Path Delay | NOT_MEASURED |
| DRC Result | NOT_APPLICABLE |

This is an illustrative status combination, not a default result.

## 7.7 Architecture Implementation Status

Architectural requirements must also be tracked independently from experiment status.

Use explicit implementation classifications:

| Classification | Definition |
|---|---|
| SPECIFIED | Defined in an architectural or ISA document. |
| DESIGNED | A detailed implementation design exists. |
| IMPLEMENTED | Source code or RTL implementing the feature exists. |
| FUNCTIONALLY_VERIFIED | Functional tests support the intended behavior. |
| STRUCTURALLY_VERIFIED | Structural checks support the intended implementation. |
| SYNTHESIS_VERIFIED | Authorized synthesis evidence exists. |
| PHYSICALLY_EVALUATED | Applicable physical-design evidence exists. |
| TIMING_CLOSED | Required timing constraints are satisfied at the specified implementation stage. |
| NOT_IMPLEMENTED | No implementation exists. |
| PARTIALLY_IMPLEMENTED | Only part of the required behavior or structure exists. |
| NOT_VERIFIED | Implementation exists but required verification is incomplete. |

These classifications must not be collapsed into a single completion percentage without a documented calculation method.

A feature described in the ISA is not automatically implemented.

A module that compiles is not automatically functionally verified.

A functional simulation is not proof of synthesis or physical implementation.

# 8. Standard Experiment Procedure

Every experiment must follow the steps below.

## Step 1 — Define the Objective

Document:

- Experiment identifier.
- Research name.
- Research question.
- Technical objective.
- Expected engineering information.
- Relevant architectural component.
- Scope and limitations.
- Applicable acceptance criteria.
- Target implementation stage.

The objective must be sufficiently specific to permit an objective evaluation.

## Step 2 — Establish Inputs

Identify all input files and their revisions.

Include applicable:

- RTL files.
- ISA specifications.
- Architecture documents.
- Constraints.
- Standard-cell libraries.
- PDK files.
- Configuration files.
- Scripts.
- Dependencies.
- Verification inputs.
- Reference data.
- Historical comparison data.

## Step 3 — Validate the Environment

Verify:

- Tool availability.
- Tool versions.
- Library accessibility.
- Input integrity.
- Execution paths.
- Configuration validity.
- Dependencies.
- Required permissions.
- License conditions.
- Output storage availability.
- Source revision identity.

Record the environment validation result.

## Step 4 — Review Acceptance Criteria

Acceptance criteria must be defined before execution.

They must be measurable, relevant to the research objective, and consistent with the approved research scope.

Do not introduce undocumented thresholds after execution to justify a PASS result.

## Step 5 — Review Authorization

Confirm that the planned activity is authorized.

For synthesis and downstream physical implementation, verify the explicit synthesis authorization record.

If authorization is absent, the activity must not proceed.

Documentation, static inspection, non-synthesis analysis, and permitted verification work may continue independently.

## Step 6 — Execute the Experiment

Execute only the reviewed configuration.

Capture:

- Complete execution command or script.
- Start timestamp.
- Completion timestamp.
- Exit status.
- Standard output.
- Standard error.
- Tool-generated logs.
- Warnings.
- Errors.
- Relevant environment information.
- Source revision.
- Configuration manifest.

Do not remove warnings or errors from the original execution record.

## Step 7 — Collect Outputs

Preserve applicable outputs, including:

- Elaborated design reports.
- Netlists.
- Synthesis reports.
- Timing reports.
- Area reports.
- Power reports.
- Physical-design reports.
- Verification reports.
- Parasitic extraction reports.
- Formal verification results.
- Intermediate artifacts required for reproduction.

Preserve original tool-generated evidence whenever possible.

## Step 8 — Verify Results

Compare outputs against predefined acceptance criteria.

Investigate:

- Unexpected results.
- Tool warnings.
- Execution errors.
- Incomplete reports.
- Configuration inconsistencies.
- Timing violations.
- Functional discrepancies.
- Structural discrepancies.
- Width truncation.
- Lane-order errors.
- Memory alignment errors.
- Unavailable metrics.
- PDK or library incompatibilities.

## Step 9 — Review Evidence

Verify that the evidence is sufficient to support the engineering conclusion and permit independent review.

Confirm that the required files, reports, configurations, and execution records are identifiable.

## Step 10 — Assign Classifications

Assign the appropriate:

- Execution Status.
- Engineering Validation Result.
- Reproducibility Classification.
- Authorization Status.
- Metric availability classifications.
- Architecture implementation classifications, where applicable.

Do not infer one classification from another.

## Step 11 — Publish Documentation

Commit the experiment documentation and approved evidence to the N200 repository.

The commit must preserve traceability to the experiment identifier and source revision.

A publication or commit does not independently establish technical acceptance.

# 9. Required Experiment Record

Every experiment must maintain a structured record containing the following sections.

## A. Identification

- Experiment ID.
- Experiment name.
- Research category.
- Protocol version.
- Architecture.
- Architecture baseline version.
- ISA version.
- Repository.
- Execution date.
- Execution attempt identifier.
- Responsible engineering owner.

## B. Configuration

- Git commit hash.
- RTL revision.
- ISA version and specification revision.
- Vector width.
- Vector register count.
- Numeric formats.
- Lane configuration.
- Mask configuration.
- Memory interface configuration.
- Clock target.
- Clock period.
- ASAP7 revision.
- Standard-cell library and revision.
- Process corner.
- Voltage.
- Temperature.
- Timing constraints.
- Synthesis constraints.
- Physical-design constraints, when applicable.
- Tool names and versions.
- Scripts and dependencies.

## C. Execution

- Research objective.
- Input files.
- Dependencies.
- Execution commands.
- Environment details.
- Authorization reference, where applicable.
- Execution timestamps.
- Exit status.
- Standard output.
- Standard error.
- Warnings and errors.
- Generated artifacts.

## D. Results

Record all applicable metrics, including:

- Standard-cell area.
- Core area.
- Cell count.
- Sequential cell count.
- Combinational cell count.
- Critical path delay.
- Estimated maximum frequency.
- Setup slack.
- Hold slack.
- Dynamic power.
- Leakage power.
- Total power.
- Clock power.
- SRAM power.
- Energy per operation.
- Placement utilization.
- Routing congestion.
- Metal utilization.
- Wire delay.
- Timing violations.
- DRC results.
- LVS results.

For vector and tensor experiments, also record applicable:

- Effective datapath width.
- Register storage width.
- Number of active lanes.
- Element width.
- Operations per instruction.
- Data transfer width.
- Mask coverage.
- Tail behavior.
- Throughput.
- Latency.
- Resource utilization.

Every metric must identify its value, unit, measurement or estimation method, and applicable measurement stage.

If a metric has not been obtained, use the appropriate availability classification and document the reason.

## E. Verification

- Acceptance criteria.
- Verification method.
- Verification evidence.
- Engineering validation result.
- Reproducibility classification.
- Deviations.
- Unresolved issues.
- Limitations.
- Architecture implementation classification, where applicable.

## F. Conclusion

- Technical conclusion.
- Execution Status.
- Engineering Validation Result.
- Reproducibility Classification.
- Authorization Status, where applicable.
- Final disposition.
- Engineering reviewer.
- Review date.
- Approval record, when applicable.

Unavailable metrics must never be silently omitted when relevant to the experiment.

Estimated values must be clearly identified as estimates, including their estimation method and assumptions.

# 10. Full 512-Bit Verification Protocol

The N200 vector architecture must be evaluated as a complete 512-bit execution system.

The architectural target is 32 vector registers, each 512 bits wide.

Each register represents 64 bytes of architectural vector state.

The full-width requirement applies to the complete relevant data path, not merely to the declared register type or interface width.

## 10.1 Architectural Register Verification

Verify:

- 32 independently addressable vector registers.
- 512-bit architectural width per register.
- Correct read and write behavior.
- Defined aliasing behavior.
- Read-before-write behavior where required.
- Correct reset and initialization semantics.
- No unintended truncation.
- No unintended sign extension.
- No unintended zero extension.
- Correct register indexing.
- Correct interaction with scalar and vector state.

The test suite must exercise the complete register width.

## 10.2 Lane Configuration

The number of lanes depends on the element width.

Representative capacities for a 512-bit vector are:

| Element width | Lane capacity |
|---|---:|
| 8-bit | 64 |
| 16-bit | 32 |
| 32-bit | 16 |
| 64-bit | 8 |

The experiment must identify the actual supported formats and lane semantics.

A lane count observed in a testbench must not be assumed to represent the physical implementation without supporting RTL evidence.

## 10.3 Data Ordering

The experiment must verify:

- Architectural lane numbering.
- Byte ordering.
- Element ordering.
- Register bit numbering.
- Memory byte ordering.
- Load and store mapping.
- Cross-boundary behavior.
- Partial-vector behavior.

The defined architectural ordering must be used consistently across the ISA, RTL, runtime, emulator, compiler, and verification environment.

## 10.4 Arithmetic Coverage

Where applicable, verify:

- Integer addition and subtraction.
- Multiplication.
- Multiply-accumulate.
- Floating-point operations.
- Comparisons.
- Logical operations.
- Shift operations.
- Reductions.
- Saturation or modular behavior.
- Overflow behavior.
- Rounding behavior.
- Exception behavior.

The exact expected behavior must be derived from the applicable ISA specification.

## 10.5 Mask and Tail Coverage

Verify:

- Mask register access.
- Mask bit ordering.
- Active and inactive elements.
- Preservation of masked-off elements where specified.
- Tail handling.
- Boundary conditions.
- Full-width mask coverage.
- Partial-vector execution.
- Interaction with aliasing and destination registers.

A mask implementation must not be declared complete based solely on a narrow subset of lanes.

## 10.6 Vector Memory Coverage

Verify:

- Full-width vector loads.
- Full-width vector stores.
- Address calculation.
- Alignment requirements.
- Byte ordering.
- Memory boundary behavior.
- Partial transfers.
- Masked transfers.
- Tail transfers.
- Exceptions and invalid accesses.
- Data integrity across the complete 64-byte architectural vector.

If the implementation uses multiple internal transfers, the experiment must document the decomposition and verify that architectural behavior remains correct.

## 10.7 End-to-End Width Evidence

A full-width claim requires evidence for all applicable layers:

1. ISA definition.
2. Architectural register model.
3. RTL register storage.
4. RTL read and write paths.
5. Arithmetic datapath.
6. Mask and lane control.
7. Vector memory interface.
8. Runtime representation.
9. Emulator behavior.
10. Compiler or instruction-generation interface.
11. Functional verification.
12. Structural verification.

A mismatch between any required layer must be documented.

A 512-bit declaration alone is insufficient evidence.

# 11. PPA Measurement Rules

All PPA results must identify their measurement stage and follow the authoritative definitions in:

`research/asap7/methodology/PPA_METRICS.md`

## 11.1 Area

Report standard-cell area and core area separately.

Do not confuse:

- Synthesized standard-cell area.
- Placed standard-cell area.
- Floorplanned core area.
- Routed implementation area.

Identify the applicable stage, tool, library, and configuration.

## 11.2 Timing

Record applicable:

- Clock period.
- Target frequency.
- Critical path delay.
- Setup slack.
- Hold slack.
- Timing violations.
- Timing constraints.
- Process corner.
- Voltage.
- Temperature.
- Parasitic assumptions.
- Analysis stage.

Every timing result must identify whether it is:

- Pre-layout.
- Post-synthesis.
- Post-placement.
- Post-clock-tree synthesis.
- Post-route.
- Post-parasitic extraction.
- Another explicitly documented stage.

Do not present pre-layout timing as post-layout timing.

A 300 MHz timing claim requires the applicable clock constraint and supporting timing evidence.

## 11.3 Power

Separate applicable:

- Dynamic power.
- Leakage power.
- Clock power.
- SRAM power.
- Total estimated power.

Document:

- Activity assumptions.
- Simulation activity files, when used.
- Voltage.
- Temperature.
- Operating conditions.
- Power estimation tool and version.
- Estimation stage.

Do not represent estimated power as measured silicon power.

## 11.4 Energy

Every energy-per-operation result must identify:

- The operation being evaluated.
- The number of operations.
- Measurement or estimation interval.
- Power model.
- Activity assumptions.
- Operating conditions.
- Calculation method.
- Unit.

Energy comparisons are invalid when operating assumptions differ unless an explicit normalization methodology is documented.

## 11.5 Physical Design

Report applicable:

- Floorplanning.
- Placement quality.
- Placement utilization.
- Clock-tree implementation.
- Routing completion.
- Congestion.
- Wire delay.
- Parasitic extraction.
- Cell density.
- Buffer insertion.
- DRC results.
- LVS results.

A synthesis result must never be presented as completed physical implementation.

A physical verification claim requires corresponding reports and identifiable design inputs.

# 12. Acceptance Criteria

Every experiment must define acceptance criteria before execution.

Acceptance criteria must be:

- Technically measurable.
- Relevant to the experiment objective.
- Consistent with the applicable architecture baseline.
- Supported by an identified verification method.
- Traceable to the experiment configuration.
- Appropriate to the implementation stage.

Examples of required evidence:

| Research type | Required acceptance evidence |
|---|---|
| Library characterization | Identified library, models, configuration, and characterization reports. |
| RTL elaboration | Source revision, elaboration logs, and structural results. |
| RTL synthesis | Explicit authorization, successful synthesis, netlist, execution logs, and area report. |
| Logic optimization | Identifiable baseline, optimization configuration, and comparative reports. |
| Arithmetic | Functional verification and applicable implementation reports. |
| Register architecture | Functional and structural verification. |
| 512-bit vector datapath | End-to-end full-width functional and structural evidence. |
| Memory | Applicable functional, structural, and characterization evidence. |
| Systolic arrays | Correctness evidence and applicable implementation reports. |
| Timing | Complete constraints, analysis configuration, and timing reports. |
| Power | Documented assumptions, activity information, and power reports. |
| Physical design | Applicable implementation, routing, DRC, and LVS evidence. |
| Reproducibility | Independent rerun and documented comparison against predefined criteria. |

Numeric thresholds must be defined in the individual experiment specification or approved research plan.

No undocumented threshold may be introduced after execution to justify a PASS result.

A successful tool exit code alone is insufficient for acceptance.

## 12.1 PASS Requirements

An experiment may receive PASS only when:

1. Applicable acceptance criteria were defined before execution.
2. The required execution was completed.
3. The configuration is identifiable.
4. Required results and evidence are available.
5. Verification supports the stated conclusion.
6. Applicable reproducibility requirements have been evaluated.
7. The engineering review has been documented.
8. The result does not exceed the evidence scope.
9. Required authorization was valid for the executed activity.

A PASS result applies only to the experiment scope, configuration, and evidence reviewed.

It does not automatically approve a new architecture, a different configuration, or a broader performance claim.

## 12.2 FAIL Requirements

Assign FAIL when one or more applicable acceptance criteria are not satisfied.

Document:

- Failed criterion.
- Observed result.
- Expected result.
- Supporting evidence.
- Failure stage.
- Known or suspected cause.
- Corrective action, if defined.

A failure must remain visible in the experiment history.

## 12.3 BLOCKED Requirements

Assign BLOCKED when an unresolved dependency prevents execution, verification, or evaluation.

Document:

- Blocking condition.
- Affected activity.
- Required dependency.
- Impact.
- Responsible action.
- Current disposition.

BLOCKED must not be used to conceal an observed failure.


# 13. Reproducibility Requirements

Every experiment must follow:

`research/asap7/methodology/REPRODUCIBILITY.md`

The reproducibility record must identify:

- Source commit.
- Architecture baseline.
- RTL revision.
- ISA specification revision.
- Tool versions.
- Library revisions.
- PDK revision.
- Constraints.
- Scripts.
- Environment configuration.
- Execution commands.
- Input artifacts.
- Output artifacts.
- Integrity information.
- Comparison criteria.
- Authorization reference, where applicable.

Where deterministic execution is supported, an independent rerun must produce equivalent results according to the predefined comparison criteria.

Where tools introduce nondeterminism, document:

- The source of nondeterminism.
- The expected variation.
- The comparison method.
- The observed variation.
- Its impact on the engineering conclusion.

Differences between repeated runs must be investigated when they affect the result or its interpretation.

A reproducibility classification must never be inferred from execution status alone.

A reproducibility claim requires evidence of the actual reproduction activity.

## 13.1 Independent Reproduction

An independent reproduction must identify:

1. Original experiment identifier.
2. Original execution attempt.
3. Original source commit.
4. Original configuration manifest.
5. Reproduction source commit.
6. Reproduction environment.
7. Reproduction tool versions.
8. Input integrity checks.
9. Execution commands.
10. Result comparison.
11. Observed differences.
12. Final reproducibility classification.

An independent reproduction must not silently modify the original configuration.

Any necessary deviation must be documented and evaluated for its impact on comparability.

## 13.2 Reproduction of Architectural Behavior

For architectural and functional experiments, reproduction must verify the relevant behavior rather than merely rerunning a build command.

For full-width vector experiments, the reproduction must cover the applicable 512-bit behavior, including:

- Register access.
- Lane ordering.
- Arithmetic operations.
- Mask behavior.
- Tail behavior.
- Memory transfers.
- Boundary conditions.
- Expected results.

A reproduction that tests only a narrow subset must be classified according to the actual coverage obtained.

## 13.3 Reproduction of PPA Results

PPA reproduction must preserve or explicitly identify:

- PDK revision.
- Library revision.
- Tool version.
- Tool configuration.
- Constraints.
- Process corner.
- Voltage.
- Temperature.
- Source revision.
- Implementation stage.
- Parasitic assumptions.
- Activity assumptions, where applicable.

If the exact environment cannot be reproduced, document the deviation and classify the result accordingly.

A result obtained with a different library, tool version, or implementation stage must not be presented as an exact reproduction without a justified comparison methodology.

# 14. Failure Management

When an experiment fails:

1. Preserve the original logs.
2. Preserve generated artifacts.
3. Record the failure condition.
4. Identify the failing stage.
5. Identify the affected acceptance criteria.
6. Determine whether the cause is architectural, RTL-related, environmental, configuration-related, library-related, tool-related, or verification-related.
7. Document corrective actions.
8. Execute a new controlled run after correction.
9. Maintain traceability to the original failed run.
10. Record the final engineering disposition.

Never overwrite failed evidence with successful results.

A corrected experiment must retain its original research identifier while distinguishing each execution attempt.

A failed experiment must not be silently converted to PASS.

A PASS after correction requires new supporting evidence, evaluation against the original or formally revised acceptance criteria, and documented engineering review.

Changes to acceptance criteria must be justified, versioned, and approved. They must not be used retroactively to conceal an unfavorable result.

## 14.1 Failure Categories

Use a documented failure category where possible:

| Category | Description |
|---|---|
| ARCHITECTURAL | The architecture or specification does not satisfy its intended requirements. |
| ISA | Instruction definition, encoding, or semantics are incorrect or incomplete. |
| RTL | RTL implementation contains functional or structural defects. |
| WIDTH | Required data width is truncated, reduced, or incorrectly propagated. |
| FUNCTIONAL | Observed behavior differs from expected behavior. |
| TIMING | Applicable timing requirements are not satisfied. |
| POWER | Applicable power acceptance criteria are not satisfied. |
| PHYSICAL | Physical-design or verification criteria are not satisfied. |
| PDK | PDK or library dependency is missing, invalid, or incompatible. |
| TOOLCHAIN | Tool execution or configuration prevents valid evaluation. |
| ENVIRONMENT | Required execution environment is unavailable or inconsistent. |
| REPRODUCIBILITY | Required results cannot be independently reconstructed. |
| DOCUMENTATION | Required evidence or configuration records are incomplete. |

A failure may have more than one contributing category.

## 14.2 Failure Versus Blocking Condition

A failure represents an observed unmet criterion.

A blocking condition represents an unresolved dependency that prevents the required evaluation.

Do not use BLOCKED when the experiment has already demonstrated a failed acceptance criterion.

If an experiment has both an observed failure and an additional blocking condition, preserve both facts in the record.

## 14.3 Corrective Runs

A corrective run must:

- Preserve the original attempt.
- Identify the correction.
- Identify changed files.
- Identify the new source revision.
- Explain the reason for the change.
- Preserve original acceptance criteria or formally approve a revision.
- Record the new execution environment.
- Generate new evidence.
- Receive a separate engineering review.

The original failed result remains part of the permanent experiment history.

# 15. Architectural Change Control

The N200 redesign is authorized to modify the historical architecture, ISA, RTL, and associated software components.

This authorization must be exercised through controlled engineering changes.

Relevant changes include:

- ISA modifications.
- Instruction encoding changes.
- Architectural register changes.
- Vector width changes.
- Scalar execution changes.
- Vector execution changes.
- Tensor execution changes.
- Memory architecture changes.
- Systolic architecture changes.
- Clock and reset architecture changes.
- RTL modifications.
- Runtime modifications.
- Emulator modifications.
- Compiler interface changes.
- Timing constraint changes.
- Synthesis constraint changes.
- PDK revisions.
- Library revisions.
- Tool upgrades.
- Voltage assumptions.
- Temperature assumptions.
- Clock configurations.
- Scripts.
- Dependencies.
- Physical-design configurations.
- Verification configurations.

## 15.1 Change Record

Every material architectural or implementation change must identify:

- Change identifier.
- Affected component.
- Original baseline.
- Proposed baseline.
- Reason for the change.
- Technical objective.
- Affected specifications.
- Affected source files.
- Expected impact.
- Verification plan.
- Acceptance criteria.
- Review status.
- Approval status.
- Resulting commit.

## 15.2 ISA Version Control

The historical N200 ISA v2.0.0 must remain identifiable as a historical specification.

The proposed N200 ISA v3.0.0 is the redesign baseline under development.

ISA v3.0.0 must receive explicit specification version control.

The following must be independently traceable:

- Instruction definitions.
- Instruction encodings.
- Architectural state.
- Execution semantics.
- Exceptions.
- Memory behavior.
- Vector behavior.
- Tensor behavior.
- Compatibility rules.
- Verification coverage.

A change to instruction semantics must not be treated as a documentation-only change.

Any implementation claiming conformance must identify the exact ISA revision and demonstrate the applicable behavior.

## 15.3 RTL Baseline Control

The redesign may modify existing RTL or introduce new modules.

Every new RTL baseline must identify:

- Source commit.
- Module inventory.
- Interface definitions.
- Clock domains.
- Reset behavior.
- Parameter configuration.
- Data widths.
- Dependencies.
- Verification status.

A module may be structurally present without being functionally complete.

A functional implementation may exist without being synthesis-qualified.

The implementation status must reflect the actual evidence.

## 15.4 512-Bit Change Control

Any change affecting the 512-bit architectural path must be reviewed across all relevant layers.

The review must consider:

- Register storage.
- Register access.
- Datapath width.
- Lane configuration.
- Arithmetic units.
- Mask generation.
- Tail handling.
- Memory interface.
- Data movement.
- Pipeline boundaries.
- Runtime representation.
- Emulator representation.
- Compiler interfaces.
- Verification coverage.

A width reduction introduced for an experiment must be identified as an experimental configuration.

It must not silently replace the 512-bit architectural target.

## 15.5 Frequency and Timing Change Control

The 300 MHz target must remain identifiable as the N200 design objective unless formally revised.

Any change to:

- Clock period.
- Clock uncertainty.
- Clock architecture.
- Timing constraints.
- Pipeline structure.
- Operating corner.
- Voltage.
- Temperature.

must be recorded.

A change in timing constraints must not be used to conceal an unmet timing objective.

Any proposed change to the target must include engineering justification and an explicit review record.

## 15.6 Experimental Variant Management

When a change affects result comparability, identify the new configuration and explain the difference.

Experimental improvements must not silently replace the approved architectural baseline.

Any experiment using a modified RTL variant must identify:

- The original baseline.
- The modification.
- The reason for the modification.
- The affected files.
- The resulting commit.
- The expected impact.
- The approval status.
- The verification evidence.

An experimental variant must not be represented as the approved N200 implementation.

# 16. PDK, Library, and Toolchain Integrity

ASAP7 is used as a predictive research platform.

Its results must be interpreted within the limitations of the PDK, models, libraries, tools, and documented assumptions.

ASAP7 v1.7 must be identified by its exact provenance and source revision.

The research record must preserve:

- Upstream repository.
- Pinned commit.
- Submodule revisions.
- Acquisition method.
- Acquisition audit version.
- Manifest version.
- File integrity information.
- Library inventory.
- License-related findings.
- Toolchain configuration.
- Qualification status.

## 16.1 PDK Provenance

Every experiment using ASAP7 must identify the exact PDK revision.

Do not rely only on a version label.

The experiment record must identify the source commit and the relevant submodule revisions.

Where files are copied, transformed, or generated, preserve the relationship to the original PDK source.

## 16.2 Library Qualification

Before a library is used in an authorized synthesis experiment, verify:

- Library identity.
- Library revision.
- Supported process corner.
- Operating voltage.
- Operating temperature.
- Timing model.
- Power model.
- Physical abstracts.
- Cell naming consistency.
- Technology mapping compatibility.
- Required macro availability.
- Model integrity.

A library file existing in the repository does not prove that it is valid for the intended flow.

## 16.3 License and Usage Conditions

The research team must review applicable license and usage conditions before executing tools or redistributing artifacts.

Record:

- License or usage document.
- Relevant restrictions.
- Applicable tool or library.
- Review status.
- Required approval.
- Redistribution limitations.

Do not assume that an acquired file is automatically authorized for every use.

## 16.4 Toolchain Qualification

Identify and validate the toolchain required for each experiment.

The qualification record must include:

- Tool name.
- Tool version.
- Installation or execution source.
- Relevant configuration.
- Required dependencies.
- Supported input formats.
- Supported output formats.
- Known limitations.
- Reproduction instructions.

Different tools may produce different results even with identical source inputs.

## 16.5 Predictive PDK Limitations

ASAP7 research results must not be presented as proof of commercial silicon performance.

The research must distinguish:

- Predictive library data.
- Tool-generated estimates.
- Pre-layout results.
- Post-layout estimates.
- Physical verification results.
- Actual measured silicon data, if such data ever becomes available.

No actual silicon measurement may be claimed without corresponding physical hardware and measurement evidence.

# 17. Evidence Management

All experiment evidence must be stored under the N200 ASAP7 research directory or in an explicitly documented external artifact-storage location.

Recommended organization:

```text
research/
└── asap7/
    ├── README.md
    ├── methodology/
    │   ├── EXPERIMENT_PROTOCOL.md
    │   ├── PPA_METRICS.md
    │   └── REPRODUCIBILITY.md
    ├── shared/
    │   ├── libraries/
    │   ├── process_corners/
    │   ├── synthesis/
    │   └── verification/
    ├── n200/
    │   ├── architecture/
    │   ├── isa/
    │   ├── rtl/
    │   ├── logic/
    │   ├── registers/
    │   ├── vector/
    │   ├── tensor/
    │   ├── arithmetic/
    │   ├── systolic/
    │   ├── memory/
    │   ├── timing/
    │   ├── power/
    │   └── physical_design/
    └── results/
        └── n200/
```

Evidence must be organized by experiment identifier and execution attempt.

Preserve original tool reports whenever possible.

Generated reports must not be edited to conceal:

- Warnings.
- Errors.
- Violations.
- Failed checks.
- Unfavorable results.
- Missing measurements.
- Configuration differences.

## 17.1 Evidence Identity

Every evidence artifact must identify, as applicable:

- Artifact identifier.
- Original filename.
- Experiment identifier.
- Execution attempt.
- Source commit.
- Creation date.
- File size.
- Integrity hash.
- Tool or generator.
- Configuration.
- Storage location.

## 17.2 External Artifact Storage

Large generated artifacts may be stored outside Git when technically necessary.

In that case, record:

- Artifact identifier.
- Original filename.
- Storage location.
- File size, when available.
- Integrity hash.
- Creation date.
- Associated experiment and execution attempt.
- Retrieval procedure.

An external artifact is not considered traceable if its identity or retrieval location cannot be established.

## 17.3 Evidence Preservation

Original evidence must be immutable after collection.

Corrections or annotations must be stored as separate records.

If an artifact is regenerated, preserve the original artifact and identify the new version.

A report must not be edited to make a failed run appear successful.

## 17.4 Evidence Completeness

Before assigning final engineering validation, verify that:

- Required inputs are identified.
- Source revision is known.
- Configuration is complete.
- Execution logs are preserved.
- Relevant outputs are available.
- Acceptance criteria are recorded.
- Verification evidence is linked.
- Missing metrics are classified.
- Limitations are documented.
- The conclusion is supported by the evidence.

# 18. Git and Version Control

All research documentation must be version-controlled.

Every result must be traceable to the corresponding source revision.

Git commits should identify the relevant experiment ID.

Recommended commit message format:

`research(asap7): document N200-XX experiment results`

For shared research:

`research(asap7): document SH-XX experiment results`

Methodology updates should identify the affected document and version.

Example:

`research(asap7): update experiment protocol to v3.0.0`

Architectural changes and experiment-result documentation should remain distinguishable in Git history.

Git history must preserve the distinction between:

- Historical baseline.
- Proposed architectural baseline.
- Approved architectural baseline.
- Experimental modifications.
- Execution records.
- Verification evidence.
- Reproducibility evidence.
- Final research conclusions.

The committed files must remain consistent with the experiment records and referenced artifacts.

## 18.1 Commit Traceability

Each experiment record must identify the commit containing:

- Its experiment specification.
- Its execution configuration.
- Its reports.
- Its verification evidence.
- Its final disposition.

If evidence is stored externally, the commit must contain the corresponding artifact metadata and integrity references.

## 18.2 Methodology Versioning

A methodology update must identify:

- Previous version.
- New version.
- Reason for update.
- Affected sections.
- Compatibility impact.
- Effective date or commit.
- Review status.

Existing experiment records must retain the protocol version under which they were executed.

An update to the protocol must not retroactively change the meaning of historical results.


# 19. Engineering Review and Approval

An experiment can receive final PASS only after review of:

1. Research objective.
2. Configuration validity.
3. Source revision.
4. Architecture baseline.
5. ISA version.
6. Execution logs.
7. Result completeness.
8. Acceptance criteria.
9. Verification evidence.
10. Reproducibility classification.
11. Documented limitations.
12. Authorization validity.
13. Final technical conclusion.

The approval record must identify:

- Reviewer.
- Decision.
- Review date.
- Experiment identifier.
- Execution attempt.
- Supporting evidence.
- Outstanding limitations, if any.
- Applicable protocol version.

An experiment-level approval does not automatically establish program-level approval.

Program-level approval requires a separate audit of the complete N200 research inventory.

## 19.1 Engineering Review Independence

The reviewer must evaluate whether the evidence actually supports the stated conclusion.

The review must distinguish:

- Specification completeness.
- Implementation completeness.
- Functional correctness.
- Structural correctness.
- Synthesis readiness.
- Synthesis results.
- Timing results.
- Physical-design results.
- Reproducibility.

A reviewer must not approve a broader claim than the experiment supports.

## 19.2 Approval Scope

Every approval must identify its scope.

Examples:

- Approval of an experiment specification.
- Approval of a functional verification result.
- Approval of a structural verification result.
- Approval of PDK qualification.
- Approval of synthesis readiness.
- Authorization to execute synthesis.
- Approval of a physical-design result.
- Approval of an architectural baseline.

These approvals are not interchangeable.

Approval of a document does not automatically authorize execution.

Approval of synthesis readiness does not automatically authorize every possible synthesis configuration.

Authorization must remain limited to its recorded scope.

# 20. Synthesis Authorization and Execution Gate

Synthesis is a controlled research activity.

The N200 architectural redesign may proceed without synthesis authorization, but synthesis and downstream implementation activities must remain blocked until the required gate is passed.

## 20.1 Required Gate Conditions

The synthesis authorization review must confirm:

1. PDK provenance is established.
2. PDK integrity is verified.
3. Required libraries are available.
4. Liberty models are identified and qualified.
5. Physical abstracts are identified and qualified.
6. Technology mapping is configured.
7. License and usage conditions are reviewed.
8. Toolchain versions are recorded.
9. Toolchain execution is reproducible.
10. RTL elaboration and structural checks are complete.
11. Clock and reset definitions are documented.
12. Timing constraints are complete.
13. Memory and macro dependencies are identified.
14. Relevant functional verification is available.
15. The source revision is frozen for the authorized experiment.
16. The experiment configuration is complete.
17. The authorization decision is explicitly recorded.

Any unresolved critical dependency must be documented.

A missing qualification item must not be treated as implicitly satisfied.

## 20.2 Synthesis Readiness Record

The readiness record must contain:

| Field | Required information |
|---|---|
| Readiness ID | Unique review identifier |
| Source commit | Exact RTL revision |
| Architecture baseline | N200 architecture revision |
| ISA revision | Applicable specification |
| PDK revision | Exact ASAP7 revision |
| Library revision | Qualified library identity |
| Toolchain | Tool names and versions |
| Constraints | Reviewed timing and synthesis constraints |
| Verification | Applicable verification evidence |
| License review | Review result and references |
| Outstanding issues | All unresolved dependencies |
| Readiness decision | READY or NOT_READY |
| Authorization | Explicit decision and scope |
| Reviewer | Responsible engineering authority |
| Review date | Recorded date |

## 20.3 Authorization States

The program must distinguish:

- `NOT_APPROVED`
- `PENDING_REVIEW`
- `APPROVED`
- `REJECTED`
- `REVOKED`

The current program authorization baseline remains:

`SYNTHESIS AUTHORIZATION: NOT APPROVED`

This state may change only through an explicit, documented engineering approval.

## 20.4 Activities Permitted Before Authorization

The following activities may continue when their own dependencies and permissions are satisfied:

- Architectural documentation.
- ISA development.
- RTL design.
- RTL static inspection.
- Non-synthesis structural analysis.
- Functional simulation.
- Differential verification.
- Formal verification, where available.
- PDK acquisition and integrity audits.
- Library inventory.
- Toolchain qualification.
- Timing methodology preparation.
- Experiment manifest preparation.
- CI infrastructure development.
- Documentation and reproducibility work.

These activities must not be misrepresented as authorized synthesis or physical implementation.

## 20.5 Activities Requiring Authorization

The following activities require the applicable explicit authorization:

- Technology-mapped RTL synthesis.
- Synthesis-driven optimization experiments.
- Floorplanning based on synthesized implementation.
- Placement.
- Clock-tree synthesis.
- Routing.
- Parasitic extraction.
- Post-route timing evaluation.
- Physical verification of an implementation.
- PPA claims derived from those implementation stages.

Authorization must be verified before execution.

# 21. N200 Program Closure

The N200 ASAP7 research program can be closed only after all 70 authorized research lines have documented final dispositions.

Required closure conditions:

- All 12 shared research lines have documented execution and final dispositions.
- All 58 N200-specific research lines have documented execution and final dispositions.
- Required experiment evidence is preserved.
- Configurations and tool versions are traceable.
- Reproducibility has been evaluated.
- Failed items have formal dispositions.
- Blocked items have formal dispositions.
- NOT_APPLICABLE classifications have documented technical justification.
- Applicable acceptance criteria have been evaluated.
- Architectural changes have traceable review records.
- ISA v3.0.0 implementation status is documented.
- Full-width vector verification status is documented.
- PPA and timing conclusions have been audited.
- The 300 MHz target has been evaluated against the available timing evidence.
- Applicable physical-design results have been reviewed.
- Synthesis authorization history is documented.
- The consolidated final engineering report is complete.
- Explicit final engineering approval is recorded.

## 21.1 Closure Does Not Require Artificial PASS Results

Every research line must have a documented final disposition.

A research line does not automatically need to receive PASS to be included in the closure audit.

However:

- FAIL must remain FAIL unless a corrected and reviewed execution provides valid new evidence.
- BLOCKED must remain visible until its blocking condition is resolved or formally dispositioned.
- NOT_APPLICABLE requires technical justification and review.
- NOT_MEASURED and NOT_AVAILABLE must remain explicit metric classifications where applicable.
- Missing evidence must never be represented as successful validation.
- An unexecuted experiment must not be represented as completed engineering validation.

A program closure decision must accurately describe all remaining limitations, failures, and unresolved conditions.

Formal closure must not be interpreted as proof that every experiment passed.

## 21.2 Full-Width Architectural Completion

The final N200 report must explicitly evaluate whether the 512-bit architectural target has been achieved.

The evaluation must distinguish:

1. Architectural specification.
2. RTL implementation.
3. Register storage width.
4. Datapath width.
5. Arithmetic execution width.
6. Lane and mask behavior.
7. Memory transfer behavior.
8. Runtime and emulator representation.
9. Functional verification.
10. Structural verification.
11. Synthesis evidence, if authorized.
12. Physical implementation evidence, if available.

A partial implementation must be reported as partial.

A 512-bit architectural specification must not be described as a fully implemented 512-bit processor without supporting evidence.

## 21.3 300 MHz Target Evaluation

The final report must evaluate the 300 MHz design target using the available evidence.

The report must distinguish:

- Target frequency.
- Constrained frequency.
- Pre-layout timing feasibility.
- Post-synthesis timing.
- Post-placement timing.
- Post-route timing.
- Timing closure status.
- Validated operating frequency.

A 3.333333 ns constraint alone does not demonstrate timing closure.

A calculated frequency alone does not establish a validated operating frequency.

If the target is not achieved, document:

- Failing paths or timing groups.
- Relevant constraints.
- Analysis stage.
- Operating corner.
- Setup and hold results.
- Known causes.
- Corrective actions.
- Remaining limitations.

## 21.4 Final Research Report

The consolidated report must include:

- Program scope and methodology.
- The 70 research-line inventory.
- Historical and redesigned architecture baselines.
- ISA version and implementation status.
- Experiment execution and validation summaries.
- Configuration and tool information.
- PDK provenance and qualification.
- Synthesis authorization status.
- RTL and structural results.
- Full-width vector verification results.
- Register and memory characterization.
- Arithmetic characterization.
- Tensor execution results.
- Systolic architecture results.
- Synthesis results, where authorized.
- Area results.
- Timing and frequency analysis.
- Power and energy estimates.
- Physical-design evidence, where available.
- Reproducibility results.
- Failed and blocked experiment dispositions.
- Measurement limitations.
- Final engineering conclusions.
- Explicit approval record.

The report must distinguish experimental evidence from assumptions, estimates, and unavailable data.

## 21.5 N300 Authorization Boundary

N300 ASAP7 research is outside the authorization scope of this protocol.

The completion of N200 research does not automatically authorize N300 execution.

N300 requires:

1. Its own architecture baseline.
2. Its own ISA baseline.
3. Its own PDK and library qualification.
4. Its own experiment inventory.
5. Its own acceptance criteria.
6. Its own verification evidence.
7. Its own synthesis authorization.
8. Its own engineering review.

N200 results must not be transferred to N300 as proof of correctness or performance.

# 22. Research Integrity Rules

The following rules are mandatory:

1. Never fabricate measurements.
2. Never infer PASS from a successful tool invocation alone.
3. Never conceal warnings or errors.
4. Never compare incompatible configurations without disclosure.
5. Never confuse estimated PPA with measured silicon performance.
6. Never claim physical verification without corresponding evidence.
7. Never claim full 512-bit implementation based solely on a specification or interface declaration.
8. Never claim ISA conformance without applicable verification evidence.
9. Never present an experimental RTL variant as the approved architectural baseline.
10. Never substitute zero for a missing measurement.
11. Never classify an unavailable measurement as NOT_APPLICABLE without technical justification.
12. Never infer reproducibility from a successful original execution.
13. Never overwrite failed evidence with successful results.
14. Never conceal architectural or implementation deviations.
15. Never claim 300 MHz timing closure without the applicable timing evidence.
16. Never treat a clock constraint as proof of achieved frequency.
17. Never treat PDK acquisition as proof of synthesis readiness.
18. Never treat synthesis readiness as automatic synthesis authorization.
19. Never execute activities outside their approved authorization scope.
20. Never present predictive ASAP7 results as proof of commercial silicon performance.
21. Never transfer N200 results to N300 as proof of N300 correctness or performance.
22. Never use historical ICS55 V2 restrictions to silently invalidate the explicitly authorized N200 redesign.
23. Never delete or conceal historical evidence as part of architectural migration.
24. Never change acceptance criteria retroactively to conceal an unfavorable result.
25. Never claim engineering completion beyond what the evidence demonstrates.

# 23. Document Maintenance

This protocol must evolve with the N200 research program through controlled, versioned updates.

Every update must identify:

- Protocol version.
- Previous version.
- New version.
- Update date.
- Reason for change.
- Affected sections.
- Architectural impact.
- Methodological impact.
- Compatibility considerations.
- Review status.

Experiment records must preserve the protocol version used at the time of execution.

A later protocol version does not retroactively modify the validity or meaning of historical experiment records.

Changes affecting acceptance criteria must be reviewed before being applied to new experiments.

Changes affecting synthesis authorization must receive explicit governance review.

The protocol must remain consistent with:

- N200 global architecture requirements.
- N200 ASAP7 master plan.
- N200 ISA specification.
- PPA metrics methodology.
- Reproducibility methodology.
- Research inventory and execution governance.

If any governing document becomes inconsistent, the affected activity must be paused until the inconsistency is resolved.

# 24. Final Protocol Principle

Every ASAP7 result must be traceable, reproducible, technically justified, and independently reviewable.

The objective is not merely to execute 70 experiments.

The objective is to establish a complete, auditable, and defensible engineering evidence base for the redesigned AINeuronX N200 AI-NATIVE architecture.

The research must demonstrate, rather than assume:

- Correct architectural behavior.
- Complete 512-bit vector execution.
- Consistent ISA and RTL implementation.
- Reliable memory and data movement.
- Verified scalar, vector, tensor, and systolic behavior.
- Reproducible engineering results.
- Valid PDK and library usage.
- Measured or estimated PPA with clearly identified methodology.
- Timing feasibility against the 300 MHz design target.
- Physical implementation quality, where authorized and supported by evidence.

The N200 redesign is not constrained to preserve obsolete implementation limitations.

It is constrained by engineering correctness, traceability, reproducibility, explicit authorization, and demonstrated results.

The historical N200 ISA v2.0.0 and ICS55 V2 implementation remain preserved as historical references.

The proposed N200 ISA v3.0.0 and the full 512-bit architecture define the redesign direction, subject to specification control, implementation, verification, and approval.

The 300 MHz target remains an engineering objective until the applicable timing and physical-design evidence demonstrates its achievement.

ASAP7 remains a predictive research platform. Its results must be reported within the limitations of its models, libraries, tools, and assumptions.

Synthesis and downstream implementation must not begin until the required qualification gate has been passed and explicit authorization has been recorded.

The final objective is a technically defensible, fully verified, and evidence-driven N200 AI-NATIVE architecture prepared for the next stages of engineering development.

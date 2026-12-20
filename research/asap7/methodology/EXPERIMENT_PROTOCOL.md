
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

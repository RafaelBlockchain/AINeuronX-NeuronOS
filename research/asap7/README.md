AINeuronX N200 AI-NATIVE — ASAP7 Research Program

Document: "research/asap7/README.md"
Document Version: 1.3.0
Architecture: AINeuronX N200 AI-NATIVE
Technology Research Platform: ASAP7 Predictive 7nm FinFET PDK
N200 Research Scope: 12 Shared Research Lines + 58 N200-Specific Research Lines
Future N300 Research Scope: 36 N300-Specific Research Lines + Independent Validation of 12 Shared Research Lines
Program Status: N200 Research Preparation and Execution

---

1. Purpose

This directory contains the experimental research, characterization, synthesis, timing analysis, power estimation, and physical-design evaluation program for the AINeuronX N200 AI-NATIVE architecture using the ASAP7 predictive 7nm FinFET Process Design Kit (PDK).

The primary objective is to establish a technically rigorous, reproducible, evidence-based engineering evaluation of the N200 architecture while preserving its approved ISA, functional architecture, and RTL implementation.

The ASAP7 platform is used strictly for predictive research and experimental evaluation.

Results obtained using this PDK do not establish that the design has been manufactured in silicon, qualified by a production foundry, or validated for commercial production.

This README defines:

- Program scope.
- Research inventory.
- Architecture-specific execution sequence.
- Shared research methodology.
- N200 and future N300 research boundaries.
- Repository organization.
- Experiment status conventions.
- Research governance and final acceptance requirements.

Detailed experimental procedures, PPA measurement rules, and reproducibility requirements are maintained in their respective methodology documents.

2. Repository Scope and Independence

This program belongs to the N200 AI-NATIVE GitHub repository.

AINeuronX maintains independent architecture projects:

- N200 AI-NATIVE: Current and exclusive ASAP7 research priority.
- N300 AI-CONCURRENT: Future architecture-specific research program in its independent repository.

The following separation rules are mandatory:

- N200 implementation files and research results belong exclusively to the N200 repository.
- N300 implementation files and research results belong exclusively to the N300 repository.
- N200 experiment results must not be represented as N300 validation.
- N300 experiment results must not be represented as N200 validation.
- Repository-specific workflows and experimental evidence must remain independent.
- Shared methodologies may be reused without merging architecture-specific results.
- Each architecture must maintain its own execution records, configurations, evidence, reports, and engineering approvals.

The N200 repository is the initial development and validation environment for the 12 shared research lines.

The future N300 repository must establish its own independent research environment when its execution phase is formally authorized.

No N300 implementation files, experiment results, or repository workflows are to be merged into this N200 research program.

3. Research Inventory

The complete research inventory contains 106 unique research-line identifiers.

Research group| Unique research lines| Initial execution priority
Shared research lines| 12| First, within N200
N200 AI-NATIVE-specific| 58| After shared lines
N300 AI-CONCURRENT-specific| 36| Future, after N200 closure
Total unique research lines| 106| Sequential

The current authorized N200 research scope consists of:

- 12 shared research lines.
- 58 N200-specific research lines.
- 70 unique research lines in the N200 phase.

The 36 N300-specific research lines are excluded from current execution authorization.

The 12 shared lines are architecture-reusable research definitions, not universally approved results.

Their execution in N200 does not automatically validate their applicability or results in N300.

When the N300 phase begins, the 12 shared lines must be independently executed or validated in the N300 architecture context, with their own configurations, evidence, and dispositions.

For clarity:

- Unique research-line inventory: 106.
- N200 architecture-context assignments: 70.
- Future N300 architecture-context assignments: 48 (36 N300-specific and 12 shared).
- Total planned architecture-context assignments across both phases: 118.

These figures describe research-line assignments by architecture. They do not represent the number of individual experiment runs, tool invocations, or generated reports.

4. Official Execution Sequence

The execution sequence is mandatory.

No phase may be skipped, reordered, or considered approved merely because another phase has completed.

Phase 1 — Shared Research Lines: Initial N200 Execution

Execute the 12 shared research lines first, within the N200 repository.

These lines establish common experimental methodology, library characterization, process-corner assumptions, synthesis infrastructure, physical-verification infrastructure, and reproducibility procedures.

The shared infrastructure must produce documented evidence suitable for use by the N200 research program.

Each shared research line must be developed, documented, executed, and validated in the N200 context.

Shared methodology and infrastructure must remain distinguishable from architecture-specific N200 characterization.

The results obtained during this phase are N200-context results.

They must not be presented as already validated N300 results.

Phase 2 — N200 AI-NATIVE Research: 58 Specific Lines

After the applicable shared research infrastructure has been established, documented, and reviewed, execute all 58 N200-specific research lines.

The research covers:

- RTL synthesis and logic optimization.
- Register architecture and memory structures.
- Arithmetic units and numeric formats.
- Systolic array configurations.
- Static timing analysis.
- Power and energy estimation.
- Physical-design evaluation.

Each experiment must use an identifiable N200 baseline and preserve the approved architecture and ISA.

Every research line must have its own execution records and final disposition.

Phase 3 — Formal N200 Verification, Audit, and Closure

Before closing the N200 ASAP7 program:

1. Verify that all 12 shared research lines have documented N200-context execution and final dispositions.
2. Verify that all 58 N200-specific research lines have documented execution and final dispositions.
3. Review experiment configurations and tool versions.
4. Review synthesis, timing, power, and physical-design reports.
5. Review reproducibility evidence and classifications.
6. Audit experiment logs, manifests, and generated artifacts.
7. Resolve or formally disposition failures and blocked items.
8. Verify that all applicable acceptance criteria have been evaluated.
9. Produce the consolidated N200 research report.
10. Obtain explicit final engineering approval.

A research line does not automatically need to report PASS to receive a documented final disposition.

However, every FAIL, BLOCKED, or NOT_APPLICABLE classification must have an appropriate technical explanation and documented review.

Unresolved failures or blocked items must not be hidden or represented as successful validation.

A final disposition does not convert a failed experiment into a successful validation.

N300 research must not begin before N200 completes this closure process and receives explicit final approval.

Phase 4 — Future N300 AI-CONCURRENT Research: 36 Specific Lines

Only after formal N200 closure and approval may the N300 program begin in its independent GitHub repository.

The first N300 research activity will be the execution of its 36 N300-specific research lines.

These lines must be defined, configured, executed, documented, and validated against the N300 AI-CONCURRENT architecture.

N300 must maintain its own:

- Architecture baseline.
- RTL revisions.
- Research configurations.
- PDK and library records.
- Toolchain records.
- Execution logs.
- Experimental reports.
- Validation evidence.
- Final engineering dispositions.

N300-specific results must remain independent of N200 results.

Phase 5 — Future N300 Validation of the 12 Shared Research Lines

After the 36 N300-specific research lines have been addressed according to the approved N300 plan, the 12 shared research lines must be reused and validated in the N300 architecture context.

The shared methodology may be reused.

The N200 execution records may serve as methodological references, but they must not replace N300 execution evidence.

Each shared research line must demonstrate its own N300 applicability and conformity.

The following rules are mandatory:

- N200 results do not automatically validate N300.
- N200 measurements must not be copied into N300 result records as N300 measurements.
- N300 must independently verify applicable configurations and assumptions.
- Any methodology adaptation must be documented.
- Any architecture-specific deviation must be recorded.
- Each N300-context validation must have its own evidence and final disposition.

The future N300 program therefore contains 36 N300-specific research lines and 12 independently validated shared research lines.

5. Shared Research Lines — 12

These lines are initially established and executed within the N200 repository.

ID| Research area
SH-01| Standard Cell Characterization
SH-02| Process Corner Characterization
SH-03| Voltage Scaling
SH-04| Temperature Corner Evaluation
SH-05| Library Characterization
SH-06| Logic Synthesis Optimization
SH-07| Physical Verification Infrastructure
SH-08| Parasitic Extraction
SH-09| Automated PPA Evaluation
SH-10| Experiment Reproducibility
SH-11| Regression Testing Infrastructure
SH-12| Benchmark Infrastructure

Each shared research line must have its own:

- Research objective and scope.
- Methodology and execution configuration.
- Input and dependency identification.
- Execution records.
- Original reports and evidence.
- Validation result and final disposition.

5.1 Shared Infrastructure Boundaries

Shared research lines establish reusable methodology, tools, infrastructure, and characterization procedures.

They do not replace architecture-specific experiments.

Shared line| Shared responsibility| N200-specific responsibility
SH-01 Standard Cell Characterization| Establish cell characterization methodology and library-level baselines.| Evaluate the impact of applicable cells on N200 structures.
SH-05 Library Characterization| Identify and characterize library models and configurations.| Evaluate their use in the N200 implementation.
SH-07 Physical Verification Infrastructure| Establish physical verification tools, rule decks, and execution procedures.| Verify the actual N200 design artifacts.
SH-08 Parasitic Extraction| Establish extraction methodology and infrastructure.| Characterize parasitic effects on the N200 implementation.
SH-10 Experiment Reproducibility| Establish common reproducibility procedures and infrastructure.| Preserve and reproduce each N200 experiment independently.

The same separation principle applies to all shared research lines.

A shared infrastructure PASS does not automatically establish that an N200-specific experiment has passed.

A shared infrastructure PASS obtained in N200 does not automatically establish that the same infrastructure or methodology is valid for N300.

5.2 Architecture-Specific Shared-Line Validation

Every shared research line must preserve the distinction between:

1. Methodology definition.
2. Infrastructure development.
3. Initial N200 execution.
4. N200 validation and disposition.
5. Methodology reuse in N300.
6. Independent N300 execution or validation.
7. N300 validation and disposition.

The N300 phase must not inherit N200 validation status.

Each architecture must have its own evidence-backed result.

6. N200 AI-NATIVE Research Lines — 58

The following 58 research lines define the N200-specific research inventory.

6.1 RTL and Logic Synthesis

ID| Research area
N200-01| RTL Synthesis
N200-02| Logic Optimization
N200-03| Combinational Logic Depth
N200-04| Fan-Out Analysis
N200-05| Reset and Control Logic
N200-06| Multiplexer Structures
N200-07| Decoder Structures
N200-08| Pipeline Characterization

6.2 Registers and Memory

ID| Research area
N200-09| Scalar Register File (SRF)
N200-10| Vector Register File (VRF) — 512-bit
N200-11| Mask Register Architecture
N200-12| Vector Length Register (VLEN)
N200-13| Register Banking
N200-14| SRAM Characterization
N200-15| Memory Interconnect

6.3 Arithmetic and Numeric Operations

ID| Research area
N200-16| Integer ADD/SUB Units
N200-17| Integer Multipliers
N200-18| Multiply-Accumulate (MAC)
N200-19| FP16 Arithmetic
N200-20| BF16 Arithmetic
N200-21| FP8 Arithmetic
N200-22| FP32 Arithmetic
N200-23| Numeric Format Conversion

6.4 Systolic Architecture

ID| Research area
N200-24| Systolic Array 2×2
N200-25| Systolic Array 4×4
N200-26| Systolic Array 8×8
N200-27| Systolic Array 16×16
N200-28| Systolic Array 32×32
N200-29| Processing Element (PE) Characterization
N200-30| Systolic Dataflow
N200-31| Accumulation Architecture
N200-32| Systolic Interconnect

6.5 Timing and Frequency

ID| Research area
N200-33| Static Timing Analysis (STA)
N200-34| Critical Path Analysis
N200-35| Setup Timing
N200-36| Hold Timing
N200-37| Clock Tree Characterization
N200-38| Clock Skew
N200-39| Clock Buffering
N200-40| Frequency Scaling

Official N200 reference frequency: 75 MHz.

Experimental frequency targets:

- 100 MHz
- 150 MHz
- 200 MHz
- 250 MHz
- 300 MHz

These are research targets, not guaranteed operating frequencies.

The official 75 MHz reference remains unchanged unless a separate engineering approval establishes otherwise.

An experimental timing result does not automatically authorize a frequency specification change.

6.6 Power and Energy

ID| Research area
N200-41| Dynamic Power
N200-42| Leakage Power
N200-43| Clock Power
N200-44| SRAM Power
N200-45| MAC Energy
N200-46| Idle Power
N200-47| Switching Activity
N200-48| Energy Efficiency

6.7 Physical Design

ID| Research area
N200-49| Floorplanning
N200-50| Placement
N200-51| Routing
N200-52| Congestion Analysis
N200-53| Wire Delay
N200-54| Parasitic Extraction
N200-55| Cell Density
N200-56| Buffer Insertion
N200-57| Design Rule Check (DRC)
N200-58| Layout Versus Schematic (LVS)

7. Mandatory Research Metrics

Each experiment must record all metrics applicable to its scope.

The authoritative definitions, equations, units, measurement stages, and comparison rules are maintained in:

"research/asap7/methodology/PPA_METRICS.md"

The program-level metric inventory includes:

Metric| Unit or format
Standard cell area| µm²
Core area| µm²
Estimated maximum frequency| MHz
Critical path delay| ns
Dynamic power| mW
Leakage power| mW
Total power| mW
Energy per operation| pJ
Standard cell count| Number
Placement utilization| %
Routing congestion| Tool-reported metric
Metal utilization| Tool-reported metric
Timing violations| Number
DRC violations| Number
LVS result| PASS / FAIL

7.1 Individual Metric Availability

The availability of each individual metric must be classified independently.

Use the following classifications:

Classification| Meaning
MEASURED| The metric was obtained through an applicable measurement or tool-reported result.
CALCULATED| The metric was derived using documented inputs and an applicable calculation method.
ESTIMATED| The metric was estimated using documented assumptions or models.
NOT_MEASURED| The metric applies, but it has not yet been measured.
NOT_AVAILABLE| The required data, model, or measurement capability is unavailable.
NOT_APPLICABLE| The metric does not apply to the experiment, with a documented reason.

These classifications describe individual metric availability.

They must not be used as experiment execution statuses, engineering validation results, or reproducibility classifications.

They must not be treated as numerical values.

A missing measurement must never be replaced with zero or an inferred value.

Estimated values must be clearly distinguished from measured or tool-reported values.

Calculated values must retain traceability to their input data and calculation method.

8. Experiment Documentation Requirements

Every experiment must have a reproducible record containing, as applicable:

1. Experiment ID and revision.
2. Research objective and scope.
3. Architecture identification.
4. Repository and RTL revision or commit hash.
5. Applicable ISA version.
6. ASAP7 PDK version.
7. Standard-cell library identification.
8. Process corner.
9. Voltage assumptions.
10. Temperature assumptions.
11. Synthesis configuration.
12. Timing constraints.
13. Tool names and versions.
14. Execution commands or scripts.
15. Input files and dependencies.
16. Generated netlists and artifacts.
17. Execution logs.
18. Timing and PPA reports.
19. Physical-design reports, when applicable.
20. Verification and reproducibility results.
21. Deviations and limitations.
22. Final engineering conclusion and review.

The detailed requirements are defined in:

- "research/asap7/methodology/EXPERIMENT_PROTOCOL.md"
- "research/asap7/methodology/PPA_METRICS.md"
- "research/asap7/methodology/REPRODUCIBILITY.md"

Missing evidence must be explicitly documented.

An experiment cannot be considered reproducible without sufficient information to reconstruct its execution environment and procedures.

Architecture identification is mandatory.

A report must identify whether its evidence belongs to N200 or N300.

Shared methodology does not authorize combining architecture-specific result records.

9. Experiment Status and Result Classifications

Every experiment must maintain four independent classification dimensions:

1. Execution Status.
2. Engineering Validation Result.
3. Reproducibility Classification.
4. Individual Metric Availability.

These dimensions describe different aspects of an experiment and must never be combined into a single status field.

The first three dimensions apply to the experiment record.

The fourth dimension applies independently to each individual metric.

9.1 Execution Status

The following execution statuses are mandatory:

Status| Meaning
PLANNED| Defined but not yet prepared for execution.
READY| Pre-execution requirements have been reviewed and satisfied.
IN_PROGRESS| Experiment execution is underway.
COMPLETED| Execution and required documentation have finished.

COMPLETED does not automatically mean that the experiment passed validation.

9.2 Engineering Validation Result

The following validation results are mandatory:

Result| Meaning
NOT_EVALUATED| Acceptance criteria have not yet been evaluated.
PASS| Applicable acceptance criteria have been satisfied with supporting evidence.
FAIL| One or more applicable acceptance criteria have not been satisfied.
BLOCKED| An unresolved technical or external dependency prevents completion or evaluation.
NOT_APPLICABLE| The validation requirement does not apply, with documented justification.

A successful synthesis, simulation, or tool invocation does not automatically establish physical implementation success.

A BLOCKED result requires an explanation of the blocking condition and its disposition.

9.3 Reproducibility Classification

Reproducibility must use the following independent classifications:

Classification| Meaning
REPRODUCIBLE| The documented procedure was independently reconstructed and results satisfy predefined comparison criteria.
PARTIALLY_REPRODUCIBLE| The procedure was reconstructed only in part, with documented limitations.
NOT_REPRODUCIBLE| The procedure or results could not be reconstructed as required, or critical evidence is missing.
NOT_TESTED| No reproduction attempt has been performed.

The authoritative reproducibility procedure is defined in:

"research/asap7/methodology/REPRODUCIBILITY.md"

A reproducibility classification must never be inferred from execution status alone.

9.4 Individual Metric Availability

The availability of every individual metric must be classified independently.

The following classifications are mandatory:

Classification| Meaning
MEASURED| Directly reported by the applicable measurement tool, with supporting evidence.
CALCULATED| Derived from identified input values using a documented formula.
ESTIMATED| Produced through a documented estimation methodology.
NOT_MEASURED| The metric has not been measured.
NOT_AVAILABLE| The required data, model, library, tool capability, or evidence is unavailable.
NOT_APPLICABLE| The metric does not apply to the experiment, with documented technical justification.

The classification must be recorded separately for every applicable metric.

Every reported metric must include, where applicable:

- Metric name.
- Numeric value or explicit unavailability classification.
- Unit.
- Measurement stage.
- Measurement methodology.
- Source report or calculation reference.
- Relevant assumptions.
- Technical limitations.

The following rules are mandatory:

1. Missing measurements must never be represented as zero.
2. An unavailable metric must never be classified as NOT_APPLICABLE without technical justification.
3. An estimated value must never be presented as a directly measured value.
4. A calculated value must identify its input values and calculation method.
5. A measured value must have an identifiable source report or measurement artifact.
6. A metric classification does not determine the experiment's engineering validation result.
7. Metric availability must not be used to infer execution completion or reproducibility.

The authoritative measurement classification definitions are maintained in:

"research/asap7/methodology/PPA_METRICS.md"

10. Research Governance

The N200 ASAP7 research program must follow strict architectural, methodological, and repository governance.

10.1 Architectural Baseline Protection

The following approved N200 baselines must remain protected throughout the research program:

- N200 ISA v2.0.0.
- Approved N200 functional architecture.
- Approved N200 RTL implementation.
- Official N200 reference frequency: 75 MHz.

ASAP7 research does not authorize changes to these baselines.

Any proposed architectural, ISA, or RTL modification requires a separate engineering review and explicit approval.

10.2 Research Result Integrity

Every research result must:

- Identify its architecture.
- Identify its experiment ID.
- Identify its exact source revision.
- Preserve original evidence.
- Identify its measurement methodology.
- Record all applicable status classifications.
- Document limitations and deviations.
- Remain traceable to its original execution.

Results must never be altered to conceal failed experiments, missing evidence, or unfavorable measurements.

10.3 Shared Research Governance

The 12 shared research lines establish reusable research definitions and methodology.

Their initial execution belongs to the N200 research phase.

Their methodology may be reused by N300 in the future, but N200 results do not constitute N300 validation.

Each architecture must maintain independent:

- Experiment records.
- Source revisions.
- Tool configurations.
- Measurement reports.
- Verification evidence.
- Engineering conclusions.
- Approval records.

10.4 Repository Independence

The N200 and N300 architecture projects must remain independent.

N200 research files and results belong to:

"RafaelBlockchain/AINeuronX-NeuronOS"

Future N300 research files and results belong to the independent N300 AI-CONCURRENT repository.

No N300-specific implementation, experiment result, or workflow is to be merged into the N200 research program.

11. Authorized Research Execution Sequence

The research program must follow the approved sequence below.

No phase may be skipped or reordered without an explicit engineering decision.

11.1 Phase 1 — Twelve Shared Research Lines in N200

The first execution phase consists of the 12 shared research lines.

All 12 must initially be developed, documented, executed, and evaluated within the N200 AI-NATIVE repository.

The objectives are to establish:

- Shared characterization methodology.
- Experimental infrastructure.
- Reproducible execution procedures.
- Evidence management.
- Measurement conventions.
- Technical limitations.
- Initial architecture-specific results.

The 12 shared lines must be completed and reviewed before beginning the 58 N200-specific research lines.

11.2 Phase 2 — Fifty-Eight N200-Specific Research Lines

After completion and approval of the 12 shared lines, execute the 58 N200-specific research lines.

These experiments must evaluate the approved N200 architecture using its protected ISA, functional architecture, and RTL baseline.

Each research line must have independent execution records and supporting evidence.

All applicable acceptance criteria must be evaluated.

11.3 Phase 3 — Formal N200 Research Closure

After completion of all 70 N200 research lines, perform a formal closure audit.

The audit must verify:

1. Completion of the 12 shared research lines in N200.
2. Completion of the 58 N200-specific research lines.
3. Traceability of every experiment to its source revision.
4. Availability and integrity of original evidence.
5. Correct execution, validation, reproducibility, and metric classifications.
6. Documentation of failed, blocked, incomplete, and unavailable results.
7. Consistency of the consolidated technical reports.
8. Preservation of the approved N200 architectural baselines.
9. Formal engineering review and approval.

A research line with an unresolved blocking condition must not be represented as successfully completed.

The N200 program cannot be formally closed merely because all experiments have been attempted.

Closure requires an explicit review of outstanding issues and documented disposition of every research line.

11.4 Phase 4 — Future N300 AI-CONCURRENT Research

N300 research may begin only after formal N200 research closure and separate authorization.

The future N300 execution sequence is:

1. Execute the 36 N300-specific research lines.
2. Reuse the 12 shared research methodologies.
3. Independently execute and validate those 12 shared lines in the N300 architecture context.
4. Preserve all N300 results in the independent N300 repository.
5. Perform an independent N300 research closure review.

The 36 N300-specific lines must precede the N300-context execution and validation of the 12 shared lines.

N200 results must never be reused as substitutes for N300 measurements or acceptance evidence.

12. Research Inventory and Architecture Assignments

The complete program contains 106 unique research-line identifiers.

Research group| Unique identifiers| Architecture-context assignments
Shared research lines| 12| 24
N200-specific research lines| 58| 58
N300-specific research lines| 36| 36
Total| 106| 118

The 24 shared architecture-context assignments represent:

- 12 shared lines executed in N200.
- The same 12 shared lines independently executed and validated in N300.

The program therefore contains:

- 106 unique research-line identifiers.
- 70 N200 architecture-context assignments.
- 48 N300 architecture-context assignments.
- 118 total planned architecture-context assignments.

These counts describe research-line identities and architecture-context assignments.

They do not represent the number of tool runs, executions, reports, simulations, or verification invocations.

Additional executions may be required to satisfy reproducibility, configuration coverage, or acceptance criteria.

13. Required Research Documentation

Every research line must maintain documentation appropriate to its scope.

At minimum, the research record must identify:

- Research-line identifier.
- Research-line title.
- Architecture.
- Research objective.
- Technical scope.
- Applicable acceptance criteria.
- Approved source revision.
- PDK and library identification.
- Toolchain and configuration.
- Execution procedure.
- Original evidence.
- Results and measurement classifications.
- Execution status.
- Engineering validation result.
- Reproducibility classification.
- Limitations and deviations.
- Engineering conclusion.
- Review and approval record.

Detailed requirements are defined in:

- "research/asap7/methodology/EXPERIMENT_PROTOCOL.md"
- "research/asap7/methodology/PPA_METRICS.md"
- "research/asap7/methodology/REPRODUCIBILITY.md"

These methodology documents remain authoritative for their respective technical requirements.

14. Program Completion Criteria

The N200 ASAP7 research program is eligible for formal closure only when:

1. All 12 shared research lines have been evaluated in the N200 context.
2. All 58 N200-specific research lines have been evaluated.
3. Required experiment records and original evidence are preserved.
4. Missing and unavailable measurements are explicitly classified.
5. Failed and blocked experiments are documented.
6. Reproducibility requirements have been evaluated.
7. Architecture-specific results remain correctly separated.
8. The consolidated research documentation has been audited.
9. Outstanding technical issues have documented dispositions.
10. Formal engineering approval has been recorded.

A research program must not claim complete validation when required evidence is missing or unresolved.

Formal closure must identify the reviewed repository revision and the approval record.

15. Final Research Principles

The following principles govern the entire ASAP7 research program:

- Evidence takes precedence over assumptions.
- Measured, calculated, and estimated values remain distinguishable.
- Missing values are never replaced by zero.
- Experiment execution is independent of engineering validation.
- Engineering validation is independent of reproducibility.
- Individual metric availability is independent of experiment-level status.
- Shared methodology does not establish shared results.
- N200 and N300 research results remain independent.
- Approved ISA, functional architecture, and RTL baselines remain protected.
- Predictive PDK results are never represented as fabricated silicon results.
- The official N200 reference frequency remains 75 MHz unless separately reviewed and approved.
- N300 research begins only after formal N200 closure and authorization.

The ultimate objective is to establish a technically defensible, reproducible, and auditable research foundation for AINeuronX N200 AI-NATIVE, followed by an independent and equally rigorous research program for N300 AI-CONCURRENT.

---

End of Document.

Document: "research/asap7/README.md"
Document Version: 1.3.0
Architecture: AINeuronX N200 AI-NATIVE
Technology Research Platform: ASAP7 Predictive 7nm FinFET PDK
Status: N200 Research Preparation and Execution

AINeuronX N200 AI-NATIVE — ASAP7 Research Program

Document: "research/asap7/README.md"
Document Version: 1.2.0
Architecture: AINeuronX N200 AI-NATIVE
Technology Research Platform: ASAP7 Predictive 7nm FinFET PDK
Current Research Scope: 12 Shared Research Lines + 58 N200-Specific Research Lines
Future Research Scope: 36 N300-Specific Research Lines
Program Status: N200 Research Preparation and Execution

---

1. Purpose

This directory contains the experimental research, characterization, synthesis, timing analysis, power estimation, and physical-design evaluation program for the AINeuronX N200 AI-NATIVE architecture using the ASAP7 predictive 7nm FinFET Process Design Kit (PDK).

The primary objective is to establish a technically rigorous, reproducible, evidence-based engineering evaluation of the N200 architecture while preserving its approved ISA, functional architecture, and RTL implementation.

The ASAP7 platform is used strictly for predictive research and experimental evaluation.

Results obtained using this PDK do not establish that the design has been manufactured in silicon, qualified by a production foundry, or validated for commercial production.

This README defines the program scope, research inventory, execution sequence, repository organization, status conventions, and governance requirements.

Detailed experimental procedures, PPA measurement rules, and reproducibility requirements are maintained in their respective methodology documents.

---

2. Repository Scope and Independence

This program belongs exclusively to the N200 AI-NATIVE GitHub repository.

AINeuronX maintains two independent architecture projects:

- N200 AI-NATIVE: Independent repository and exclusive current ASAP7 research priority.
- N300 AI-CONCURRENT: Separate repository, with its own architecture, RTL, documentation, workflows, verification, and research results.

The following separation rules are mandatory:

- N200 implementation files and research results belong exclusively to the N200 repository.
- N300 implementation files and research results belong exclusively to the N300 repository.
- N200 experiment results must not be represented as N300 validation.
- N300 experiment results must not be represented as N200 validation.
- Repository-specific workflows and experimental evidence must remain independent.

Shared research methodology and infrastructure may be reused in a future N300 phase.

However, each architecture must independently validate its own configurations, implementation, measurements, and results.

No N300 implementation files, experiment results, or repository workflows are to be merged into this N200 repository.

---

3. Research Inventory

The complete ASAP7 research program contains 106 research lines.

Research group| Total lines| Execution priority
Shared methodology and infrastructure| 12| First, within N200
N200 AI-NATIVE| 58| After the initial shared lines
N300 AI-CONCURRENT| 36| Future, in its independent repository
Total| 106| Sequential execution

The current authorized N200 research scope consists of:

- 12 shared research lines.
- 58 N200-specific research lines.
- 70 total research lines.

The 36 N300-specific research lines belong to a future phase and are excluded from current execution authorization.

N300 research must not begin before N200 has completed its required verification, evidence review, and formal final approval.

---

4. Official Execution Sequence

The execution sequence is mandatory and must be followed without skipping the N200 closure requirements.

Phase 1 — Shared Research Lines

Execute the 12 shared research lines first, within the N200 repository.

These lines establish common experimental methodology, library characterization, process-corner assumptions, synthesis infrastructure, physical-verification infrastructure, and reproducibility procedures.

The shared infrastructure must produce documented evidence suitable for use by the N200 research program.

Shared infrastructure work must remain distinguishable from architecture-specific N200 characterization.

Phase 2 — N200 AI-NATIVE Research

After the applicable shared infrastructure has been established and reviewed, execute all 58 N200-specific research lines.

The research must cover:

- RTL synthesis and logic optimization.
- Register architecture and memory structures.
- Arithmetic units and numeric formats.
- Systolic array configurations.
- Static timing analysis.
- Power and energy estimation.
- Physical-design evaluation.

Each experiment must use an identifiable N200 baseline and preserve the approved architecture and ISA.

Phase 3 — N200 Final Verification and Approval

Before closing the N200 ASAP7 program:

1. Verify that all 12 shared research lines have documented final dispositions.
2. Verify that all 58 N200-specific research lines have documented final dispositions.
3. Review experiment configurations and tool versions.
4. Review synthesis, timing, power, and physical-design reports.
5. Review reproducibility evidence and classifications.
6. Audit experiment logs, manifests, and generated artifacts.
7. Resolve or formally disposition failures and blocked items.
8. Verify that all applicable acceptance criteria have been evaluated.
9. Produce the consolidated N200 research report.
10. Obtain explicit final engineering approval.

A research line does not need to report PASS automatically to receive a documented final disposition.

However, every FAIL, BLOCKED, or NOT_APPLICABLE classification must have an appropriate technical explanation and documented review.

Unresolved failures or blocked items must not be hidden or represented as successful validation.

N300 research must not begin before N200 completes this closure process and receives explicit final approval.

Phase 4 — Future N300 AI-CONCURRENT Research

Only after formal N200 closure and approval may the N300 program begin in its independent GitHub repository.

The future N300 program will contain:

- 36 N300-specific research lines.
- Reuse and architecture-specific validation of the 12 shared research lines.

The shared methodology may be reused, but N200 measurements and results must never be treated as automatic proof of N300 performance or correctness.

N300 must maintain its own execution records, configurations, evidence, reports, and engineering approvals.

---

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

The same separation principle applies to all shared infrastructure.

A shared infrastructure PASS does not automatically establish that an N200-specific experiment has passed.

---

6. N200 AI-NATIVE Research Lines — 58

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

---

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

These classifications describe individual metric availability and must not be used as experiment execution statuses, engineering validation results, or reproducibility classifications.

They must not be treated as numerical values.

A missing measurement must never be replaced with zero or an inferred value.

Estimated values must be clearly distinguished from measured or tool-reported values.

Calculated values must retain traceability to their input data and calculation method.

---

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

---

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

Each individual metric must have its own availability classification.

The mandatory classifications are:

Classification| Meaning
MEASURED| The metric was obtained through an applicable measurement or tool-reported result.
CALCULATED| The metric was derived using documented input data and a documented calculation method.
ESTIMATED| The metric was estimated using documented assumptions or models.
NOT_MEASURED| The metric applies but has not yet been measured.
NOT_AVAILABLE| The required data, model, or measurement capability is unavailable.
NOT_APPLICABLE| The metric does not apply to the experiment, with a documented technical reason.

Metric availability must be assigned separately for every applicable metric.

An experiment may contain metrics with different availability classifications.

For example, an experiment may have measured area, calculated energy, estimated power, and timing metrics that remain NOT_MEASURED.

The availability classification of one metric must not be used to classify another metric.

A metric classified as NOT_AVAILABLE must not be silently replaced by an estimate.

An estimated metric must not be represented as measured.

A NOT_APPLICABLE metric requires a technical justification.

Metric availability does not determine whether an experiment has passed engineering validation or is reproducible.

9.5 Mandatory Separation of the Four Dimensions

Every experiment summary and final record must preserve the four dimensions independently.

Dimension| Applies to| Authoritative classifications
Execution Status| Experiment| PLANNED, READY, IN_PROGRESS, COMPLETED
Engineering Validation Result| Experiment| NOT_EVALUATED, PASS, FAIL, BLOCKED, NOT_APPLICABLE
Reproducibility Classification| Experiment| REPRODUCIBLE, PARTIALLY_REPRODUCIBLE, NOT_REPRODUCIBLE, NOT_TESTED
Individual Metric Availability| Each metric| MEASURED, CALCULATED, ESTIMATED, NOT_MEASURED, NOT_AVAILABLE, NOT_APPLICABLE

No dimension may be inferred from another.

For example:

- COMPLETED does not imply PASS.
- PASS does not imply REPRODUCIBLE.
- REPRODUCIBLE does not imply PASS.
- MEASURED does not imply PASS.
- NOT_MEASURED does not automatically imply FAIL.
- NOT_AVAILABLE does not automatically imply NOT_APPLICABLE.

The experiment record must provide enough evidence to support each classification independently.

---

10. Architecture Preservation Rules

The ASAP7 research program must preserve the approved N200 architecture.

The following rules are mandatory:

- Do not modify the approved N200 ISA v2.0.0.
- Do not modify the approved functional architecture without separate authorization.
- Do not change approved RTL behavior merely to improve an experimental PPA result.
- Do not redefine the official 75 MHz reference frequency.
- Do not introduce unapproved instruction formats or architectural features.
- Do not treat predictive PDK results as manufactured silicon results.
- Maintain traceability between every experiment and the exact RTL revision used.

Any proposed architectural modification must be evaluated and approved separately before implementation.

Experimental variants must remain identifiable and isolated from the approved baseline.

A change to RTL, ISA, architecture, constraints, or implementation configuration must be documented and associated with an identifiable experiment revision.

---
11. ASAP7 Research Limitations

ASAP7 is a predictive academic research PDK.

Its use supports comparative architectural evaluation, synthesis research, timing estimation, power estimation, and physical-design experimentation.

It does not independently establish:

- Actual silicon fabrication.
- Commercial foundry qualification.
- Production yield.
- Manufacturing readiness.
- Complete thermal behavior.
- Packaging performance.
- Commercial operating frequency.
- Guaranteed production power consumption.

All conclusions must remain within the scope of the available models, libraries, assumptions, and tools.

Predictive PDK results must never be represented as actual measured silicon results.

---

12. Repository Structure

The N200 repository will maintain the following organization:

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
    │   ├── logic/
    │   ├── registers/
    │   ├── arithmetic/
    │   ├── systolic/
    │   ├── timing/
    │   ├── power/
    │   └── physical_design/
    └── results/
        └── n200/

This tree defines the intended logical organization of the research program. It does not assert that every directory has already been created or populated.

Experiment-specific subdirectories may be created as the research program develops.

The structure must preserve traceability between research lines, experiment identifiers, original reports, and generated artifacts.

Each experiment must retain identifiable records for its configuration, inputs, execution logs, results, reports, and supporting evidence, following the requirements in the methodology documents.

Large artifacts may be stored outside Git when technically necessary, provided their storage locations, identifiers, integrity hashes, and retrieval information are documented.

The N300 repository will establish its own independent research directory when its execution phase is formally authorized.

The N200 repository must not contain N300 experiment results as if they were N200 results.

---

13. N200 Final Acceptance Criteria

The N200 ASAP7 research program can be formally closed only when:

- All 12 shared research lines have documented execution and final dispositions.
- All 58 N200-specific research lines have documented execution and final dispositions.
- Applicable experiment configurations are documented.
- RTL revisions and experimental baselines are traceable.
- Applicable PPA metrics and original tool reports have been reviewed.
- Reproducibility classifications are documented.
- Individual metric availability classifications are documented.
- DRC and LVS results are documented wherever applicable.
- Failures and blocked items have been resolved or formally dispositioned.
- NOT_APPLICABLE classifications have technical justification.
- Outstanding limitations and deviations are explicitly documented.
- The consolidated N200 research report is complete.
- Explicit final engineering approval has been recorded.

A final disposition is not equivalent to PASS.

An experiment with a FAIL or BLOCKED result may be included in the closure record only when its technical condition, impact, corrective action or accepted disposition, and review are explicitly documented.

No unresolved critical issue may be silently waived or represented as successful validation.

The final closure review must make the overall N200 research status clear and must distinguish:

- Successfully validated results.
- Failed validation results.
- Blocked research lines.
- Not-applicable experiments.
- Individual metric availability and limitations.
- Remaining limitations and accepted risks.

No N300 research execution may begin before these requirements are fulfilled and N200 receives explicit final approval.

---

14. Program Governance

The N200 ASAP7 research program follows these principles:

- Preserve the approved N200 ISA v2.0.0 and functional architecture.
- Maintain strict separation between shared infrastructure and N200-specific experiments.
- Preserve the independence of the N200 and N300 repositories.
- Require traceable configurations, original evidence, and reproducible procedures.
- Report experimental results accurately, including failures, limitations, and unavailable measurements.
- Do not promote experimental results to approved specifications without formal engineering review.
- Keep all research documentation consistent with the methodology documents.
- Require explicit engineering approval before changing the approved N200 baseline or closing the research program.

The following documents define the detailed technical requirements and are authoritative within their respective scopes:

- "methodology/EXPERIMENT_PROTOCOL.md": experiment lifecycle, execution procedures, acceptance criteria, failure management, and program closure.
- "methodology/PPA_METRICS.md": PPA definitions, equations, units, measurement stages, and comparison rules.
- "methodology/REPRODUCIBILITY.md": experiment manifests, environment identification, integrity verification, and independent reproduction requirements.

In case of a documentation inconsistency, the relevant methodology document governs its technical subject, while this README governs program scope, research inventory, execution sequence, and repository governance.

The four classification dimensions defined by the methodology documents must remain consistent across all experiment records, summaries, and reports.

Any inconsistency must be documented and corrected before the affected research activity proceeds.

---

15. Final Objective

The objective of the N200 ASAP7 Research Program is to establish a complete, technically rigorous, reproducible, and independently reviewable engineering evaluation of the AINeuronX N200 AI-NATIVE architecture.

The program must produce:

- A documented characterization of the approved N200 implementation.
- Reproducible synthesis and optimization results.
- Register, memory, arithmetic, and systolic architecture evaluations.
- Timing and frequency characterization.
- Power and energy estimations.
- Physical-design and verification evidence wherever supported by the available tools and models.
- Complete experiment records, original reports, and traceable artifacts.
- A consolidated final engineering report.
- An explicit final research disposition and approval.

All conclusions must distinguish experimental evidence from assumptions, estimates, and unavailable data.

The program must preserve the approved N200 ISA v2.0.0, the approved functional architecture, and the official 75 MHz reference frequency unless a separate formal engineering approval authorizes a change.

The N200 research program must be completed and formally approved before the independent N300 ASAP7 research phase begins.

The final result must be an auditable engineering research record, not an unsupported performance claim.



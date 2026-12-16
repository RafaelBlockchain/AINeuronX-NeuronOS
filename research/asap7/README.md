AINeuronX N200 AI-NATIVE — ASAP7 Research Program

1. Purpose

This directory contains the experimental research, characterization, synthesis, timing analysis, power estimation, and physical-design evaluation program for the AINeuronX N200 AI-NATIVE architecture using the ASAP7 predictive 7nm FinFET Process Design Kit (PDK).

The primary objective is to establish a reproducible, evidence-based engineering evaluation of the N200 architecture while preserving its approved ISA, functional architecture, and RTL implementation.

ASAP7 is used strictly as a predictive research and experimental environment. Results obtained using this PDK do not establish that the design has been manufactured in silicon or is qualified for commercial production.

2. Repository Scope and Independence

This program belongs exclusively to the N200 AI-NATIVE GitHub repository.

AINeuronX maintains two independent architecture repositories:

- N200 AI-NATIVE: independent repository and current ASAP7 research priority.
- N300 AI-CONCURRENT: separate repository, with its own architecture, RTL, documentation, workflows, verification, and research results.

No N300 implementation files, experiment results, or repository workflows are to be merged into this N200 repository.

The shared research methodology may be reused in the future, but each architecture must maintain its own evidence, execution records, and validation results.

3. Research Inventory

The complete ASAP7 research program contains 106 research lines:

Research group| Total lines| Execution priority
Shared methodology and infrastructure| 12| First, within N200
N200 AI-NATIVE| 58| After the initial shared lines
N300 AI-CONCURRENT| 36| Future, in its independent repository
Total| 106| Sequential execution

This README documents the overall program structure while defining the current execution scope as the 12 shared lines and the 58 N200-specific lines.

N300 research is not authorized to begin under the current execution phase.

4. Official Execution Sequence

The execution order is mandatory.

Phase 1 — Shared Research Lines

Execute the 12 shared research lines first, within the N200 repository.

These lines establish the common experimental methodology, library characterization, process-corner assumptions, synthesis infrastructure, verification procedures, and reproducibility framework.

The initial execution must produce documented evidence suitable for the N200 program.

Phase 2 — N200 AI-NATIVE Research

After the initial shared infrastructure is established, execute all 58 N200-specific research lines.

The research must cover:

- RTL synthesis and logic optimization.
- Register architecture and memory structures.
- Arithmetic units and numeric formats.
- Systolic array configurations.
- Static timing analysis.
- Power and energy estimation.
- Physical-design evaluation.

Phase 3 — N200 Final Verification and Approval

Before closing the N200 ASAP7 program:

1. Complete all applicable research lines.
2. Verify experiment configurations and tool versions.
3. Review synthesis, timing, power, and physical-design reports.
4. Verify reproducibility.
5. Audit experiment logs and generated artifacts.
6. Resolve or formally document failures and blocked items.
7. Produce the final N200 research report.
8. Obtain explicit final approval.

N300 research must not begin before this closure and approval.

Phase 4 — Future N300 AI-CONCURRENT Research

After N200 has been completely verified and approved, the N300 program may begin in its independent GitHub repository.

The future N300 program will contain:

- 36 N300-specific research lines.
- Reuse and architecture-specific validation of the 12 shared research lines.

The shared methodology may be reused, but N200 measurements and results must never be treated as automatic proof of N300 performance or correctness.

5. Shared Research Lines — 12

These lines are initially developed and executed in the N200 repository.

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

Each line must have its own documented scope, execution configuration, evidence, and result.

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

Reference frequency: 75 MHz.

Experimental frequency points:

- 100 MHz
- 150 MHz
- 200 MHz
- 250 MHz
- 300 MHz

These are research targets, not guaranteed operating frequencies. The official 75 MHz reference remains unchanged unless a separate engineering approval establishes otherwise.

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

Each experiment must record all applicable metrics.

Metric| Unit or format
Standard cell area| µm²
Core area| µm²
Estimated maximum frequency| MHz
Critical path delay| ns
Dynamic power| mW
Leakage power| mW
Total power| mW
Energy per operation| pJ
Cell count| Number
Routing congestion| %
Metal utilization| %
Timing violations| Number
DRC violations| Number
LVS result| PASS / FAIL

Metrics that do not apply to a particular experiment must be explicitly marked NOT_APPLICABLE, with a reason.

Estimated values must be clearly distinguished from measured or tool-reported values.

8. Experiment Documentation Requirements

Every experiment must have a reproducible record containing:

1. Experiment ID.
2. Research objective.
3. Architecture identification.
4. RTL revision or commit hash.
5. ASAP7 PDK version.
6. Standard cell library identification.
7. Process corner.
8. Voltage assumptions.
9. Temperature assumptions.
10. Synthesis configuration.
11. Timing constraints.
12. Tool names and versions.
13. Execution commands or scripts.
14. Input files and dependencies.
15. Generated netlists.
16. Execution logs.
17. Timing and PPA reports.
18. Physical-design reports, when applicable.
19. Verification results.
20. Final engineering conclusion.

Missing evidence must be explicitly documented. An experiment cannot be considered reproducible without sufficient information to reconstruct its execution environment.

9. Experiment Status Definitions

The following status values are mandatory:

Status| Meaning
PLANNED| Defined but not started
IN_PROGRESS| Currently executing
COMPLETED| Execution and documentation finished
PASS| Acceptance criteria satisfied
FAIL| Acceptance criteria not satisfied
BLOCKED| Execution prevented by an unresolved dependency
NOT_APPLICABLE| Not relevant to the experiment, with justification

COMPLETED does not automatically mean PASS.

A successful synthesis or simulation does not automatically establish physical implementation success.

10. Architecture Preservation Rules

The ASAP7 research program must preserve the approved N200 architecture.

The following rules are mandatory:

- Do not modify the approved N200 ISA v2.0.0.
- Do not modify approved functional architecture without separate authorization.
- Do not change approved RTL behavior merely to improve an experimental PPA result.
- Do not redefine the official 75 MHz reference frequency.
- Do not introduce unapproved instruction formats or architectural features.
- Do not treat predictive PDK results as manufactured silicon results.
- Maintain traceability between every experiment and the exact RTL revision used.

Any proposed architectural modification must be evaluated and approved separately before implementation.

Experimental variants must remain identifiable and isolated from the approved baseline.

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

The N300 repository will establish its own independent research directory when its execution phase is authorized.

The N200 repository must not contain N300 experiment results as if they were N200 results.

13. N200 Final Acceptance Criteria

The N200 ASAP7 research program can be closed only when:

- All 12 initial shared research lines have documented execution results.
- All 58 N200-specific research lines have documented final statuses.
- Applicable experiments have reproducible configurations.
- RTL revisions and experimental baselines are traceable.
- Synthesis, timing, power, and physical-design evidence has been audited.
- DRC and LVS results are documented wherever applicable.
- Failures and blocked items have been resolved or formally dispositioned.
- The final N200 research report is complete.
- Explicit final engineering approval has been recorded.

No N300 research execution may begin before these requirements are fulfilled and N200 receives final approval.

14. Program Governance

The N200 ASAP7 research program follows these principles:

1. N200 is the exclusive current architectural priority.
2. Shared research lines are executed first within N200.
3. N200-specific research follows the shared infrastructure phase.
4. N200 must be completely verified and approved before N300 begins.
5. N300 remains an independent GitHub project.
6. Shared methodology can be reused, but architectural results must be independently validated.
7. No experiment is considered approved without documented evidence.
8. No architectural modification is authorized implicitly by research activity.

15. Final Objective

The objective is to establish a technically rigorous, reproducible, and independently auditable ASAP7 research baseline for AINeuronX N200 AI-NATIVE.

The immediate mission is to complete all 12 shared research lines and all 58 N200 research lines, verify the complete evidence, and obtain final N200 approval before starting the N300 AI-CONCURRENT research program.

Mandatory PPA Reporting Metrics

Every N200 PPA experiment must report the following metrics whenever the corresponding data is available:

1. Standard Cell Area (µm²).
2. Core Area (µm²).
3. Maximum Estimated Frequency (MHz).
4. Critical Path Delay (ns).
5. Dynamic Power (mW).
6. Leakage Power (mW).
7. Total Estimated Power (mW).
8. Energy per Operation (pJ).
9. Total Standard Cell Count.
10. Placement Utilization (%).
11. Routing Congestion.
12. Timing Violations.
13. Design Rule Check (DRC) Results.
14. Layout Versus Schematic (LVS) Results.

Unavailable metrics must be explicitly marked as NOT AVAILABLE. Missing measurements must never be replaced with fabricated or inferred values.

Frequency Classification

All frequency results must be classified into the following categories:

Official Reference

- 75 MHz: Official N200 reference frequency.

Experimental Frequency Targets

- 100 MHz
- 150 MHz
- 200 MHz
- 250 MHz
- 300 MHz

Experimental targets must not be presented as officially supported operating frequencies until their corresponding validation criteria have been satisfied.

Timing Reporting Requirements

Timing results must be reported in two independent categories:

Pre-Layout Timing

- Synthesis-based timing analysis.
- Estimated critical path delay.
- Estimated maximum frequency.
- Setup and hold timing analysis, where available.

Post-Layout Timing

- Placement-aware timing analysis.
- Routing-aware timing analysis.
- Extracted parasitic effects, where available.
- Final critical path delay.
- Final maximum estimated frequency.
- Setup and hold timing analysis.

Pre-layout timing must never be substituted for post-layout timing.

Post-layout results must explicitly identify whether parasitic extraction and routing information were included.

Area Reporting Requirements

Area reporting must distinguish:

Standard Cell Area

- Total area occupied by mapped standard cells.
- Cell count and library composition, where available.

Core Area

- Total physical core dimensions.
- Core area in µm².
- Placement utilization.

Standard Cell Area and Core Area must never be combined into a single area metric.

Power and Energy Reporting Requirements

All power measurements derived from predictive ASAP7 implementation flows must be identified as estimated.

The report must distinguish:

- Estimated Dynamic Power (mW).
- Estimated Leakage Power (mW).
- Estimated Total Power (mW).
- Estimated Energy per Operation (pJ).

Each power result must identify its assumptions, activity factors, operating conditions and analysis methodology whenever available.

Measured silicon power must never be claimed without actual hardware measurements.

ASAP7 Technology Classification

All ASAP7 results must explicitly identify:

- Technology: ASAP7.
- PDK/library version.
- Standard cell library configuration.
- Process corner.
- Voltage assumptions.
- Temperature assumptions.
- Synthesis tool and version.
- Physical implementation tool and version.
- Timing analysis tool and version.

ASAP7 results represent predictive technology-model evaluations. They do not constitute proof of fabricated silicon performance or guaranteed commercial operating characteristics.

Experimental Comparison Requirements

All experimental frequency targets must be evaluated against the same official N200 RTL baseline.

Comparisons must preserve:

- Identical functional RTL.
- Identical ISA specification.
- Identical architectural configuration.
- Consistent synthesis constraints.
- Consistent library assumptions.
- Consistent reporting methodology.

Any modification to experimental constraints or implementation parameters must be documented.

The official N200 ISA and approved functional architecture must not be modified merely to improve experimental PPA results.

Reproducibility and Evidence Requirements

Every PPA experiment must preserve the following evidence whenever applicable:

1. RTL source revision and Git commit SHA.
2. Synthesis configuration.
3. Timing constraints (SDC).
4. ASAP7 library files and version identifiers.
5. Tool names and versions.
6. Synthesis logs.
7. Placement and routing logs.
8. STA reports.
9. Area reports.
10. Power estimation reports.
11. DRC reports.
12. LVS reports.
13. Machine-readable experimental results.

Every experiment must have a unique identifier and an explicit execution status.

Results must be reproducible from the preserved source revision and configuration.

Validation Status Classification

Each experiment must use one of the following statuses:

- NOT STARTED
- IN PROGRESS
- COMPLETED
- PASSED
- FAILED
- BLOCKED
- NOT AVAILABLE

A completed experiment does not automatically constitute a passed validation.

A frequency target must not be declared validated solely because synthesis completed successfully.

Official Frequency Approval Criteria

The official 75 MHz reference remains unchanged.

An experimental frequency target can only be considered for official approval after:

1. Successful synthesis.
2. Successful timing analysis.
3. Successful placement.
4. Successful routing, where applicable.
5. Post-layout timing validation.
6. Setup and hold timing closure.
7. Physical design rule validation.
8. Reproducible PPA evidence.
9. Documented engineering review.

The official maximum N200 operating frequency remains pending sufficient validation evidence.

No experimental frequency target automatically replaces the 75 MHz reference.

N200 and N300 Project Separation

N200 AI-NATIVE and N300 AI-CONCURRENT must maintain independent GitHub repositories.

Shared ASAP7 methodology, reporting standards and infrastructure may be reused.

However:

- N200 RTL, constraints, experiments and PPA results belong to the N200 repository.
- N300 RTL, constraints, experiments and PPA results belong to the N300 repository.
- N200 experimental results must never be presented as N300 validation.
- N300 experimental results must never be presented as N200 validation.
- Shared methodology does not authorize mixing project-specific implementation files or results.

Final Reporting Principle

All N200 PPA reports must prioritize technical accuracy, traceability, reproducibility and transparent classification of measured, estimated and predictive results.

No experimental result may be presented as an officially validated N200 specification without the required supporting evidence.

The 75 MHz official reference remains the baseline until a higher operating frequency has been independently validated and formally approved.

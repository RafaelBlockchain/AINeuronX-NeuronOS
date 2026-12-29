
# AINeuronX N200 AI-NATIVE — ASAP7 RESEARCH PROGRAM

**Document:** `research/asap7/README.md`  
**Document Version:** 2.0.0  
**Architecture:** AINeuronX N200 AI-NATIVE — Global Redesign  
**Proposed ISA:** N200 ISA v3.0.0  
**Technology Research Platform:** ASAP7 Predictive 7 nm FinFET PDK  
**N200 Research Scope:** 12 Shared Research Lines + 58 N200-Specific Research Lines  
**Future N300 Research Scope:** 36 N300-Specific Research Lines + Independent Validation of 12 Shared Research Lines  
**Program Status:** N200 Global Redesign and ASAP7 Research Active

---

## 1. PURPOSE

This directory contains the experimental research, characterization, synthesis, timing analysis, power estimation, and physical-design evaluation program for the redesigned AINeuronX N200 AI-NATIVE architecture using the ASAP7 predictive 7 nm FinFET Process Design Kit (PDK).

The primary objective is to establish a technically rigorous, reproducible, evidence-based engineering evaluation of the redesigned N200 architecture.

The active redesign includes:

- N200 global architectural redesign.
- N200 ISA v3.0.0 as the proposed new ISA baseline.
- Complete functional 512-bit vector processing.
- Integrated scalar, vector, tensor, systolic, memory, DMA, and interconnect subsystems.
- Runtime, compiler, emulator, and verification alignment.
- ASAP7 synthesis and physical-design evaluation.
- A 300 MHz design objective, subject to timing closure.
- Balanced market positioning and optimization across all relevant dimensions.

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
- Research governance.
- Technical readiness requirements.
- Final acceptance requirements.

Detailed experimental procedures, PPA measurement rules, and reproducibility requirements are maintained in their respective methodology documents.

The governing N200 architectural document is:

`N200-ASAP7/docs/architecture/N200_ASAP7_MASTER_PLAN.md`

The global architecture and competitiveness requirements are defined in:

`Docs/architecture/AINeuronX_GLOBAL_ARCHITECTURE_AND_COMPETITIVENESS_REQUIREMENTS.md`

In case of conflict, the approved global architecture requirements and the N200-ASAP7 Master Plan v2.0.0 supersede older research documents and historical restrictions.

---

## 2. REPOSITORY SCOPE AND INDEPENDENCE

This program belongs to the N200 AI-NATIVE GitHub repository.

AINeuronX maintains independent architecture projects:

- **N200 AI-NATIVE:** Active global redesign and ASAP7 research priority.
- **N300 AI-CONCURRENT / N300 SINGULARITY:** Independent future architecture-specific research program in its own repository.

The following separation rules are mandatory:

- N200 implementation files and research results belong exclusively to the N200 repository.
- N300 implementation files and research results belong exclusively to the N300 repository.
- N200 experiment results must not be represented as N300 validation.
- N300 experiment results must not be represented as N200 validation.
- Repository-specific workflows and experimental evidence must remain independent.
- Shared methodologies may be reused without merging architecture-specific results.
- Each architecture must maintain its own execution records, configurations, evidence, reports, and engineering approvals.

The N200 repository is the initial development and validation environment for the 12 shared research lines and 58 N200-specific research lines.

The future N300 repository must establish its own independent research environment when its execution phase is formally authorized.

No N300 implementation files, experiment results, or repository workflows are to be merged into this N200 research program.

---

## 3. ACTIVE N200 ARCHITECTURAL BASELINE

### 3.1 Global redesign authority

The active N200 architecture is governed by the approved global redesign direction.

Previous restrictions that froze N200 ISA v2.0.0, the previous functional architecture, and the previous RTL implementation are superseded.

The active redesign may modify any necessary component of the N200 architecture, ISA, RTL, runtime, compiler, emulator, memory system, interconnect, and verification infrastructure.

All modifications must be technically justified, versioned, traceable, documented, and verified.

### 3.2 ISA version transition

The version transition is defined as follows:

| Version | Classification |
|---|---|
| N200 ISA v2.0.0 | Historical reference |
| N200 ISA v3.0.0 | Proposed active redesign baseline |

N200 ISA v3.0.0 must establish a complete and internally consistent architectural contract.

The new ISA must define instruction encoding, architectural state, execution semantics, memory behavior, exceptions, synchronization, and software-visible behavior.

No instruction encoding or opcode is considered finalized merely because it appears in a proposal or implementation.

### 3.3 Complete 512-bit vector requirement

The redesigned N200 must support complete functional 512-bit vector processing.

The architectural target is:

- 32 vector registers.
- 512 bits per vector register.
- 16,384 bits of architectural vector-register capacity per context.
- Correct dtype-dependent lane interpretation.
- Correct vector arithmetic.
- Correct masks and tail behavior.
- Correct vector loads and stores.
- Correct data movement between vector, tensor, and memory subsystems.

The implementation must not declare 512-bit architectural registers while providing only a smaller effective datapath without a documented and verified implementation strategy.

A full-width datapath or a documented multi-cycle/multi-slice implementation may be used, provided the complete architectural behavior is preserved.

Expected lane capacities:

| Data type | Element width | Elements per vector |
|---|---:|---:|
| INT8 | 8 bits | 64 |
| FP8 E4M3FN | 8 bits | 64 |
| FP8 E5M2 | 8 bits | 64 |
| INT16 | 16 bits | 32 |
| FP16 | 16 bits | 32 |
| BF16 | 16 bits | 32 |
| FP32 | 32 bits | 16 |

The exact arithmetic, rounding, overflow, exception, lane ordering, masking, and tail semantics must be documented for every supported operation.

### 3.4 Integrated AI execution

The N200 research program must evaluate the architecture as an integrated AI compute system.

The research scope includes:

- Scalar execution.
- Vector execution.
- Tensor execution.
- Systolic processing.
- Multi-precision arithmetic.
- Memory hierarchy.
- DMA and data movement.
- Interconnect and NoC.
- Execution control and scheduling.
- Workload utilization.
- AI workload performance.

Individual execution units must not be evaluated in isolation when system-level interactions materially affect the result.

### 3.5 Frequency objective

The active N200 design objective is **300 MHz**.

The corresponding nominal clock period is:

`3.333333 ns`

This is a design objective, not an achieved operating frequency.

The evaluation points are:

| Frequency | Nominal period | Classification |
|---:|---:|---|
| 100 MHz | 10.000000 ns | Intermediate characterization |
| 150 MHz | 6.666667 ns | Intermediate characterization |
| 200 MHz | 5.000000 ns | Intermediate characterization |
| 250 MHz | 4.000000 ns | Intermediate characterization |
| 300 MHz | 3.333333 ns | Primary design objective |

The former 75 MHz reference is retained as historical information only.

No frequency may be reported as achieved without the applicable synthesis, static timing analysis, and implementation evidence.

### 3.6 Balanced competitiveness and optimization

The N200 market positioning is BALANCED.

Optimization priority is ALL relevant dimensions:

- Throughput.
- Latency.
- Energy efficiency.
- Memory bandwidth.
- Memory capacity.
- Concurrency.
- Scalability.
- Resource utilization.
- Reliability.
- Software compatibility.
- Silicon area.
- Implementation feasibility.

Clock frequency alone does not establish architectural competitiveness.

---

## 4. RESEARCH INVENTORY AND EXECUTION SCOPE

The complete research inventory contains 106 unique research-line identifiers.

| Research group | Unique research lines | Initial execution priority |
|---|---:|---|
| Shared research lines | 12 | First, within N200 |
| N200 AI-NATIVE-specific | 58 | After shared-line review |
| N300 AI-CONCURRENT-specific | 36 | Future, independent phase |
| **Total unique research lines** | **106** | Sequential by approved phase |

The current N200 research inventory consists of:

- 12 shared research lines.
- 58 N200-specific research lines.
- 70 unique research lines in the N200 phase.

The 36 N300-specific research lines are excluded from current N200 execution authorization.

The 12 shared lines are architecture-reusable research definitions, not universally approved results.

Their execution in N200 does not automatically validate their applicability or results in N300.

When the N300 phase is formally authorized, the 12 shared lines must be independently executed or validated in the N300 architecture context, with their own configurations, evidence, and dispositions.

For clarity:

- Unique research-line inventory: 106.
- N200 architecture-context assignments: 70.
- Future N300 architecture-context assignments: 48.
- Total planned architecture-context assignments across both phases: 118.

These figures describe research-line assignments by architecture. They do not represent the number of individual experiment runs, tool invocations, simulations, or generated reports.

### 4.1 Research inventory transition

The existing 12 shared and 58 N200-specific research identifiers are retained to preserve research continuity and traceability.

However, their historical assumptions must be reviewed against the redesigned N200 architecture.

Every affected research line must identify:

- Whether its original objective remains valid.
- Whether its scope must be expanded.
- Whether its acceptance criteria must change.
- Whether its RTL or ISA dependencies have changed.
- Whether additional verification is required.
- Whether its original evidence remains historically relevant.
- Whether a new experiment is required.

No historical experiment result automatically validates the redesigned N200.

A research-line identifier may be retained while its methodology, configuration, acceptance criteria, and implementation scope are revised.


---

## 5. OFFICIAL RESEARCH EXECUTION SEQUENCE

The N200 ASAP7 research program follows a controlled execution sequence.

No phase may be considered approved merely because another phase has completed.

### Phase 1 — Shared Research Lines: Initial N200 Execution

Execute the 12 shared research lines first, within the N200 repository.

These lines establish common experimental methodology, library characterization, process-corner assumptions, synthesis infrastructure, physical-verification infrastructure, and reproducibility procedures.

The shared infrastructure must produce documented evidence suitable for use by the N200 research program.

Each shared research line must be developed, documented, executed, and validated in the N200 context.

Shared methodology and infrastructure must remain distinguishable from architecture-specific N200 characterization.

The results obtained during this phase are N200-context results.

They must not be presented as already validated N300 results.

### Phase 2 — N200 AI-NATIVE Research: 58 Specific Lines

After the applicable shared research infrastructure has been established, documented, and reviewed, execute all 58 N200-specific research lines.

The research covers:

- RTL synthesis and logic optimization.
- Architectural and ISA implementation.
- 512-bit vector register architecture.
- Variable-lane SIMD operations.
- Masks and tail handling.
- Memory structures and data movement.
- Arithmetic units and numeric formats.
- Tensor and systolic configurations.
- Static timing analysis.
- Power and energy estimation.
- Physical-design evaluation.
- Integrated AI workload characterization.

Each experiment must use an identifiable redesigned N200 baseline.

Historical N200 experiments may be retained as reference evidence, but they must not be treated as validation of the redesigned architecture.

Every research line must have its own execution records and final disposition.

### Phase 3 — Formal N200 Verification, Audit, and Closure

Before closing the N200 ASAP7 program:

1. Verify that all 12 shared research lines have documented N200-context execution and final dispositions.
2. Verify that all 58 N200-specific research lines have documented execution and final dispositions.
3. Review experiment configurations and tool versions.
4. Review architecture and ISA revision traceability.
5. Review synthesis, timing, power, and physical-design reports.
6. Review reproducibility evidence and classifications.
7. Audit experiment logs, manifests, and generated artifacts.
8. Resolve or formally disposition failures and blocked items.
9. Verify that all applicable acceptance criteria have been evaluated.
10. Produce the consolidated N200 research report.
11. Obtain explicit final engineering approval.

A research line does not automatically need to report PASS to receive a documented final disposition.

However, every FAIL, BLOCKED, or NOT_APPLICABLE classification must have an appropriate technical explanation and documented review.

Unresolved failures or blocked items must not be hidden or represented as successful validation.

A final disposition does not convert a failed experiment into a successful validation.

### Phase 4 — Future N300 AI-CONCURRENT Research: 36 Specific Lines

The N300 program must execute its research in its independent GitHub repository under its own approved architecture and research plan.

The N300-specific research phase contains 36 N300-specific research lines.

These lines must be defined, configured, executed, documented, and validated against the N300 AI-CONCURRENT architecture.

N300 must maintain its own:

- Architecture baseline.
- ISA and architectural specifications.
- RTL revisions.
- Research configurations.
- PDK and library records.
- Toolchain records.
- Execution logs.
- Experimental reports.
- Validation evidence.
- Final engineering dispositions.

N300-specific results must remain independent of N200 results.

### Phase 5 — Future N300 Validation of the 12 Shared Research Lines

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

---

## 6. SHARED RESEARCH LINES — 12

These lines are initially established and executed within the N200 repository.

| ID | Research area |
|---|---|
| SH-01 | Standard Cell Characterization |
| SH-02 | Process Corner Characterization |
| SH-03 | Voltage Scaling |
| SH-04 | Temperature Corner Evaluation |
| SH-05 | Library Characterization |
| SH-06 | Logic Synthesis Optimization |
| SH-07 | Physical Verification Infrastructure |
| SH-08 | Parasitic Extraction |
| SH-09 | Automated PPA Evaluation |
| SH-10 | Experiment Reproducibility |
| SH-11 | Regression Testing Infrastructure |
| SH-12 | Benchmark Infrastructure |

Each shared research line must have its own:

- Research objective and scope.
- Methodology and execution configuration.
- Input and dependency identification.
- Execution records.
- Original reports and evidence.
- Validation result and final disposition.

### 6.1 Shared Infrastructure Boundaries

Shared research lines establish reusable methodology, tools, infrastructure, and characterization procedures.

They do not replace architecture-specific experiments.

| Shared line | Shared responsibility | N200-specific responsibility |
|---|---|---|
| SH-01 Standard Cell Characterization | Establish cell characterization methodology and library-level baselines. | Evaluate the impact of applicable cells on redesigned N200 structures. |
| SH-05 Library Characterization | Identify and characterize library models and configurations. | Evaluate their use in the redesigned N200 implementation. |
| SH-07 Physical Verification Infrastructure | Establish physical verification tools, rule decks, and execution procedures. | Verify the actual redesigned N200 design artifacts. |
| SH-08 Parasitic Extraction | Establish extraction methodology and infrastructure. | Characterize parasitic effects on the redesigned N200 implementation. |
| SH-10 Experiment Reproducibility | Establish common reproducibility procedures and infrastructure. | Preserve and reproduce each N200 experiment independently. |

The same separation principle applies to all shared research lines.

A shared infrastructure PASS does not automatically establish that an N200-specific experiment has passed.

A shared infrastructure PASS obtained in N200 does not automatically establish that the same infrastructure or methodology is valid for N300.

### 6.2 Architecture-Specific Shared-Line Validation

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

---

## 7. N200 AI-NATIVE RESEARCH LINES — 58

The following 58 research lines define the N200-specific research inventory.

Their original identifiers are retained for traceability.

Their scope and acceptance criteria must be reviewed against the redesigned N200 architecture.

### 7.1 RTL and Logic Synthesis

| ID | Research area |
|---|---|
| N200-01 | RTL Synthesis |
| N200-02 | Logic Optimization |
| N200-03 | Combinational Logic Depth |
| N200-04 | Fan-Out Analysis |
| N200-05 | Reset and Control Logic |
| N200-06 | Multiplexer Structures |
| N200-07 | Decoder Structures |
| N200-08 | Pipeline Characterization |

### 7.2 Registers and Memory

| ID | Research area |
|---|---|
| N200-09 | Scalar Register File (SRF) |
| N200-10 | Vector Register File (VRF) — 512-bit |
| N200-11 | Mask Register Architecture |
| N200-12 | Vector Length Register (VLEN) |
| N200-13 | Register Banking |
| N200-14 | SRAM Characterization |
| N200-15 | Memory Interconnect |

### 7.3 Arithmetic and Numeric Operations

| ID | Research area |
|---|---|
| N200-16 | Integer ADD/SUB Units |
| N200-17 | Integer Multipliers |
| N200-18 | Multiply-Accumulate (MAC) |
| N200-19 | FP16 Arithmetic |
| N200-20 | BF16 Arithmetic |
| N200-21 | FP8 Arithmetic |
| N200-22 | FP32 Arithmetic |
| N200-23 | Numeric Format Conversion |

### 7.4 Systolic Architecture

| ID | Research area |
|---|---|
| N200-24 | Systolic Array 2×2 |
| N200-25 | Systolic Array 4×4 |
| N200-26 | Systolic Array 8×8 |
| N200-27 | Systolic Array 16×16 |
| N200-28 | Systolic Array 32×32 |
| N200-29 | Processing Element (PE) Characterization |
| N200-30 | Systolic Dataflow |
| N200-31 | Accumulation Architecture |
| N200-32 | Systolic Interconnect |

### 7.5 Timing and Frequency

| ID | Research area |
|---|---|
| N200-33 | Static Timing Analysis (STA) |
| N200-34 | Critical Path Analysis |
| N200-35 | Setup Timing |
| N200-36 | Hold Timing |
| N200-37 | Clock Tree Characterization |
| N200-38 | Clock Skew |
| N200-39 | Clock Buffering |
| N200-40 | Frequency Scaling |

The active N200 design objective is 300 MHz.

Intermediate characterization points:

- 100 MHz.
- 150 MHz.
- 200 MHz.
- 250 MHz.
- 300 MHz.

These values are research targets, not guaranteed operating frequencies.

The former 75 MHz reference is historical information and must not be treated as the active design objective.

A timing result must identify the exact RTL revision, PDK configuration, library corner, timing constraints, and implementation stage.

An experimental timing result does not automatically establish timing closure or authorize a commercial operating-frequency claim.

### 7.6 Power and Energy

| ID | Research area |
|---|---|
| N200-41 | Dynamic Power |
| N200-42 | Leakage Power |
| N200-43 | Clock Power |
| N200-44 | SRAM Power |
| N200-45 | MAC Energy |
| N200-46 | Idle Power |
| N200-47 | Switching Activity |
| N200-48 | Energy Efficiency |

### 7.7 Physical Design

| ID | Research area |
|---|---|
| N200-49 | Floorplanning |
| N200-50 | Placement |
| N200-51 | Routing |
| N200-52 | Congestion Analysis |
| N200-53 | Wire Delay |
| N200-54 | Parasitic Extraction |
| N200-55 | Cell Density |
| N200-56 | Buffer Insertion |
| N200-57 | Design Rule Check (DRC) |
| N200-58 | Layout Versus Schematic (LVS) |

---

## 8. ADDITIONAL REDESIGN VALIDATION REQUIREMENTS

The 58 research-line inventory is retained, but it does not by itself guarantee complete verification of the redesigned N200.

The following cross-cutting requirements must also be addressed.

### 8.1 Full-width vector verification

Verification must establish:

- 32 architectural vector registers.
- 512-bit storage and retrieval.
- Correct 64-lane INT8 and FP8 operations.
- Correct 32-lane INT16, FP16, and BF16 operations.
- Correct 16-lane FP32 operations.
- Correct vector aliasing behavior.
- Correct mask behavior.
- Correct tail handling.
- Correct vector load/store behavior.
- Correct data preservation across execution and memory paths.

### 8.2 ISA conformance

Verification must establish consistency between:

- ISA specification.
- Instruction encoding.
- RTL decoder.
- Execution units.
- Architectural state.
- Runtime.
- Emulator.
- Compiler.
- Differential tests.

Every implemented instruction must have documented semantics and applicable test evidence.

### 8.3 Integrated subsystem verification

The redesigned N200 must be evaluated across interactions between:

- Scalar and vector execution.
- Vector and tensor execution.
- Tensor and systolic execution.
- Compute units and memory.
- DMA and execution control.
- Interconnect and compute resources.
- Scheduling and concurrent workloads.

### 8.4 Software compatibility

Runtime, compiler, and emulator tests must demonstrate that the software-visible behavior agrees with the active N200 architecture.

A software API or instruction declaration does not establish implementation completeness.

### 8.5 Evidence requirements

Each requirement must have:

- A unique identifier.
- A defined acceptance criterion.
- An identifiable implementation revision.
- A verification method.
- An execution record.
- A result classification.
- A traceable evidence artifact.

A test that does not exercise the relevant architectural behavior cannot be used to claim that behavior has passed verification.


---

## 9. MANDATORY RESEARCH METRICS

Each experiment must record all metrics applicable to its scope.

The authoritative definitions, equations, units, measurement stages, and comparison rules are maintained in:

`research/asap7/methodology/PPA_METRICS.md`

The program-level metric inventory includes:

| Metric | Unit or format |
|---|---|
| Standard cell area | µm² |
| Core area | µm² |
| Estimated maximum frequency | MHz |
| Critical path delay | ns |
| Dynamic power | mW |
| Leakage power | mW |
| Total power | mW |
| Energy per operation | pJ |
| Standard cell count | Number |
| Placement utilization | % |
| Routing congestion | Tool-reported metric |
| Metal utilization | Tool-reported metric |
| Timing violations | Number |
| DRC violations | Number |
| LVS result | PASS / FAIL |

Additional AI architecture metrics must be recorded where applicable:

| Metric | Unit or format |
|---|---|
| Vector throughput | Operations/s |
| Tensor throughput | Operations/s |
| Systolic throughput | Operations/s |
| Memory bandwidth | GB/s |
| DMA throughput | GB/s |
| Execution latency | ns or workload-specific unit |
| Resource utilization | % |
| Workload completion time | s or workload-specific unit |
| Energy efficiency | Operations/J |
| Scaling efficiency | % |

The metric set must be appropriate to the experiment.

No unavailable measurement may be replaced with an assumed or invented value.

### 9.1 Individual Metric Availability

The availability of each individual metric must be classified independently.

Use the following classifications:

| Classification | Meaning |
|---|---|
| MEASURED | The metric was obtained through an applicable measurement or tool-reported result. |
| CALCULATED | The metric was derived using documented inputs and an applicable calculation method. |
| ESTIMATED | The metric was estimated using documented assumptions or models. |
| NOT_MEASURED | The metric applies, but it has not yet been measured. |
| NOT_AVAILABLE | The required data, model, or measurement capability is unavailable. |
| NOT_APPLICABLE | The metric does not apply to the experiment, with a documented reason. |

These classifications describe individual metric availability.

They must not be used as experiment execution statuses, engineering validation results, or reproducibility classifications.

They must not be treated as numerical values.

A missing measurement must never be replaced with zero or an inferred value.

Estimated values must be clearly distinguished from measured or tool-reported values.

Calculated values must retain traceability to their input data and calculation method.

---

## 10. EXPERIMENT DOCUMENTATION REQUIREMENTS

Every experiment must have a reproducible record containing, as applicable:

1. Experiment ID and revision.
2. Research objective and scope.
3. Architecture identification.
4. Repository and RTL revision or commit hash.
5. Applicable ISA version.
6. Architecture specification version.
7. ASAP7 PDK version.
8. Standard-cell library identification.
9. Process corner.
10. Voltage assumptions.
11. Temperature assumptions.
12. Synthesis configuration.
13. Timing constraints.
14. Tool names and versions.
15. Execution commands or scripts.
16. Input files and dependencies.
17. Generated netlists and artifacts.
18. Execution logs.
19. Timing and PPA reports.
20. Physical-design reports, when applicable.
21. Verification and reproducibility results.
22. Deviations and limitations.
23. Final engineering conclusion and review.

The detailed requirements are defined in:

- `research/asap7/methodology/EXPERIMENT_PROTOCOL.md`
- `research/asap7/methodology/PPA_METRICS.md`
- `research/asap7/methodology/REPRODUCIBILITY.md`

Missing evidence must be explicitly documented.

An experiment cannot be considered reproducible without sufficient information to reconstruct its execution environment and procedures.

Architecture identification is mandatory.

A report must identify whether its evidence belongs to N200 or N300.

Shared methodology does not authorize combining architecture-specific result records.

---

## 11. EXPERIMENT STATUS AND RESULT CLASSIFICATIONS

Every experiment must maintain four independent classification dimensions:

1. Execution Status.
2. Engineering Validation Result.
3. Reproducibility Classification.
4. Individual Metric Availability.

These dimensions describe different aspects of an experiment and must never be combined into a single status field.

The first three dimensions apply to the experiment record.

The fourth dimension applies independently to each individual metric.

### 11.1 Execution Status

The following execution statuses are mandatory:

| Status | Meaning |
|---|---|
| PLANNED | Defined but not yet prepared for execution. |
| READY | Pre-execution requirements have been reviewed and satisfied. |
| IN_PROGRESS | Experiment execution is underway. |
| COMPLETED | Execution and required documentation have finished. |

COMPLETED does not automatically mean that the experiment passed validation.

### 11.2 Engineering Validation Result

The following validation results are mandatory:

| Result | Meaning |
|---|---|
| NOT_EVALUATED | Acceptance criteria have not yet been evaluated. |
| PASS | Applicable acceptance criteria have been satisfied with supporting evidence. |
| FAIL | One or more applicable acceptance criteria have not been satisfied. |
| BLOCKED | An unresolved technical or external dependency prevents completion or evaluation. |
| NOT_APPLICABLE | The validation requirement does not apply, with documented justification. |

A successful synthesis, simulation, or tool invocation does not automatically establish physical implementation success.

A BLOCKED result requires an explanation of the blocking condition and its disposition.

### 11.3 Reproducibility Classification

Reproducibility must use the following independent classifications:

| Classification | Meaning |
|---|---|
| REPRODUCIBLE | The documented procedure was independently reconstructed and results satisfy predefined comparison criteria. |
| PARTIALLY_REPRODUCIBLE | The procedure was reconstructed only in part, with documented limitations. |
| NOT_REPRODUCIBLE | The procedure or results could not be reconstructed as required, or critical evidence is missing. |
| NOT_TESTED | No reproduction attempt has been performed. |

The authoritative reproducibility procedure is defined in:

`research/asap7/methodology/REPRODUCIBILITY.md`

A reproducibility classification must never be inferred from execution status alone.

### 11.4 Individual Metric Availability

The availability of every individual metric must be classified independently.

The following classifications are mandatory:

| Classification | Meaning |
|---|---|
| MEASURED | Directly reported by the applicable measurement tool, with supporting evidence. |
| CALCULATED | Derived from identified input values using a documented formula. |
| ESTIMATED | Produced through a documented estimation methodology. |
| NOT_MEASURED | The metric has not been measured. |
| NOT_AVAILABLE | The required data, model, library, tool capability, or evidence is unavailable. |
| NOT_APPLICABLE | The metric does not apply to the experiment, with documented technical justification. |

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

`research/asap7/methodology/PPA_METRICS.md`

---

## 12. RESEARCH METHODOLOGY AND TECHNICAL CONTROLS

The N200 ASAP7 research program must maintain controlled and reproducible technical procedures.

### 12.1 PDK provenance

Every experiment must identify the applicable ASAP7 v1.7 PDK revision and its provenance manifest.

The project must preserve:

- Upstream repository identity.
- Pinned commit.
- Submodule revisions.
- Local file inventory.
- SHA-256 checksums.
- Library selection.
- License review status.
- Technology-file dependencies.

Local checksums establish local inventory integrity. They do not independently authenticate vendor-published checksums.

### 12.2 Library configuration

Every experiment must identify:

- Standard-cell library.
- Timing-library files.
- Physical-library files.
- Process corner.
- Operating voltage.
- Temperature.
- Library configuration.
- Applicable technology files.

A library must not be treated as qualified merely because it is present in the repository.

Compatibility and technical suitability must be evaluated for the intended experiment.

### 12.3 Synthesis methodology

The controlled synthesis sequence must include:

1. Source and dependency validation.
2. RTL elaboration.
3. Hierarchy checks.
4. Structural checks.
5. Library loading.
6. Synthesis.
7. Technology mapping.
8. Mapped-netlist generation.
9. Unmapped-cell checks.
10. Area reporting.
11. Timing analysis.
12. Evidence archival.

Every synthesis run must identify its RTL, architecture, ISA, PDK, libraries, tools, and timing constraints.

### 12.4 Static timing analysis

Timing analysis must identify:

- Clock period.
- Clock uncertainty.
- Clock assumptions.
- Input and output delays.
- Operating conditions.
- Timing corner.
- Setup constraints.
- Hold constraints.
- Critical paths.
- Timing violations.

A timing constraint passing during synthesis does not establish post-route timing closure.

### 12.5 Physical-design methodology

When the required technology inputs and tools are available, the intended physical-design sequence is:

1. Technology and library configuration.
2. Floorplanning.
3. Power-distribution planning.
4. Placement.
5. Clock-tree synthesis.
6. Global routing.
7. Detailed routing.
8. Parasitic extraction.
9. Post-route timing analysis.
10. Physical-design audit.

Each stage requires documented inputs, outputs, and limitations.

DRC and LVS claims require suitable verification resources and valid execution evidence.

### 12.6 Power and energy estimation

Power and energy reports must identify:

- Power model.
- Library corner.
- Operating voltage.
- Temperature.
- Activity assumptions.
- Switching activity source.
- Clock assumptions.
- Measurement or estimation stage.

Power values derived without appropriate activity information or validated models must be classified as estimates or unavailable, as applicable.

### 12.7 Architectural and software verification

The research program must evaluate consistency across:

- Architecture specification.
- ISA specification.
- RTL.
- Runtime.
- Compiler.
- Emulator.
- Verification infrastructure.

The 512-bit architectural requirement must be tested at the architectural and implementation levels.

A declaration of 512-bit width alone does not establish functional conformance.

### 12.8 Reproducibility controls

Every significant experiment must preserve:

- Source revision.
- Architecture and ISA versions.
- Tool versions.
- PDK and library versions.
- Configuration files.
- Execution commands.
- Input checksums.
- Output artifacts.
- Error logs.
- Audit conclusions.

Results without sufficient execution metadata must not be considered fully reproducible.


---

## 13. AUTOMATION AND CONTINUOUS INTEGRATION

The N200 ASAP7 research program will maintain independent GitHub Actions workflows.

Planned automation includes:

- PDK manifest validation.
- PDK integrity verification.
- RTL structural validation.
- RTL elaboration.
- ISA consistency checks.
- Vector-width checks.
- 512-bit register and datapath verification.
- Lane-capacity tests.
- Mask and tail tests.
- Vector memory tests.
- Tensor and DMA verification.
- Synthesis execution.
- Technology mapping checks.
- Timing-report generation.
- Physical-design checks.
- Audit artifact generation.
- Reproducibility checks.

### 13.1 Workflow requirements

Every workflow must:

1. Use reproducible tool versions.
2. Record the source commit.
3. Preserve logs and artifacts.
4. Fail when required checks fail.
5. Distinguish skipped tests from passed tests.
6. Avoid treating missing tools as successful verification.
7. Keep historical evidence identifiable.
8. Avoid modifying unrelated project baselines.
9. Identify the applicable architecture and ISA revision.
10. Report its actual execution status.

Node.js 24 is the preferred permanent Node.js workflow baseline where Node.js is required.

Each workflow must identify the requirements it actually tests.

A green workflow does not establish a requirement that the workflow does not test.

A successful compilation does not establish functional conformance.

A successful simulation does not establish synthesis or physical-design readiness.

A successful synthesis does not establish post-route timing closure.

### 13.2 Workflow evidence

Each relevant workflow must preserve:

- Workflow name.
- Workflow run ID.
- Repository commit.
- Execution timestamp.
- Tool versions.
- Configuration.
- Job results.
- Test results.
- Logs.
- Generated artifacts.
- Failure details.

Historical workflow evidence must remain distinguishable from evidence generated by the redesigned N200.

---

## 14. PDK PROVENANCE AND ACQUISITION STATUS

The authoritative ASAP7 v1.7 provenance and acquisition information is maintained in:

`N200-ASAP7/docs/architecture/N200_ASAP7_MASTER_PLAN.md`

The provenance manifest is:

`pdk/manifests/ASAP7_V1_7_PROVENANCE_MANIFEST.json`

The acquisition audit recorded:

- Upstream repository identity.
- Pinned upstream commit.
- Five submodule commits.
- Local file inventory.
- Local SHA-256 inventory.
- Acquisition workflow execution evidence.

The recorded acquisition audit result was SUCCESS.

The audit does not establish complete PDK qualification.

The following activities remain separate qualification requirements:

- Manual license review.
- Independent vendor checksum authentication.
- Calibre deck acquisition and verification.
- Technical qualification of applicable libraries.
- Timing-library compatibility review.
- Physical-library and technology-file validation.
- Reproducible synthesis and physical-design configuration.

The recorded acquisition state must not be silently upgraded to synthesis readiness.

The project must preserve the original audit reports and manifest revisions.

Any subsequent acquisition or qualification activity must generate traceable evidence.

### 14.1 Synthesis readiness

**Current status: NOT READY FOR SYNTHESIS**

The acquisition audit has passed, but the required technical qualification and synthesis authorization have not been completed.

The following requirements remain outstanding:

- Complete applicable third-party license review.
- Verify vendor-provided checksums where available.
- Resolve Calibre availability and verification requirements.
- Validate selected standard-cell library compatibility.
- Validate timing-library configuration and operating conditions.
- Validate physical-library configuration and technology files.
- Establish reproducible Yosys and OpenROAD configurations.
- Identify and validate the RTL revision selected for the first synthesis.
- Complete the applicable technical and methodological reviews.
- Obtain explicit synthesis authorization.

The following value must remain unchanged until the applicable requirements are satisfied:

`ready_for_synthesis: false`

Approval of the global architectural redesign does not constitute approval to launch synthesis.

---

## 15. RESEARCH GOVERNANCE

The N200 ASAP7 research program must follow strict architectural, methodological, and repository governance.

### 15.1 Active architectural authority

The active architectural authority is:

- AINeuronX global architecture and competitiveness requirements.
- N200-ASAP7 Master Architecture and Research Plan v2.0.0.
- The approved N200 redesign decisions and subsequent formally approved revisions.

The following are historical references:

- N200 ISA v2.0.0.
- Previous N200 functional architecture.
- Previous N200 RTL revisions.
- Previous 75 MHz reference assumptions.
- Historical ICS55 V2 implementation and verification evidence.

These historical baselines must remain traceable.

They do not freeze the active redesign.

### 15.2 Authorized architectural modifications

The redesign authorizes modifications to:

- N200 ISA.
- Architectural state.
- Scalar execution.
- Vector execution.
- Tensor execution.
- Systolic execution.
- Memory architecture.
- DMA.
- Interconnect and NoC.
- Scheduling and execution control.
- RTL.
- Runtime.
- Compiler.
- Emulator.
- Verification infrastructure.
- ASAP7 implementation configurations.

All modifications must have:

- Technical justification.
- Identifiable revision.
- Traceable requirements.
- Appropriate verification.
- Updated documentation.
- Reproducible evidence.

No change may be represented as verified merely because it has been proposed, documented, or committed.

### 15.3 Research result integrity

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

### 15.4 Shared research governance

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

### 15.5 Repository independence

The N200 and N300 architecture projects must remain independent.

N200 research files and results belong to:

`RafaelBlockchain/AINeuronX-NeuronOS`

Future N300 research files and results belong to the independent N300 AI-CONCURRENT / N300 SINGULARITY repository.

No N300-specific implementation, experiment result, or workflow is to be merged into the N200 research program.

### 15.6 Historical evidence preservation

Previous ICS55 V2 and N200 ISA v2.0.0 evidence must remain preserved.

Historical evidence may be used to:

- Understand previous implementation decisions.
- Identify architectural limitations.
- Compare historical and redesigned behavior.
- Support regression analysis where applicable.
- Trace design evolution.

Historical evidence must not be presented as verification of the redesigned N200 unless the specific requirement and implementation are demonstrably identical and the evidence is applicable.

### 15.07. ASAP7 Research Engagement

`research/asap7/ASAP7_RESEARCH_ENGAGEMENT.md`

Introduces the AINeuronX N200 AI-NATIVE research program,
explains its independent use of the ASAP7 v1.7 predictive
PDK, documents research objectives and limitations, and
provides references and a channel for technical exchange.

---

## 16. N200 RESEARCH MILESTONES

Milestone status is based on documented evidence.

| ID | Milestone | Initial status |
|---|---|---|
| M01 | ASAP7 v1.7 provenance and acquisition | ACQUISITION_AUDITED |
| M02 | PDK licensing and technical qualification | PENDING |
| M03 | Yosys/OpenROAD configuration | PENDING |
| M04 | N200 global architecture and ISA v3.0 specification | IN PROGRESS |
| M05 | 512-bit RTL implementation | PENDING |
| M06 | Runtime/compiler/emulator alignment | PENDING |
| M07 | Functional and differential verification | PENDING |
| M08 | ASAP7 RTL compatibility | PENDING |
| M09 | First authorized technology synthesis | BLOCKED |
| M10 | 300 MHz timing characterization | PENDING |
| M11 | Physical-design evaluation | PENDING |
| M12 | Integrated N200-ASAP7 audit | PENDING |

### M01 — ACQUISITION_AUDITED

The upstream source identity, pinned commit, five submodule commits, and local inventory passed the acquisition audit.

This milestone has not achieved full technology qualification.

Remaining activities include:

- Manual license review.
- Independent vendor checksum authentication.
- Calibre deck acquisition and verification.
- Applicable library qualification.

### M02 — PENDING

Licensing and technical qualification must be completed for the intended use of the PDK and libraries.

### M03 — PENDING

The independent Yosys/OpenROAD toolchain must complete configuration and qualification.

### M04 — IN PROGRESS

The redesigned architecture and proposed ISA v3.0.0 must be specified and reviewed.

### M05 — PENDING

The RTL must implement the complete 512-bit architectural contract.

### M06 — PENDING

The runtime, compiler, and emulator must be aligned with the redesigned ISA and architecture.

### M07 — PENDING

Functional, differential, and architectural conformance evidence must be generated for the redesigned implementation.

### M08 — PENDING

The active RTL must be evaluated for compatibility with the selected ASAP7 libraries and synthesis flow.

### M09 — BLOCKED

First technology synthesis cannot begin until its prerequisites are completed and explicit synthesis authorization is granted.

### M10 — PENDING

The 300 MHz objective must be evaluated through reproducible timing analysis.

### M11 — PENDING

Physical-design evaluation depends on successful synthesis and the availability of qualified technology inputs.

### M12 — PENDING

The integrated audit depends on the availability of the required architectural, functional, synthesis, timing, and physical-design evidence.

Milestones must be approved based on documented evidence, not assumptions.

A milestone cannot be marked PASS until its acceptance criteria have been satisfied.

---

## 17. PROGRAM COMPLETION CRITERIA

The N200 ASAP7 research program is eligible for formal closure only when:

1. All 12 shared research lines have been evaluated in the N200 context.
2. All 58 N200-specific research lines have been evaluated.
3. The redesigned N200 architecture and applicable ISA requirements have been reviewed.
4. The complete 512-bit vector architectural contract has been implemented and verified.
5. Runtime, compiler, emulator, and RTL consistency has been evaluated.
6. Required experiment records and original evidence are preserved.
7. Missing and unavailable measurements are explicitly classified.
8. Failed and blocked experiments are documented.
9. Reproducibility requirements have been evaluated.
10. Architecture-specific results remain correctly separated.
11. The consolidated research documentation has been audited.
12. Outstanding technical issues have documented dispositions.
13. The applicable synthesis, timing, and physical-design evidence has been reviewed.
14. Formal engineering approval has been recorded.

A research program must not claim complete validation when required evidence is missing or unresolved.

Formal closure must identify the reviewed repository revision and the approval record.

A documented research closure does not automatically establish manufacturing readiness or commercial silicon qualification.

---

## 18. FINAL RESEARCH PRINCIPLES

The following principles govern the entire ASAP7 research program:

- Evidence takes precedence over assumptions.
- Measured, calculated, and estimated values remain distinguishable.
- Missing values are never replaced by zero.
- Experiment execution is independent of engineering validation.
- Engineering validation is independent of reproducibility.
- Individual metric availability is independent of experiment-level status.
- Shared methodology does not establish shared results.
- N200 and N300 research results remain independent.
- Historical N200 baselines remain preserved without freezing the redesign.
- The active N200 architecture must implement the complete 512-bit vector contract.
- N200 ISA v3.0.0 is the proposed redesign baseline.
- 300 MHz is a design objective, not an achieved result.
- ASAP7 predictive results are never represented as fabricated silicon results.
- Synthesis requires applicable technical qualification and explicit authorization.
- Physical-design and timing claims require corresponding execution evidence.
- N300 research maintains its own architecture, repository, configurations, and evidence.
- No research result may be promoted beyond the scope of its actual verification.

The ultimate objective is to establish a technically defensible, reproducible, and auditable research foundation for the redesigned AINeuronX N200 AI-NATIVE architecture, followed by an independent and equally rigorous research program for N300 AI-CONCURRENT.

---

## 19. DOCUMENT CONTROL

**Document:** `research/asap7/README.md`

**Document Version:** `2.0.0`

**Architecture:** `AINeuronX N200 AI-NATIVE — Global Redesign`

**Proposed ISA:** `N200 ISA v3.0.0`

**Technology Research Platform:** `ASAP7 v1.7 Predictive 7 nm FinFET PDK`

**N200 Research Scope:** `12 Shared + 58 N200-Specific Research Lines`

**Future N300 Research Scope:** `36 N300-Specific + 12 Shared Research Lines`

**Program Status:** `N200 GLOBAL REDESIGN AND ASAP7 RESEARCH ACTIVE`

**Synthesis Readiness:** `NOT READY FOR SYNTHESIS`

**Synthesis Authorization:** `NOT APPROVED`

---

**AINeuronX N200 AI-NATIVE**

ASAP7 Research Program

Document Version: `2.0.0`

END OF DOCUMENT.

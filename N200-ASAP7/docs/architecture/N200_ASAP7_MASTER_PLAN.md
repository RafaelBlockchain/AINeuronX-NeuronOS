
# AINeuronX N200-ASAP7

# MASTER ARCHITECTURE AND RESEARCH PLAN

**Document ID:** N200-ASAP7-MASTER-PLAN-001  
**Version:** 2.0.0  
**Status:** ACTIVE — FULL ARCHITECTURAL REDESIGN / ASAP7 RESEARCH  
**Project:** AINeuronX N200 AI-NATIVE  
**Research Platform:** N200-ASAP7  
**Target PDK:** ASAP7 v1.7  
**Technology Classification:** Predictive 7 nm FinFET research PDK  
**Primary Synthesis Tool:** Yosys  
**Physical Design Tool:** OpenROAD  
**Timing Analysis:** OpenSTA  
**ISA Baseline:** N200 ISA v3.0.0 — Proposed Engineering Baseline  
**Vector Architecture:** 512-bit functional execution target  
**Primary Frequency Objective:** 300 MHz — Not Yet Achieved  
**Synthesis Authorization:** NOT APPROVED

---

# 1. PURPOSE AND SCOPE

## 1.1 Purpose

The AINeuronX N200-ASAP7 project establishes the experimental architecture, RTL redesign, verification, synthesis preparation, and physical-design research program for the N200 AI-NATIVE platform.

The project is intended to prepare N200 for a complete AI-oriented architectural implementation and evaluation using the ASAP7 v1.7 predictive technology platform.

The redesign is authorized to modify the N200 architecture, instruction-set architecture, RTL, execution datapaths, memory interfaces, runtime integration, verification infrastructure, and supporting documentation where technically necessary.

The central objective is to ensure that the N200 architecture implements its intended 512-bit vector capability as a functional end-to-end system rather than merely declaring a 512-bit register width.

The project also establishes 300 MHz as the primary experimental design-frequency objective.

Neither 512-bit end-to-end conformance nor 300 MHz timing closure may be declared achieved until the corresponding engineering evidence exists.

## 1.2 Research objectives

The N200-ASAP7 program will investigate:

- Complete 512-bit vector execution.
- AI-oriented scalar and vector execution.
- Tensor and matrix computation.
- Systolic execution structures.
- Memory bandwidth and data movement.
- Register-file implementation.
- Datapath organization.
- Control and instruction scheduling.
- Interconnect and NoC scalability.
- Timing closure at the 300 MHz design objective.
- Area, power, and energy characteristics.
- Physical-design feasibility.
- Reproducible implementation and verification.

## 1.3 Project scope

The scope includes:

1. N200 architectural redesign.
2. N200 ISA v3.0.0 engineering specification.
3. RTL redesign and implementation.
4. Full-width vector datapath.
5. Scalar/vector/tensor execution integration.
6. Memory subsystem redesign.
7. Register and mask architecture.
8. Execution control and scheduling.
9. Verification and conformance.
10. Runtime, compiler, and emulator compatibility.
11. ASAP7 PDK qualification.
12. Synthesis preparation and authorization.
13. Physical-design research.
14. PPA measurement and reporting.
15. Reproducibility and independent audit.

## 1.4 Technology limitations

ASAP7 v1.7 is a predictive academic research PDK.

It is not a foundry-qualified manufacturing process.

The use of ASAP7 does not establish:

- Commercial manufacturing readiness.
- Actual silicon performance.
- Production yield.
- Tape-out readiness.
- Commercial operating frequency.
- Guaranteed power consumption.
- Qualified production signoff.

All ASAP7 conclusions must remain within the evidence and limitations of the available technology models, libraries, tools, and verification resources.

---

# 2. ARCHITECTURAL REDESIGN AUTHORIZATION

## 2.1 Authorization

The N200 AI-NATIVE architectural redesign is authorized.

The redesign may modify any architectural or implementation component required to achieve the defined N200 objectives.

This authorization includes:

- ISA redesign.
- Instruction encoding changes.
- Register architecture changes.
- Vector execution changes.
- Tensor execution changes.
- Datapath changes.
- Memory architecture changes.
- Execution scheduling changes.
- Control logic changes.
- RTL modifications.
- Runtime integration.
- Compiler integration.
- Emulator changes.
- Verification changes.
- Documentation changes.

The redesign must be implemented through controlled revisions with traceable technical decisions.

## 2.2 Historical baseline

The following are historical reference baselines:

- N200 ISA v2.0.0.
- Previous N200 functional RTL.
- Previous ICS55 V2 implementation.
- Previous verification reports.
- Previous 75 MHz reference.
- Previous architecture and performance assumptions.

These historical artifacts must remain traceable.

They are not immutable technical constraints on the newly authorized N200 redesign.

## 2.3 ICS55 V2 status

ICS55 V2 is no longer the active implementation priority for the N200 redesign.

The ASAP7 research line becomes the active technology research route.

Existing ICS55 V2 source files, reports, workflows, and historical evidence must be preserved for traceability.

No additional ICS55 V2 development is required by this master plan unless explicitly authorized through a separate decision.

The N200 redesign must not be constrained by the previous ICS55 V2 implementation.

## 2.4 Historical evidence preservation

The project must preserve:

- Historical RTL.
- Historical ISA specifications.
- Historical testbenches.
- Historical CI results.
- Historical simulation reports.
- Historical commits.
- Historical frequency references.
- Previous architectural decisions.

Historical evidence must not be rewritten to imply that it validated the new architecture.

New architecture and verification results must identify their own source revisions and baselines.

## 2.5 Engineering change control

Every significant architectural modification must identify:

- Change identifier.
- Affected architectural component.
- Previous behavior.
- New behavior.
- Technical justification.
- ISA impact.
- RTL impact.
- Runtime and compiler impact.
- Verification requirements.
- Compatibility impact.
- Review status.

No architectural change may be considered validated solely because the corresponding RTL compiles.

---

# 3. N200 ARCHITECTURAL OBJECTIVES

## 3.1 Primary architectural objective

The N200 AI-NATIVE redesign must establish a balanced AI-oriented architecture with complete functional integration.

The design must optimize the combined system rather than maximize an isolated component.

The optimization scope includes:

- Compute throughput.
- Data movement.
- Memory access.
- Vector execution.
- Tensor execution.
- Systolic computation.
- Control overhead.
- Power and energy.
- Timing.
- Physical implementation.
- Software usability.

## 3.2 Optimization policy

**Market positioning:** Balanced.

**Engineering optimization:** All relevant architectural dimensions.

The architecture must avoid optimizing one subsystem at the expense of the complete execution system.

For example:

- A wider register file is insufficient without corresponding datapath capability.
- A wide datapath is insufficient without suitable memory delivery.
- A high clock target is insufficient without timing closure.
- Tensor instructions are insufficient without functional execution units.
- A systolic array is insufficient without correct dataflow and integration.
- A compiler instruction is insufficient without hardware or runtime implementation.

## 3.3 AI-native execution requirements

The architecture must support efficient execution of AI-oriented workloads through a coordinated execution model.

The design must evaluate:

- Scalar control operations.
- Vector arithmetic.
- Tensor operations.
- Matrix multiplication.
- Multiply-accumulate operations.
- Reduction operations.
- Data conversion.
- Masked execution.
- Memory transfers.
- Systolic execution.
- Workload scheduling.

The architecture must maintain clear and verifiable semantics for every implemented operation.

## 3.4 End-to-end architecture

The N200 architecture must be evaluated as an integrated system:

1. Instruction definition.
2. Instruction decoding.
3. Architectural state.
4. Register access.
5. Execution scheduling.
6. Operand delivery.
7. Functional execution.
8. Memory access.
9. Result generation.
10. Writeback.
11. Exception and control handling.
12. Software-visible behavior.

A feature is not considered implemented merely because one layer contains its declaration.

---

# 4. FULL 512-BIT VECTOR ARCHITECTURE

## 4.1 Mandatory design objective

The N200 vector architecture targets complete 512-bit functional execution.

The intended architectural vector-register organization is:

**32 vector registers × 512 bits each.**

This establishes 16,384 bits of architectural vector-register state per architectural context.

The design must verify the implementation and accessibility of the complete vector width.

## 4.2 Functional meaning

A 512-bit declaration does not establish a 512-bit implementation.

The following layers must be evaluated independently:

1. Architectural register width.
2. Physical register storage.
3. Register read paths.
4. Register write paths.
5. Operand forwarding.
6. Execution datapath.
7. Arithmetic units.
8. Logical units.
9. Permutation and shuffle operations.
10. Mask handling.
11. Tail handling.
12. Vector memory operations.
13. Load and store paths.
14. Writeback.
15. Runtime representation.
16. Compiler representation.
17. Emulator behavior.
18. Verification coverage.

The complete 512-bit conformance claim requires evidence across all applicable layers.

## 4.3 Vector register architecture

The architectural target is:

| Property | Target |
|---|---|
| Vector registers | 32 |
| Width per register | 512 bits |
| Total vector state | 16,384 bits |
| Lane organization | Element-type dependent |
| Register aliasing | Defined by ISA semantics |
| Mask support | Required |
| Tail handling | Required |
| Reset behavior | Explicitly specified |

The implementation must define the physical storage and access strategy.

Any banking, segmentation, multi-cycle access, or internal subdivision must preserve the architectural semantics of a complete 512-bit register.

An internal implementation may use multiple physical structures only if the complete architectural operation remains correct and verifiable.

## 4.4 Lane organization

The vector architecture must support lane organization according to the active element format.

The implementation must document:

- Element width.
- Number of active lanes.
- Lane ordering.
- Bit ordering.
- Signedness.
- Arithmetic behavior.
- Overflow behavior.
- Mask interpretation.
- Tail behavior.
- Alignment requirements.

The architecture must not assume that every element format uses the same number of lanes.

## 4.5 Vector datapath

The vector datapath must support the operations defined by the approved ISA baseline.

The implementation must evaluate:

- Addition.
- Subtraction.
- Multiplication.
- Multiply-accumulate.
- Comparisons.
- Logical operations.
- Shifts.
- Reductions.
- Permutations.
- Conversions.
- Masked operations.
- Data movement.

Each operation must have a defined execution path and result behavior.

The design must identify whether an operation is implemented through:

- A single-cycle datapath.
- A pipelined datapath.
- A multi-cycle execution unit.
- A shared functional unit.
- A specialized execution unit.

No implementation strategy may silently alter the architectural result.

## 4.6 Mask and tail behavior

Mask and tail handling are mandatory architectural features.

The ISA and RTL must define:

- Mask register organization.
- Active mask bits.
- Masked-off destination behavior.
- Tail policy.
- Lane preservation.
- Out-of-range lane behavior.
- Exception behavior.
- Interaction with vector length.

Masked-off elements must follow the defined architectural preservation rules.

Tail behavior must be deterministic and testable.

## 4.7 Vector memory interface

The memory subsystem must be evaluated for full-width vector data movement.

The design must define:

- Vector load semantics.
- Vector store semantics.
- Address generation.
- Alignment.
- Memory ordering.
- Access boundaries.
- Partial transfers.
- Masked transfers.
- Exception behavior.
- Data assembly and disassembly.
- Interaction with cache and memory hierarchy.

A 512-bit architectural register does not imply a 512-bit physical memory bus.

Any narrower internal transfer must preserve the defined architectural operation and be evaluated for latency, throughput, and bandwidth.

## 4.8 512-bit acceptance requirements

The 512-bit objective requires:

- Correct architectural register behavior.
- Complete read/write functionality.
- Correct execution semantics.
- Correct mask behavior.
- Correct tail behavior.
- Correct vector memory behavior.
- Correct writeback.
- Runtime compatibility.
- Compiler compatibility.
- Emulator agreement.
- Differential verification.
- Reproducible test evidence.

A partial result must be reported as partial.

The phrase **512-bit end-to-end conformance** is reserved for a completed and verified implementation.

---

# 5. N200 ISA v3.0.0 ENGINEERING BASELINE

## 5.1 Version policy

The new engineering baseline is:

**N200 ISA v3.0.0 — Proposed Engineering Baseline.**

N200 ISA v2.0.0 is retained as historical reference.

The new ISA must be developed and reviewed as a coherent architecture.

The redesign must not introduce an unnecessary version 2.1 intermediate baseline.

## 5.2 ISA authority

The ISA specification defines the externally visible architectural behavior.

RTL, runtime, compiler, emulator, and verification implementations must conform to the same approved semantics.

The ISA specification must define:

- Instruction encoding.
- Instruction decoding.
- Architectural state.
- Execution model.
- Scalar instructions.
- Vector instructions.
- Tensor instructions.
- Memory instructions.
- Agent-oriented instructions, where defined.
- Exceptions.
- Control flow.
- Privilege and access rules, where applicable.
- Reserved encodings.
- Compatibility rules.

## 5.3 ISA design requirements

The ISA must be evaluated for:

- Completeness.
- Consistency.
- Orthogonality.
- Encoding efficiency.
- Decode complexity.
- Implementation feasibility.
- Compiler usability.
- Runtime compatibility.
- Verification feasibility.
- AI workload suitability.

Instruction additions must have a clear architectural purpose.

Duplicate or redundant operations should be avoided unless justified by measurable implementation or programming benefits.

## 5.4 Architectural state

The ISA specification must define all architectural state explicitly.

This includes:

- Scalar register state.
- Vector register state.
- Mask state.
- Vector length state.
- Control and status state.
- Program sequencing state.
- Memory-related state.
- Exception state.
- Any additional state introduced by the redesign.

For each state element, specify:

- Width.
- Count.
- Access rules.
- Reset behavior.
- Read behavior.
- Write behavior.
- Aliasing behavior.
- Reserved values.
- Exception conditions.

## 5.5 Instruction encoding

Instruction encoding must be documented before implementation is treated as complete.

The specification must define:

- Instruction width.
- Field positions.
- Opcode allocation.
- Operand fields.
- Immediate fields.
- Format selection.
- Reserved encodings.
- Decode behavior.
- Illegal instruction behavior.

Encoding decisions must be reviewed for future extensibility without sacrificing current implementation clarity.

## 5.6 Scalar instruction set

The scalar instruction set must define the operations required for:

- Integer arithmetic.
- Logical operations.
- Comparisons.
- Shifts.
- Control flow.
- Address generation.
- Data movement.
- Memory access.
- Status and control operations.

Each instruction must specify operand behavior, destination behavior, exceptions, and execution semantics.

## 5.7 Vector instruction set

The vector instruction set must define operations that use the full architectural vector model.

It must specify:

- Element formats.
- Lane behavior.
- Vector length.
- Masks.
- Tail policy.
- Arithmetic semantics.
- Overflow semantics.
- Conversions.
- Reductions.
- Memory operations.
- Result behavior.

The ISA must distinguish architectural vector width from active element count.

## 5.8 Tensor instruction set

The tensor instruction set must define the architectural semantics for AI-oriented tensor operations.

The specification must cover applicable operations such as:

- Matrix multiplication.
- Tensor multiply-accumulate.
- Dot products.
- Accumulation.
- Reduction.
- Data format conversion.
- Tensor data movement.
- Systolic execution control, where architecturally exposed.

Each operation must define:

- Input formats.
- Output formats.
- Accumulator behavior.
- Rounding.
- Saturation or modular behavior.
- Overflow.
- Data layout.
- Memory interaction.
- Completion behavior.
- Exception behavior.

## 5.9 Numeric formats

The architecture must maintain a formally documented numeric-format model.

The ISA and implementation must identify the supported formats and their exact semantics.

The design must specify:

- Bit width.
- Exponent and significand structure.
- Signedness.
- Rounding modes.
- Conversion behavior.
- Overflow behavior.
- Underflow behavior.
- NaN and infinity behavior where applicable.
- Accumulation precision.

A format must not be advertised as implemented until its datapath and verification requirements are satisfied.

## 5.10 ISA implementation status

The ISA v3.0.0 baseline remains proposed until its specification and implementation reviews are complete.

The following classifications must remain distinct:

- Proposed.
- Specified.
- Reviewed.
- Implemented.
- Functionally verified.
- Differentially verified.
- Approved.

Publication of an ISA document does not independently establish implementation conformance.

---

# 6. EXECUTION MODEL AND AI COMPUTE

## 6.1 Execution model

The N200 execution model must coordinate scalar, vector, tensor, and memory operations.

The architecture must document:

- Instruction issue.
- Decode.
- Operand acquisition.
- Dependency handling.
- Scheduling.
- Execution.
- Completion.
- Writeback.
- Exception handling.

The model must identify the ordering and interaction rules between execution classes.

## 6.2 Scalar and vector coordination

Scalar control operations must be able to manage vector execution without creating undefined architectural behavior.

The design must define:

- Scalar-to-vector operand transfer.
- Vector-to-scalar result transfer.
- Control dependencies.
- Vector length configuration.
- Mask configuration.
- Synchronization.
- Exception propagation.

## 6.3 Tensor execution coordination

Tensor execution must be integrated into the architectural execution model.

The design must specify how tensor operations acquire operands, access memory, use accumulators, produce results, and report completion.

The architecture must distinguish tensor instructions from implementation-specific micro-operations.

## 6.4 Systolic execution

Systolic structures are part of the N200 AI compute research scope.

The implementation must evaluate:

- Dataflow.
- Operand distribution.
- Accumulator placement.
- Interconnect.
- Boundary behavior.
- Tile organization.
- Scaling.
- Backpressure.
- Result collection.
- Verification.

Existing 8×8, 16×16, and 32×32 ICS55 simulation evidence is historical evidence for the previous implementation.

It does not independently establish conformance of the redesigned ASAP7 implementation.

## 6.5 Execution performance

Performance must be evaluated using reproducible workloads.

The project must distinguish:

- Peak theoretical throughput.
- RTL-level operation rate.
- Synthesized throughput estimates.
- Physical timing-limited throughput.
- Measured workload performance.

No peak performance claim may be derived solely from register width, nominal clock frequency, or operation count.

---

# 7. MEMORY SUBSYSTEM AND DATA MOVEMENT

## 7.1 Memory architecture objective

The memory subsystem must supply data efficiently to the scalar, vector, and tensor execution units.

The architecture must be evaluated as a complete data-delivery system.

## 7.2 Required components

The memory design must document:

- Register files.
- Local operand storage.
- Cache structures, where implemented.
- SRAM interfaces.
- External memory interfaces.
- Load/store units.
- Address generation.
- Data alignment.
- Memory arbitration.
- Interconnect.
- Buffering.
- Access ordering.
- Error handling.

## 7.3 Bandwidth requirements

The design must evaluate the bandwidth required to sustain the intended compute workload.

The analysis must consider:

- Vector width.
- Active lanes.
- Element formats.
- Tensor dimensions.
- Systolic utilization.
- Operand reuse.
- Memory latency.
- Burst length.
- Port count.
- Banking.
- Contention.
- Read/write balance.

A compute unit must not be considered optimally implemented if its required operand bandwidth is unsupported by the memory subsystem.

## 7.4 Memory verification

Verification must include:

- Address correctness.
- Data integrity.
- Alignment.
- Boundary accesses.
- Masked accesses.
- Partial accesses.
- Concurrent requests.
- Arbitration.
- Backpressure.
- Ordering.
- Error and exception behavior.

## 7.5 Memory performance reporting

Memory performance reports must distinguish:

- Theoretical bandwidth.
- Configured interface bandwidth.
- Simulated transfer rate.
- Synthesized implementation capability.
- Physical timing-limited capability.

Unmeasured bandwidth must not be reported as achieved.

---

# 8. RTL REDESIGN AND IMPLEMENTATION POLICY

## 8.1 RTL redesign

The N200 RTL may be modified to implement the approved architectural redesign.

The redesign must prioritize functional correctness, architectural clarity, implementation feasibility, and verification.

## 8.2 RTL organization

The project must maintain clear separation between:

- Architectural definitions.
- Instruction decode.
- Control logic.
- Scalar execution.
- Vector execution.
- Tensor execution.
- Memory interfaces.
- Register storage.
- Interconnect.
- Top-level integration.
- Verification infrastructure.

The final organization may change as implementation evolves, but module responsibilities must remain documented.

## 8.3 Design quality

RTL must be evaluated for:

- Synthesizability.
- Latch inference.
- Width correctness.
- Signedness correctness.
- Reset behavior.
- Clock-domain assumptions.
- Parameter consistency.
- Timing-sensitive structures.
- Resource sharing.
- Fanout.
- Critical paths.
- Unused logic.
- Incomplete assignments.
- Undefined behavior.

## 8.4 Parameterization

Parameters must have explicit legal ranges and documented effects.

The design must avoid configurations that compile but violate architectural requirements.

The 512-bit vector width must not be accidentally reduced by a parameter default or synthesis configuration.

## 8.5 Source traceability

Every experimental RTL revision must record:

- Repository.
- Branch.
- Commit.
- Source file.
- Module identity.
- Architecture revision.
- ISA revision.
- Configuration.
- Verification status.

Historical RTL must remain identifiable.

## 8.6 Implementation acceptance

RTL acceptance requires more than successful parsing or compilation.

Applicable checks include:

- Elaboration.
- Lint.
- Structural checks.
- Simulation.
- Assertions.
- Differential testing.
- Functional coverage.
- Synthesis compatibility.
- Width and truncation checks.
- Integration verification.

---

# 9. SOFTWARE AND TOOLCHAIN COHERENCE

## 9.1 Software alignment

The N200 ISA and RTL redesign must remain aligned with the software implementation.

The project must evaluate the impact on:

- Runtime.
- Compiler.
- Emulator.
- Instruction decoder.
- Binary representation.
- Test infrastructure.
- Documentation.
- Developer interfaces.

## 9.2 Runtime requirements

The runtime must implement the architectural semantics exposed by the ISA.

It must not simulate unsupported instructions as though they were implemented.

The runtime must identify unsupported operations and incompatible ISA revisions explicitly.

## 9.3 Compiler requirements

The compiler must preserve:

- Instruction semantics.
- Register constraints.
- Vector widths.
- Numeric formats.
- Memory semantics.
- Mask behavior.
- Tensor operation semantics.
- Exception behavior.

Compiler support must be tested against the corresponding ISA and runtime revisions.

## 9.4 Emulator requirements

The emulator must serve as an independent functional reference where practical.

It must provide:

- Architectural state tracking.
- Instruction semantics.
- Vector operation behavior.
- Tensor operation behavior.
- Memory behavior.
- Exception behavior.
- Differential comparison support.

## 9.5 Software conformance

Software validation must identify:

- ISA version.
- Runtime version.
- Compiler version.
- Emulator version.
- Test suite version.
- Source revision.
- Execution result.

A software test passing against an obsolete ISA baseline does not establish conformance with ISA v3.0.0.

---

# 10. VERIFICATION STRATEGY

## 10.1 Verification objective

The redesigned N200 must be verified against the new architectural and ISA baseline.

Verification must be performed at multiple levels.

## 10.2 Required verification levels

1. Specification consistency.
2. Instruction encoding validation.
3. Instruction decoder verification.
4. Architectural state verification.
5. Scalar instruction verification.
6. Vector instruction verification.
7. Full-width 512-bit operation verification.
8. Mask and tail verification.
9. Tensor instruction verification.
10. Memory verification.
11. Systolic verification.
12. Top-level integration.
13. Runtime and emulator comparison.
14. Compiler-generated execution.
15. Regression verification.

## 10.3 Differential verification

Where an independent reference model exists, RTL execution must be compared against it.

The comparison must use identical:

- Instructions.
- Input operands.
- Architectural initial state.
- Memory contents.
- Execution conditions.
- Expected exceptions.

Discrepancies must be recorded and resolved.

## 10.4 512-bit verification

The verification environment must include tests that exercise the complete 512-bit architectural width.

Tests must cover:

- All supported element widths.
- Multiple lane configurations.
- Register read/write.
- Arithmetic.
- Logical operations.
- Comparisons.
- Reductions.
- Permutations.
- Masks.
- Tail handling.
- Vector loads.
- Vector stores.
- Writeback.
- Boundary conditions.
- Aliasing behavior.
- Exception behavior.

A test that exercises only a subset of the vector bits must not be reported as full-width verification.

## 10.5 Tensor verification

Tensor verification must cover:

- Input format handling.
- Operand layout.
- Arithmetic.
- Accumulation.
- Rounding.
- Overflow.
- Result layout.
- Memory interaction.
- Systolic integration.
- Boundary conditions.

## 10.6 Verification evidence

Every verification report must identify:

- Testbench.
- DUT revision.
- ISA revision.
- Configuration.
- Simulator or tool version.
- Execution command.
- Test count.
- Pass count.
- Failure count.
- Skipped tests.
- Coverage status.
- Logs.
- Artifacts.

A green workflow must not be interpreted as proof of untested architectural requirements.

---

# 11. ASAP7 PDK PROVENANCE AND INTEGRITY


## 11.1 Authoritative source

The current audited upstream repository is:

`https://github.com/The-OpenROAD-Project/asap7`

Target release:

**ASAP7 v1.7**

Pinned upstream commit:

`d24f8b857ff74cf5b21ab18a7e1b11a3954c449b`

## 11.2 Verified submodule revisions

| Submodule | Pinned commit |
|---|---|
| asap7_pdk_r1p7 | `58d72c9d291e186a77468586ab0c43d8a21eda6a` |
| asap7_sram_0p0 | `522eeccbccefcd66e61893fa1059df24d95e9f86` |
| asap7sc6t_26 | `390b49923f5e9acb4f0a945c2590c5627c89bcdb` |
| asap7sc7p5t_27 | `adb6d0d354e76e46a782ad06498f1977257d5742` |
| asap7sc7p5t_28 | `f970bd3c3292b79ae4d022a3ec80533534614066` |

These identifiers describe the previously audited acquisition baseline. Any change must be recorded and re-audited.

## 11.3 Acquisition audit evidence

Previously recorded acquisition evidence:

- Workflow run: `50026244908`.
- Result: `SUCCESS`.
- Acquisition script: `pdk/asap7/acquire_and_verify.py`.
- Script version: `1.1.3`.
- Provenance manifest: `pdk/manifests/ASAP7_V1_7_PROVENANCE_MANIFEST.json`.
- Manifest version: `1.1.1`.

Previously recorded inventory:

- 9,653 regular files.
- 20 symbolic links.
- 10,064,371,235 total bytes.
- 38 timing-library resources.
- 101 physical-library resources.
- 38 auxiliary technology resources.
- 13 potential license-file candidates.

These figures describe the audited acquisition inventory. They are not a claim of complete PDK qualification.

## 11.4 Integrity policy

The project must preserve:

- Upstream repository identity.
- Pinned commit.
- Submodule revisions.
- File inventory.
- SHA-256 checksums.
- Retrieval metadata.
- License information.
- Local modifications.
- Derived files.
- Audit reports.

Local checksums establish local inventory integrity.

They do not independently authenticate files against vendor-published checksums.

## 11.5 License and qualification requirements

The following remain separate qualification requirements:

- Manual license review.
- Vendor checksum authentication, where available.
- Library compatibility review.
- Timing model review.
- Physical abstract review.
- Technology file review.
- Rule-deck availability.
- Tool compatibility.
- Reproducible PDK integration.

The acquisition audit does not establish any of these requirements as automatically complete.

## 11.6 Manufacturing status

ASAP7 v1.7 must be classified as a predictive research PDK.

It must not be represented as a foundry-qualified or commercially manufacturable process.

The provenance manifest must retain the actual qualification status.

The existing `ready_for_synthesis: false` value must not be changed merely because acquisition passed.

---

# 12. PROJECT DIRECTORY AND ARTIFACT ORGANIZATION

The project must preserve a traceable separation between architecture, methodology, technology, implementation, and evidence.

Expected organization:

```text
N200-ASAP7/
├── docs/
│   ├── architecture/
│   │   └── N200_ASAP7_MASTER_PLAN.md
│   ├── methodology/
│   └── audits/
├── pdk/
│   ├── asap7/
│   └── manifests/
├── rtl/
├── constraints/
├── synthesis/
├── physical_design/
├── verification/
├── reports/
└── .github/
    └── workflows/
```

The actual repository may contain additional directories.

Each artifact must have a documented purpose and owner.

## 12.1 Architecture documentation

Architecture documents define intended behavior and implementation requirements.

## 12.2 Methodology documentation

Methodology documents define how experiments are configured, executed, measured, and reproduced.

## 12.3 PDK directory

The PDK directory contains acquired technology resources and associated provenance evidence.

## 12.4 RTL directory

The RTL directory contains experimental N200 implementation sources and traceable adaptations.

## 12.5 Constraints directory

The constraints directory contains clock, timing, operating-condition, and implementation assumptions.

## 12.6 Synthesis directory

The synthesis directory contains synthesis scripts, configurations, and generated outputs.

## 12.7 Physical-design directory

The physical-design directory contains floorplanning, placement, clock-tree, routing, and extraction configurations.

## 12.8 Verification directory

The verification directory contains testbenches, assertions, reference models, and verification reports.

## 12.9 Reports directory

The reports directory contains reproducible experiment outputs and audit conclusions.

## 12.10 Workflow directory

GitHub Actions workflows must validate the relevant documentation, source, and experiment artifacts.

No workflow may claim that an unexecuted stage has passed.


---

# 13. TIMING ARCHITECTURE AND 300 MHz OBJECTIVE

## 13.1 Primary frequency objective

The primary N200 experimental design-frequency objective is:

**300 MHz**

The corresponding nominal clock period is:

**3.333333 ns**

This is a design objective, not an achieved frequency.

## 13.2 Frequency baseline policy

The historical 75 MHz reference belongs to the previous N200 implementation baseline.

It is not a mandatory frequency ceiling for the redesigned N200 architecture.

The redesigned N200 must be evaluated against the 300 MHz objective using the actual implementation evidence.

Historical 75 MHz reports must remain available for historical comparison.

They must not be presented as proof of the redesigned implementation's timing capability.

## 13.3 Timing requirements

The 300 MHz objective requires evaluation of:

- Clock definition.
- Clock uncertainty.
- Input delays.
- Output delays.
- Clock latency.
- Setup constraints.
- Hold constraints.
- False paths.
- Multicycle paths.
- Clock-domain crossings.
- Process corner.
- Voltage.
- Temperature.
- Library timing models.
- Parasitic extraction.
- Critical-path analysis.

All timing assumptions must be documented.

## 13.4 Timing stages

Timing evidence must be classified by implementation stage.

| Stage | Evidence |
|---|---|
| RTL analysis | Structural and preliminary timing observations |
| Synthesis | Mapped netlist timing estimates |
| Placement | Placement-aware timing |
| CTS | Clock-tree-aware timing |
| Global routing | Routing-aware timing estimates |
| Detailed routing | Routed timing |
| Post-route analysis | Extracted parasitic timing |
| Signoff-equivalent analysis | Only when qualified resources and methodology exist |

A result from one stage must not be represented as a result from a later stage.

## 13.5 Timing acceptance

A 300 MHz timing claim requires evidence that the applicable timing constraints are satisfied.

The report must identify:

- Exact RTL revision.
- Exact ISA revision.
- PDK revision.
- Library revision.
- Tool versions.
- Process corner.
- Voltage.
- Temperature.
- Clock period.
- Clock uncertainty.
- Critical path.
- Setup slack.
- Hold slack.
- Violations.
- Measurement stage.

A synthesis estimate alone does not establish physical timing closure.

## 13.6 Frequency result classifications

Frequency results must use explicit classifications:

- NOT TESTED.
- NOT MEASURED.
- ESTIMATED.
- TIMING FAIL.
- TIMING PASS AT SYNTHESIS.
- TIMING PASS AT PLACEMENT.
- TIMING PASS POST-ROUTE.
- NOT QUALIFIED FOR SIGNOFF.

The applicable stage must always be identified.

## 13.7 No unsupported frequency claims

The project must not claim:

- 300 MHz achieved without timing evidence.
- Physical timing closure based only on RTL simulation.
- Signoff timing based only on synthesis.
- All-corner closure based on a single process corner.
- Guaranteed silicon frequency from predictive PDK results.

---

# 14. SYNTHESIS METHODOLOGY

## 14.1 Synthesis objective

Synthesis is intended to evaluate the redesigned N200 RTL against the qualified subset of the ASAP7 v1.7 technology libraries.

The synthesis process must be reproducible and isolated.

## 14.2 Primary toolchain

Expected tools:

- Yosys.
- OpenROAD.
- OpenSTA.
- Supporting technology and library utilities.

Exact tool versions must be recorded for every experiment.

## 14.3 Synthesis preparation

Before synthesis can be authorized, the project must complete:

1. PDK provenance review.
2. License review.
3. Library selection.
4. Library compatibility review.
5. RTL source qualification.
6. RTL elaboration.
7. Structural validation.
8. Synthesis script review.
9. Timing constraint review.
10. Toolchain qualification.
11. Reproducibility review.
12. Explicit synthesis authorization.

## 14.4 Synthesis execution sequence

After authorization, the controlled sequence is:

1. Validate repository revision.
2. Validate source checksums.
3. Validate RTL dependencies.
4. Execute elaboration.
5. Execute hierarchy checks.
6. Execute structural checks.
7. Load qualified technology libraries.
8. Execute synthesis.
9. Perform technology mapping.
10. Generate the mapped netlist.
11. Execute mapped-netlist checks.
12. Generate area statistics.
13. Generate timing reports.
14. Record warnings and errors.
15. Archive all outputs.

## 14.5 Synthesis measurements

The experiment must collect applicable measurements:

- Total cell count.
- Sequential cell count.
- Combinational cell count.
- Cell area.
- Sequential area.
- Combinational area.
- Cell utilization, where applicable.
- Critical path.
- Estimated delay.
- Estimated maximum frequency.
- Unmapped cells.
- Unsupported constructs.
- Synthesis warnings.
- Memory inference results.
- Register implementation results.
- Logic depth.

## 14.6 Synthesis limitations

Synthesis does not establish:

- Placement feasibility.
- Routing feasibility.
- Clock-tree quality.
- Post-route timing.
- Signoff DRC.
- Signoff LVS.
- Manufacturing readiness.

All synthesis reports must identify the exact measurement stage.

---

# 15. PHYSICAL-DESIGN METHODOLOGY

## 15.1 Physical-design objective

The physical-design research must evaluate whether the redesigned N200 architecture can be implemented using the available ASAP7 research resources.

## 15.2 Intended implementation stages

1. Technology configuration.
2. Floorplanning.
3. Core and die definition.
4. Power-distribution planning.
5. Placement.
6. Placement optimization.
7. Clock-tree synthesis.
8. Global routing.
9. Detailed routing.
10. Parasitic extraction.
11. Post-route timing analysis.
12. Physical-design audit.

## 15.3 Physical-design metrics

Applicable metrics include:

- Core area.
- Die area.
- Standard-cell area.
- Utilization.
- Placement density.
- Congestion.
- Wire length.
- Buffer count.
- Clock-tree area.
- Clock skew.
- Setup slack.
- Hold slack.
- Signal-metal usage.
- Estimated parasitic capacitance.
- Estimated power.

## 15.4 Power evaluation

Power analysis must distinguish:

- Dynamic power.
- Leakage power.
- Clock power.
- Internal cell power.
- Switching power.
- Energy per operation.

Power results require appropriate models, operating conditions, and activity assumptions.

Missing activity information must not be replaced by invented values.

## 15.5 Physical verification limitations

DRC and LVS claims require the corresponding qualified rule decks and verification infrastructure.

If those resources are unavailable, the report must state the limitation.

A successful OpenROAD execution does not automatically establish signoff-level physical verification.

## 15.6 Physical-design acceptance

Each stage must have:

- Defined inputs.
- Defined configuration.
- Defined acceptance criteria.
- Tool versions.
- Execution logs.
- Generated artifacts.
- Failure records.
- Reproducibility information.

---

# 16. PPA AND ARCHITECTURAL PERFORMANCE EVALUATION

## 16.1 Evaluation objective

The N200 redesign must be evaluated through consistent and reproducible performance, power, and area measurements.

The project must use the methodology defined in:

- `research/asap7/methodology/EXPERIMENT_PROTOCOL.md`
- `research/asap7/methodology/PPA_METRICS.md`
- `research/asap7/methodology/REPRODUCIBILITY.md`

The methodology documents define detailed measurement procedures and must be kept consistent with this master plan.

## 16.2 Measurement stages

The project must distinguish:

- S0 — RTL analysis.
- S1 — Post-synthesis.
- S2 — Post-placement.
- S3 — Post-CTS.
- S4 — Post-route.
- S5 — Post-layout, when applicable.

A metric must identify the stage at which it was obtained.

## 16.3 Area

Area reporting must identify:

- Cell area.
- Sequential area.
- Combinational area.
- Memory macro area, when applicable.
- Core area.
- Die area.
- Utilization.

Different area definitions must not be mixed.

## 16.4 Performance

Performance reporting must identify:

- Clock frequency.
- Critical path.
- Delay.
- Throughput.
- Latency.
- Initiation interval.
- Utilization.
- Workload.
- Execution configuration.

Theoretical peak throughput must be separated from measured or tool-derived throughput.

## 16.5 Power and energy

Power reporting must identify:

- Operating conditions.
- Activity assumptions.
- Library models.
- Measurement stage.
- Dynamic power.
- Leakage power.
- Clock power.
- Energy per operation.

Estimated values must be labeled as estimates.

## 16.6 AI workload evaluation

The project must develop reproducible workloads for:

- Vector arithmetic.
- Matrix multiplication.
- Tensor operations.
- Multiply-accumulate.
- Reductions.
- Systolic execution.
- Memory-intensive operations.
- Mixed scalar/vector/tensor workloads.

Workload definitions must remain consistent across comparable experiments.

## 16.7 Comparative validity

A comparison is valid only when relevant differences are documented.

The report must identify:

- Architecture revision.
- ISA revision.
- RTL revision.
- Workload.
- Data formats.
- Memory assumptions.
- Technology model.
- Toolchain.
- Timing constraints.
- Measurement stage.

Nominal process-node labels alone must not be used to claim performance superiority.

---

# 17. EXPERIMENTAL RESEARCH LINES

## 17.1 Research inventory

The N200 ASAP7 research program maintains:

- 12 shared research lines.
- 58 N200-specific research lines.
- 70 total N200 research lines.

The research inventory is documented in:

`research/asap7/README.md`

## 17.2 Shared research lines

The shared research lines are defined by the common ASAP7 research methodology.

They may be reused by other AINeuronX architecture programs when the methodology is applicable.

Shared research results must identify the architecture and configuration to which they apply.

## 17.3 N200-specific research lines

The 58 N200-specific lines evaluate the redesigned N200 architecture and its implementation.

They must include the applicable requirements for:

- Full 512-bit vector architecture.
- ISA v3.0.0.
- AI execution.
- Tensor operations.
- Memory.
- Systolic execution.
- Timing.
- Power.
- Area.
- Physical implementation.
- Verification.
- Reproducibility.

## 17.4 Research-line traceability

Each research line must have:

- Unique identifier.
- Description.
- Architectural context.
- Required inputs.
- Methodology.
- Expected evidence.
- Acceptance criteria.
- Execution status.
- Validation status.
- Report reference.

## 17.5 Research completion

A research line may be classified as complete only when its defined deliverables and acceptance criteria are satisfied.

A completed research line does not automatically establish that the corresponding engineering objective was achieved.

## 17.6 N300 separation

N300 SINGULARITY must maintain its own architecture, RTL, ISA, source revisions, experiment records, and verification evidence.

Shared methodology may be reused.

N200 results must not be represented as N300 validation.

---

# 18. REPRODUCIBILITY AND EXPERIMENT GOVERNANCE

## 18.1 Reproducibility objective

Every significant experiment must be identifiable, traceable, and reproducible to the extent permitted by its tools and resources.

The authoritative detailed methodology is:

`research/asap7/methodology/REPRODUCIBILITY.md`

## 18.2 Required experiment identity

Every experiment must identify:

- Experiment ID.
- Repository.
- Branch.
- Commit.
- Source revision.
- Architecture revision.
- ISA revision.
- PDK revision.
- Library revision.
- Toolchain versions.
- Configuration.
- Execution date.
- Workflow run.
- Workflow job.
- Execution environment.

## 18.3 Input integrity

The experiment must preserve checksums for relevant inputs.

This includes:

- RTL files.
- Configuration files.
- Timing constraints.
- Library manifests.
- PDK manifests.
- Scripts.
- Test vectors.
- Workloads.

## 18.4 Output integrity

The experiment must preserve:

- Execution logs.
- Netlists.
- Reports.
- Timing outputs.
- Area outputs.
- Power outputs.
- Verification results.
- Failure information.
- Checksums.
- Reproduction instructions.

## 18.5 Classification independence

The following classifications must remain independent:

1. Execution Status.
2. Engineering Validation Result.
3. Reproducibility Classification.
4. Individual Metric Availability.
5. Execution Authorization Status.

Examples:

- `COMPLETED` does not imply `PASS`.
- `PASS` does not imply `REPRODUCIBLE`.
- `REPRODUCIBLE` does not imply `PASS`.
- `NOT_MEASURED` does not imply `FAIL`.
- `APPROVED` does not imply that the experiment has passed.
- A green workflow does not establish physical-design acceptance.

## 18.6 Independent reproduction

Where applicable, a separate execution must attempt to reproduce the experiment using the documented inputs and environment.

Differences must be reported.

A reproduction must not be declared successful without comparison against defined tolerances.

## 18.7 Evidence retention

All relevant artifacts must remain available for future audit.

Historical evidence must not be overwritten by a newer experiment.

---

# 19. GITHUB ACTIONS AND AUTOMATION

## 19.1 Automation objective

GitHub Actions is the primary automated validation and experiment orchestration environment for this project.

Workflows must be separated by responsibility.

## 19.2 Documentation audit

The documentation audit workflow must validate:

- Required document existence.
- Document versions.
- Cross-document consistency.
- ISA baseline references.
- 512-bit architecture references.
- 300 MHz objective references.
- PDK manifest structure.
- Research inventory.
- Synthesis authorization status.

The workflow must not execute synthesis.

## 19.3 RTL verification

RTL verification workflows must validate the relevant source and testbench revisions.

They must report:

- Compilation.
- Elaboration.
- Simulation.
- Lint.
- Assertions.
- Differential tests.
- Regression results.

## 19.4 Synthesis workflow

A synthesis workflow may only be enabled after explicit synthesis authorization.

A workflow being present in the repository does not constitute authorization to execute it.

## 19.5 Physical-design workflow

Physical-design automation requires separate qualification and authorization.

It must not be triggered automatically by documentation validation.

## 19.6 Workflow runtime

New or updated GitHub Actions workflows should use supported action versions and Node.js 24-compatible actions where applicable.

The project should avoid unnecessary duplication of validation steps.

## 19.7 Workflow evidence

Every relevant workflow must preserve:

- Commit SHA.
- Workflow run ID.
- Job ID.
- Execution logs.
- Artifact references.
- Final result.

A workflow result must be interpreted only within its actual validation scope.

## 19.8 Golden Check separation

The existing Golden Check N200 remains a separate verification workflow.

Its historical successful executions remain valid evidence for the tests they actually performed.

They do not establish:

- Complete 512-bit end-to-end conformance.
- ISA v3.0.0 conformance.
- 300 MHz timing closure.
- ASAP7 synthesis qualification.
- Physical-design closure.

New verification workflows must explicitly test the redesigned architecture.

---

# 20. SYNTHESIS AUTHORIZATION AND EXECUTION GATE

## 20.1 Current authorization status

<text>**SYNTHESIS AUTHORIZATION: NOT APPROVED**</text>

This is the current mandatory execution status.

The architectural redesign authorization does not automatically authorize synthesis.

The acquisition audit does not authorize synthesis.

A successful documentation workflow does not authorize synthesis.

A successful RTL simulation does not authorize synthesis.

## 20.2 Qualification prerequisites

Before synthesis can be authorized, the project must establish:

1. PDK provenance review.
2. License review.
3. Required library qualification.
4. Timing model qualification.
5. Physical technology file review.
6. Toolchain qualification.
7. RTL source baseline approval.
8. ISA and architecture baseline review.
9. RTL elaboration.
10. Structural validation.
11. Synthesis configuration review.
12. Timing constraints review.
13. Reproducibility review.
14. Experiment scope definition.
15. Explicit approval.

## 20.3 Authorization record

The authorization record must specify:

- Approving authority.
- Approval date.
- Repository.
- Commit SHA.
- RTL scope.
- PDK revision.
- Library scope.
- Toolchain.
- Constraints.
- Authorized execution stage.
- Restrictions.
- Validity.
- Approval evidence.

## 20.4 Authorization boundaries

Approval for synthesis does not automatically authorize:

- Placement.
- Clock-tree synthesis.
- Routing.
- Signoff verification.
- Tape-out.
- Manufacturing.

Each stage must satisfy its own applicable requirements.

## 20.5 Current gate values

Until formal approval:

| Gate | Current status |
|---|---|
| PDK acquisition | ACQUISITION_AUDITED |
| License review | PENDING |
| Library qualification | PENDING |
| Toolchain qualification | PENDING |
| RTL redesign | IN PROGRESS |
| ISA v3.0.0 baseline | PROPOSED |
| 512-bit end-to-end conformance | NOT YET VERIFIED |
| 300 MHz timing closure | NOT YET ACHIEVED |
| Synthesis authorization | NOT APPROVED |
| Physical-design authorization | NOT APPROVED |

The provenance manifest must retain:

`ready_for_synthesis: false`

until the corresponding qualification and approval requirements are formally satisfied.

---

# 21. PROJECT MILESTONES

Milestones must be evaluated using documented evidence.

## M01 — ASAP7 v1.7 acquisition

**Status:** ACQUISITION_AUDITED

Evidence:

- Upstream repository identity.
- Pinned upstream commit.
- Submodule revisions.
- Local file inventory.
- Local SHA-256 inventory.
- Acquisition audit.

Remaining qualification work:

- License review.
- Vendor checksum authentication, where available.
- Library qualification.
- Technology resource review.

## M02 — Global N200 architecture redesign

**Status:** IN PROGRESS

Deliverables:

- Updated master architecture.
- Updated architectural state.
- Updated execution model.
- Updated vector architecture.
- Updated memory architecture.
- Updated tensor architecture.
- Updated timing objectives.

## M03 — N200 ISA v3.0.0 specification

**Status:** PROPOSED / IN DEVELOPMENT

Deliverables:

- ISA purpose and principles.
- Execution model.
- Instruction encoding.
- Architectural state.
- Scalar instruction set.
- Vector instruction set.
- Tensor instruction set.
- Memory instruction set.
- Additional instruction classes, where applicable.
- Exception and control semantics.
- Review and consistency evidence.

## M04 — Full 512-bit RTL implementation

**Status:** NOT YET VERIFIED

Deliverables:

- 32 × 512-bit vector register architecture.
- Register access implementation.
- Full-width datapath.
- Mask and tail handling.
- Vector memory integration.
- Writeback.
- End-to-end verification.

## M05 — Software alignment

**Status:** PENDING REDESIGN INTEGRATION

Deliverables:

- Runtime alignment.
- Compiler alignment.
- Emulator alignment.
- ISA decoder alignment.
- Differential software tests.

## M06 — N200 verification closure

**Status:** PENDING

Deliverables:

- Scalar verification.
- Vector verification.
- 512-bit verification.
- Tensor verification.
- Memory verification.
- Systolic verification.
- Top-level integration.
- Differential verification.
- Regression evidence.

## M07 — ASAP7 toolchain qualification

**Status:** PENDING

Deliverables:

- Yosys configuration.
- OpenROAD configuration.
- OpenSTA integration.
- Library loading.
- Technology file validation.
- Reproducible toolchain evidence.

## M08 — Synthesis authorization review

**Status:** BLOCKED / NOT APPROVED

Deliverables:

- Qualification evidence.
- RTL baseline.
- Synthesis constraints.
- Library review.
- Toolchain review.
- Explicit approval record.

## M09 — First authorized synthesis

**Status:** BLOCKED

This milestone may begin only after M08 is approved.

## M10 — Physical-design evaluation

**Status:** PENDING

Deliverables:

- Floorplanning.
- Placement.
- CTS.
- Routing.
- Extraction.
- Post-route timing.
- Physical-design reports.

## M11 — 300 MHz objective evaluation

**Status:** NOT YET ACHIEVED

Deliverables:

- Defined timing constraints.
- Synthesis timing.
- Placement timing.
- CTS timing.
- Post-route timing.
- Applicable corner analysis.
- Reproducible timing evidence.

## M12 — N200 ASAP7 research closure

**Status:** PENDING

Closure requires the applicable research lines, technical evidence, reproducibility, audit findings, and formal review.

Completion of the research program does not automatically mean that every engineering objective has been achieved.

---

# 22. ACCEPTANCE CRITERIA

## 22.1 Architectural acceptance

The architecture must have:

- Consistent architectural definitions.
- Defined execution behavior.
- Defined register semantics.
- Defined memory semantics.
- Defined exception behavior.
- Defined scalar/vector/tensor interaction.
- Traceable ISA correspondence.

## 22.2 ISA acceptance

The ISA must have:

- Complete instruction definitions.
- Consistent encoding.
- Defined architectural state.
- Defined operand behavior.
- Defined result behavior.
- Defined exception behavior.
- Review evidence.
- Implementation mapping.

## 22.3 512-bit acceptance

The 512-bit objective requires:

- 32 architectural vector registers.
- 512-bit register semantics.
- Complete register access.
- Full-width execution.
- Mask correctness.
- Tail correctness.
- Vector memory correctness.
- Correct writeback.
- Software alignment.
- Differential verification.
- Reproducible evidence.

## 22.4 Timing acceptance

The 300 MHz objective requires:

- A 3.333333 ns nominal target period.
- Defined timing constraints.
- Identified process corner.
- Identified voltage.
- Identified temperature.
- Applicable timing models.
- Critical-path analysis.
- Setup and hold evaluation.
- Evidence from the relevant implementation stage.

## 22.5 PDK acceptance

The PDK must have:

- Traceable provenance.
- Integrity inventory.
- License review.
- Library identification.
- Library compatibility review.
- Timing model review.
- Technology file review.
- Toolchain compatibility.
- Documented limitations.

## 22.6 Reproducibility acceptance

The experiment must have:

- Identifiable source revision.
- Input checksums.
- Tool versions.
- Configuration.
- Commands.
- Logs.
- Outputs.
- Reproduction instructions.
- Classification records.

## 22.7 Authorization acceptance

Every execution stage requiring authorization must have an explicit and traceable approval record.

---

# 23. RISK MANAGEMENT

The project must maintain an active risk register.

Relevant risks include:

## 23.1 Architectural inconsistency

Different documents or implementation layers may define conflicting behavior.

Mitigation:

- Maintain ISA authority.
- Perform cross-document audits.
- Use automated consistency checks.
- Require architectural review.

## 23.2 Incomplete 512-bit implementation

The register width may be 512 bits while one or more datapath or memory layers remain narrower or functionally incomplete.

Mitigation:

- Define end-to-end acceptance criteria.
- Test all architectural bits.
- Verify all relevant execution paths.
- Maintain separate architectural and physical implementation status.

## 23.3 Timing infeasibility

The 300 MHz objective may not be achievable with the selected architecture or implementation resources.

Mitigation:

- Perform staged timing analysis.
- Identify critical paths.
- Evaluate architectural trade-offs.
- Preserve actual measurement results.
- Do not assume that the objective is guaranteed.

## 23.4 Memory bottlenecks

Compute resources may exceed available operand bandwidth.

Mitigation:

- Evaluate memory bandwidth.
- Analyze data reuse.
- Evaluate banking and buffering.
- Measure workload-level utilization.

## 23.5 Predictive PDK limitations

ASAP7 models may not support every required verification or implementation activity.

Mitigation:

- Document unavailable resources.
- Separate predictive estimates from qualified results.
- Preserve limitations in every report.

## 23.6 Toolchain limitations

Tool versions or library support may prevent reproducible implementation.

Mitigation:

- Pin tool versions.
- Validate dependencies.
- Preserve environment metadata.
- Maintain reproducibility records.

## 23.7 Verification gaps

A green subset of tests may conceal untested architecture behavior.

Mitigation:

- Maintain explicit coverage requirements.
- Track untested features.
- Use differential testing.
- Require end-to-end acceptance evidence.

## 23.8 Authorization ambiguity

A completed preparation stage may be mistaken for permission to execute a later stage.

Mitigation:

- Keep authorization status independent.
- Require explicit approval.
- Enforce execution gates in workflows.

---

# 24. REPORTING AND TECHNICAL CLAIMS

## 24.1 Reporting policy

Every technical report must distinguish:

- Intended architecture.
- Implemented architecture.
- Simulated behavior.
- Synthesized implementation.
- Physical implementation.
- Estimated performance.
- Measured tool output.
- Independently reproduced evidence.
- Unverified assumptions.

## 24.2 512-bit claims

The following claims must not be treated as equivalent:

- 512-bit architectural state.
- 512-bit register storage.
- 512-bit datapath.
- 512-bit memory interface.
- Correct individual 512-bit operations.
- Full 512-bit end-to-end conformance.

Only the final claim requires complete evidence across the applicable system layers.

## 24.3 300 MHz claims

The following claims must not be treated as equivalent:

- 300 MHz design objective.
- 300 MHz timing constraint.
- 300 MHz synthesis estimate.
- 300 MHz placement timing.
- 300 MHz post-route timing.
- 300 MHz qualified operating point.

Every report must identify the actual evidence stage.

## 24.4 Product and research separation

N200 AI-NATIVE Virtual Download is a software product.

N200-ASAP7 is an experimental physical-design research program.

The existence of the software product does not establish physical chip performance.

ASAP7 results do not establish the runtime performance of the virtual product on arbitrary customer hardware.

These deliverables must remain distinct in technical and commercial communications.

---

# 25. PROJECT GOVERNANCE

## 25.1 Architectural authority

This master plan defines the global architectural and research direction for N200-ASAP7.

Detailed ISA semantics remain defined by the applicable N200 ISA specification.

Detailed experiment procedures remain defined by the research methodology documents.

Detailed PPA definitions remain defined by the PPA metrics document.

## 25.2 Document hierarchy

The following documents must remain mutually consistent:

1. `Docs/architecture/AINeuronX_GLOBAL_ARCHITECTURE_AND_COMPETITIVENESS_REQUIREMENTS.md`
2. `N200-ASAP7/docs/architecture/N200_ASAP7_MASTER_PLAN.md`
3. `research/asap7/README.md`
4. `research/asap7/methodology/EXPERIMENT_PROTOCOL.md`
5. `research/asap7/methodology/PPA_METRICS.md`
6. `research/asap7/methodology/REPRODUCIBILITY.md`
7. N200 ISA v3.0.0 specification documents.
8. N200 RTL implementation documents.
9. Verification plans and reports.

Any contradiction must be resolved through a documented correction.

## 25.3 Version control

Every document must identify its version and status.

A version change must reflect an actual content or scope revision.

Historical versions must remain traceable through Git history.

## 25.4 Change approval

Changes affecting architecture, ISA semantics, timing objectives, synthesis authorization, or acceptance criteria require explicit technical review.

## 25.5 Historical baseline policy

Historical ICS55 V2 and ISA v2.0.0 evidence must remain preserved.

The new N200 implementation must not be forced to reproduce obsolete implementation restrictions.

Historical evidence may be used for comparison only when the compared scope and limitations are clearly stated.

---

# 26. CURRENT MASTER STATUS

| Component | Current status |
|---|---|
| N200 global redesign authorization | APPROVED |
| N200-ASAP7 research direction | ACTIVE |
| ASAP7 v1.7 acquisition | ACQUISITION_AUDITED |
| PDK provenance manifest | ACQUISITION_AUDITED |
| License qualification | PENDING |
| Library qualification | PENDING |
| N200 ISA v3.0.0 | PROPOSED ENGINEERING BASELINE |
| 512-bit architectural target | DEFINED |
| 512-bit end-to-end conformance | NOT YET VERIFIED |
| 300 MHz design objective | DEFINED |
| 300 MHz timing closure | NOT YET ACHIEVED |
| RTL redesign | IN PROGRESS |
| Runtime/compiler alignment | PENDING |
| Verification closure | PENDING |
| Synthesis toolchain qualification | PENDING |
| Synthesis authorization | NOT APPROVED |
| Physical-design qualification | PENDING |
| Research program closure | PENDING |

## 26.1 Current synthesis gate

**SYNTHESIS AUTHORIZATION: NOT APPROVED**

The redesign authorization is not synthesis authorization.

The acquisition audit is not synthesis authorization.

No synthesis execution is authorized until the required qualification and explicit approval are complete.

## 26.2 Current engineering priorities

The immediate engineering priorities are:

1. Establish the consistent N200 global architecture.
2. Complete the N200 ISA v3.0.0 specification.
3. Define the 512-bit architecture end to end.
4. Redesign the corresponding RTL.
5. Align runtime, compiler, and emulator.
6. Establish complete verification coverage.
7. Qualify the ASAP7 technology and toolchain.
8. Review synthesis authorization only after the prerequisites are satisfied.

---

# 27. FINAL MASTER OBJECTIVE

The AINeuronX N200 AI-NATIVE redesign aims to establish a complete, balanced, AI-oriented architecture with verifiable 512-bit vector functionality and a 300 MHz experimental design-frequency objective.

The project must optimize the complete architecture, including:

- ISA.
- Scalar execution.
- Vector execution.
- Tensor execution.
- Systolic computation.
- Memory.
- Data movement.
- Control.
- RTL.
- Runtime.
- Compiler.
- Emulator.
- Verification.
- Physical implementation.
- Power and energy.
- Reproducibility.

The architecture must be evaluated using explicit acceptance criteria and reproducible engineering evidence.


The 512-bit objective must be demonstrated across the complete applicable architectural and implementation path.

The 300 MHz objective must be evaluated through progressively stronger timing and physical-design evidence.

Neither objective may be represented as achieved before the corresponding acceptance requirements have been satisfied.

The ASAP7 v1.7 platform must remain classified as a predictive research technology.

Historical ICS55 V2 and N200 ISA v2.0.0 evidence must be preserved without imposing obsolete implementation restrictions on the new redesign.

Synthesis must remain unauthorized until the applicable PDK, library, toolchain, RTL, and methodology qualification requirements have been completed and explicit approval has been granted.

The final objective is a technically coherent, fully documented, reproducible, and independently auditable N200 AI-NATIVE architecture prepared for rigorous AI-oriented hardware research.

---

**AINeuronX N200-ASAP7**

**Master Architecture and Research Plan**

**Document ID:** `N200-ASAP7-MASTER-PLAN-001`

**Version:** `2.0.0`

**Architecture:** N200 AI-NATIVE — Full Architectural Redesign

**ISA Baseline:** N200 ISA v3.0.0 — Proposed Engineering Baseline

**Vector Architecture:** 32 × 512-bit — End-to-End Functional Target

**Technology:** ASAP7 v1.7 Predictive Research PDK

**Primary Frequency Objective:** 300 MHz — Not Yet Achieved

**Synthesis Authorization:** NOT APPROVED

**END OF DOCUMENT**


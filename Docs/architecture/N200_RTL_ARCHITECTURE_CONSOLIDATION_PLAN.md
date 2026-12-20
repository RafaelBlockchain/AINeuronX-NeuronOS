N200 RTL ARCHITECTURE CONSOLIDATION PLAN

Document Version: 1.0.0
Status: ACTIVE — ARCHITECTURAL CONSOLIDATION PLAN
Project: AINeuronX N200 AI-NATIVE
Architecture Target: N200 ISA v3.0.0
RTL Target: 512-bit functional vector architecture
Primary Physical Research Target: ASAP7 v1.7
Primary Frequency Objective: 300 MHz — NOT YET ACHIEVED
Synthesis Authorization: NOT APPROVED

---

1. PURPOSE

This document establishes the canonical RTL architecture for the complete redesign of AINeuronX N200 AI-NATIVE.

The objective is to consolidate the existing RTL codebase into one coherent, verifiable, maintainable architecture capable of supporting:

- Full 512-bit vector execution.
- 32 architectural vector registers, each 512 bits wide.
- AI-oriented scalar, vector, matrix, and tensor computation.
- INT8, INT16, FP8, FP16, BF16, and FP32 data formats.
- Vector masks and tail handling.
- 64-byte vector memory operations.
- Scalable scratchpad and memory banking.
- DMA and NoC integration.
- Systolic and tensor execution.
- A coherent instruction decode and execution pipeline.
- Compiler, emulator, and runtime alignment with N200 ISA v3.0.0.
- A future physical implementation study targeting 300 MHz using ASAP7.

This plan defines the architectural destination and the controlled migration path.

It does not claim that the target architecture has already been implemented.

2. CONSOLIDATION PRINCIPLES

All future N200 RTL development must follow these principles.

2.1 Single canonical implementation

Each architectural function must have one designated canonical implementation.

Multiple experimental, historical, or legacy implementations may remain in the repository, but they must not be treated as interchangeable production implementations.

2.2 Full-width execution

A 512-bit architectural vector must be executable as a complete architectural object.

A 512-bit register declaration alone does not establish 512-bit functionality.

The implementation must demonstrate:

1. 512-bit register storage.
2. 512-bit read and write paths.
3. 512-bit operand delivery.
4. Correct lane decomposition.
5. Arithmetic execution across all supported lanes.
6. Masked execution.
7. Tail handling.
8. Correct memory transfers.
9. Architectural state updates.
10. End-to-end verification.

2.3 AI-native execution

N200 must be optimized for AI workloads rather than being limited to a conventional scalar processor with a small vector extension.

The architecture must support efficient:

- Vector arithmetic.
- Multiply-accumulate operations.
- Matrix operations.
- Tensor-oriented execution.
- Systolic computation.
- Quantized inference.
- Mixed-precision computation.
- Data movement and reuse.

2.4 Explicit architectural contracts

Every module must define:

- Clock and reset behavior.
- Input and output widths.
- Transaction semantics.
- Valid/ready or equivalent flow control.
- Error and exception behavior.
- Latency or completion semantics.
- Backpressure behavior.
- Parameter constraints.
- Verification requirements.

2.5 Evidence before claims

No architectural capability is considered implemented solely because it appears in a specification, module name, parameter, or interface declaration.

Every capability requires implementation evidence and reproducible verification.

---

3. CANONICAL N200 RTL HIERARCHY

The following hierarchy is the target architecture.

N200_Top
│
├── N200_Control_Subsystem
│   ├── instruction_fetch
│   ├── instruction_buffer
│   ├── instruction_decoder
│   ├── architectural_state_controller
│   ├── dependency_controller
│   ├── hazard_controller
│   ├── exception_controller
│   └── pipeline_controller
│
├── N200_Scalar_Subsystem
│   ├── scalar_register_file
│   ├── scalar_alu
│   ├── scalar_multiply_divide
│   └── scalar_execution_unit
│
├── N200_Vector_Subsystem
│   ├── vector_register_file
│   ├── vector_length_controller
│   ├── vector_mask_register_file
│   ├── vector_lane_controller
│   ├── vector_operand_router
│   ├── vector_integer_unit
│   ├── vector_multiply_accumulate_unit
│   ├── vector_fp8_unit
│   ├── vector_fp16_unit
│   ├── vector_bf16_unit
│   ├── vector_fp32_unit
│   └── vector_execution_controller
│
├── N200_Tensor_Subsystem
│   ├── tensor_instruction_controller
│   ├── matrix_operand_buffer
│   ├── systolic_array
│   ├── systolic_processing_element
│   ├── accumulator_array
│   └── tensor_result_controller
│
├── N200_Memory_Subsystem
│   ├── vector_memory_interface
│   ├── scalar_memory_interface
│   ├── memory_transaction_controller
│   ├── scratchpad_controller
│   ├── scratchpad_banks
│   ├── dma_engine
│   ├── memory_arbiter
│   └── memory_protection_controller
│
├── N200_Interconnect_Subsystem
│   ├── internal_data_fabric
│   ├── noc_interface
│   ├── router
│   ├── mesh_interconnect
│   └── interconnect_controller
│
├── N200_System_Subsystem
│   ├── clock_reset_controller
│   ├── performance_counters
│   ├── debug_interface
│   └── system_status_controller
│
└── N200_External_Interfaces
    ├── memory_port
    ├── host_interface
    ├── debug_port
    └── system_control_port

This hierarchy is the architectural target, not a claim that all listed modules currently exist or are integrated.

The implementation may use different internal module names when justified, provided the architectural boundaries and contracts remain equivalent.

4. CANONICAL TOP-LEVEL

"N200_Top" must become the only canonical system-level integration point for the N200 RTL implementation.

It is responsible for:

- Connecting the control subsystem.
- Connecting scalar, vector, and tensor execution.
- Connecting memory and interconnect subsystems.
- Distributing clock and reset.
- Managing system-level exceptions and status.
- Exposing documented external interfaces.
- Enforcing architectural configuration constraints.

The top-level must not contain duplicated execution logic that belongs inside subsystem modules.

4.1 Top-level requirements

The canonical top-level must:

1. Instantiate only designated canonical subsystem implementations.
2. Use consistent architectural widths.
3. Use a single instruction decode contract.
4. Use consistent transaction and flow-control semantics.
5. Expose parameter values explicitly.
6. Reject invalid parameter combinations at elaboration or through an equivalent validation mechanism.
7. Support isolated subsystem testing.
8. Support full-system integration testing.

4.2 Top-level naming

The canonical module name is:

"N200_Top"

Existing modules with similar names must be evaluated before migration.

No second top-level may silently become an alternative production implementation.

---

5. MODULE DISPOSITION POLICY

Every existing RTL module must be assigned one of four dispositions.

Disposition| Meaning
KEEP| Retain as canonical implementation after interface and behavior review.
INTEGRATE| Retain and connect to the canonical architecture.
REDESIGN| Preserve useful concepts but replace or substantially rewrite implementation.
LEGACY| Preserve for historical or experimental reference; exclude from canonical integration.

A module must not be classified as KEEP merely because it compiles.

Its architectural behavior, interfaces, verification, and compatibility must be evaluated.

5.1 Initial disposition map

The following map is based on the initial repository audit. Final classification must be confirmed by module-level inspection and integration tests.

Existing path or module| Initial disposition| Required action
"src/core_compute/N200_Top.sv"| REDESIGN| Evaluate and migrate useful top-level logic into canonical N200 hierarchy.
"src/core_compute/Tile_Core_Compute.sv"| REDESIGN| Replace narrow default datapath with canonical execution interfaces.
"src/core_compute/vector/vector_unit.sv"| REDESIGN| Rebuild around complete 512-bit architectural operations.
"src/core_compute/tensor/systolic_array.sv"| INTEGRATE| Preserve reusable systolic structure; validate widths, control, and memory integration.
"src/core_compute/tensor/systolic_pe.sv"| INTEGRATE| Validate arithmetic modes, accumulation, and dataflow.
"src/core_compute/tensor/systolic_buffer.sv"| REDESIGN| Align buffering and banking with tensor execution requirements.
"src/core_compute/tensor/systolic_ctrl.sv"| REDESIGN| Align scheduling and control with the canonical tensor subsystem.
"src/core/AINeuronX_N200_CORE.sv"| LEGACY / REDESIGN| Evaluate reusable logic; do not retain as a competing canonical core.
"src/tiles/AINeuronX_N200_TILE.sv"| REDESIGN| Replace placeholder behavior and reconcile with canonical tile architecture.
"RTL/compute/vector_unit.sv"| LEGACY / REDESIGN| Cycle-counting logic is not a substitute for functional vector execution.
"RTL/top/tile_top.sv"| LEGACY / REDESIGN| Reconcile decoder and tile interface differences before any reuse.
"RTL/decoder/isa_decoder.sv"| REDESIGN / INTEGRATE| Establish the authoritative N200 ISA v3.0.0 decode contract.
"src/isa/ax_isa_defs.sv"| REDESIGN / INTEGRATE| Align definitions with the approved ISA v3.0.0 specification.
"src/compute/"| REVIEW| Assign each module to a canonical subsystem or mark it legacy.
"src/array/"| REVIEW| Determine whether array logic belongs to tensor execution or interconnect.
"src/core_compute/"| REVIEW| Retain only modules with defined canonical ownership.
"src/core_dma/dma_engine.sv"| REDESIGN| Implement real transaction-based DMA behavior and memory integration.
"tile_dma.sv"| REDESIGN / INTEGRATE| Align DMA interfaces with the canonical memory subsystem.
"tile_scratchpad.sv"| REDESIGN| Replace narrow assumptions with banked scratchpad architecture.
"AINeuronX_CLUSTER_SRAM.sv"| INTEGRATE / REDESIGN| Evaluate memory organization, banking, ports, and timing.
"AINeuronX_GLOBAL_MEM_IF.sv"| REDESIGN| Define canonical system memory transaction semantics.
"tile_mem.sv"| REDESIGN| Align with canonical memory interface and transaction widths.
Existing NoC/router/mesh modules| INTEGRATE / REDESIGN| Consolidate interfaces, routing behavior, and flow control.

This table is an initial migration map. It does not authorize deleting, overwriting, or moving any existing file.

5.2 Legacy preservation

Legacy modules must remain available until:

- Their behavior has been documented.
- Their dependencies have been identified.
- Reusable functionality has been migrated.
- Replacement verification has passed.
- The migration has been reviewed.

Legacy code must not be silently connected to the canonical top-level.

---

6. 512-BIT VECTOR ARCHITECTURE

The vector subsystem is a primary architectural priority.

6.1 Architectural register file

Target configuration:

- 32 architectural vector registers.
- 512 bits per register.
- 16,384 bits of vector register storage per architectural context.

The canonical vector register file must support:

- Architectural register indexing.
- Defined read and write behavior.
- Read-before-write semantics where required.
- Concurrent operand access according to the approved architecture.
- Reset behavior consistent with the ISA.
- Writeback arbitration.
- Verification of all 512 bits.

The implementation must not simulate 512-bit functionality by storing only a subset of each register.

6.2 Vector datapath

The vector datapath must support the complete architectural width.

The architecture must permit lane decomposition according to the active data format.

Data format| Element width| Elements in 512 bits
INT8| 8 bits| 64
FP8| 8 bits| 64
INT16| 16 bits| 32
FP16| 16 bits| 32
BF16| 16 bits| 32
FP32| 32 bits| 16

The table defines architectural capacity. It does not require every operation to execute all lanes in one physical cycle.

Implementation throughput, lane parallelism, and resource sharing must be measured and documented.

6.3 Vector execution requirements

The canonical vector subsystem must implement:

- Operand collection.
- Lane selection.
- Arithmetic operation dispatch.
- Mask application.
- Tail handling.
- Result collection.
- Architectural writeback.
- Exception and status reporting.
- Backpressure and completion behavior.

A module that only calculates latency or counts cycles does not qualify as a functional vector execution unit.

6.4 Vector masks

The mask architecture must follow the final N200 ISA v3.0.0 definition.

The implementation must demonstrate:

- Correct mask register access.
- Per-element predicate behavior.
- Preservation of masked-off destination elements when required.
- Correct interaction with tail elements.
- Correct behavior for all supported element widths.

6.5 Vector length

The vector length controller must implement the architectural VLEN behavior defined by ISA v3.0.0.

It must support:

- Legal vector length values.
- Defined behavior for zero length.
- Maximum architectural vector length.
- Invalid length handling.
- Scalar writes to VLEN where specified.
- Consistent interaction with masks and tail processing.

---

7. AI COMPUTE AND NUMERIC FORMATS

The N200 AI compute subsystem must support the approved numerical architecture.

7.1 Required numerical formats

- INT8
- INT16
- FP8
- FP16
- BF16
- FP32

Each format requires an explicit implementation and verification status.

A format must not be marked implemented because its encoding or operation name exists in a decoder.

7.2 Arithmetic operations

The implementation plan must cover:

- Addition.
- Subtraction.
- Multiplication.
- Multiply-accumulate.
- Accumulation.
- Comparisons.
- Conversion between supported formats.
- Saturation or modular behavior as specified by the ISA.
- Rounding and exceptional values for floating-point operations.

7.3 MAC architecture

The multiply-accumulate subsystem must define:

- Operand widths.
- Product widths.
- Accumulator widths.
- Accumulation semantics.
- Overflow behavior.
- Rounding behavior.
- Signedness.
- Mask behavior.
- Result writeback.

No implicit arithmetic behavior may be assumed.

7.4 Mixed precision

The architecture must allow supported combinations of input and accumulation formats.

The exact legal combinations must be specified in ISA v3.0.0 and reflected in the decoder, execution units, compiler, emulator, and tests.

---

8. TENSOR AND SYSTOLIC SUBSYSTEM

The tensor subsystem must become a first-class execution subsystem.

Existing systolic components may be reused when their functionality is demonstrated.

8.1 Required components

- Tensor instruction controller.
- Operand buffers.
- Systolic processing elements.
- Systolic interconnect.
- Accumulator storage.
- Result collection.
- Memory and scratchpad integration.

8.2 Required behavior

The subsystem must support:

- Defined matrix dimensions.
- Documented operand formats.
- Correct operand delivery.
- Correct accumulation.
- Defined completion semantics.
- Backpressure.
- Memory interaction.
- Error reporting.
- Reproducible tensor verification.

8.3 Scaling

The architecture must support staged validation of:

- 2×2.
- 4×4.
- 8×8.
- 16×16.
- 32×32.

These are verification and scaling targets, not claims of current capability.

Each size requires independent resource, timing, and correctness evidence.

---

9. MEMORY ARCHITECTURE

The memory subsystem must support complete vector operations without requiring every physical memory macro to be 512 bits wide.

The architectural requirement is correct 512-bit vector data movement.

9.1 Vector memory contract

The canonical vector memory interface must define:

- 512-bit architectural vector payloads.
- 64-byte vector transfer semantics.
- Address alignment behavior.
- Transaction size.
- Burst behavior.
- Partial transfer behavior.
- Masked load/store semantics.
- Error reporting.
- Ordering requirements.
- Completion signaling.

9.2 Banking and interleaving

Physical memory organization may use:

- Multiple narrower banks.
- Interleaved memory channels.
- Bank selection.
- Burst transfers.
- Internal width conversion.

These mechanisms must preserve architectural correctness.

A narrower physical SRAM does not invalidate the 512-bit architecture if the complete transfer is correctly implemented.

9.3 Scratchpad

The scratchpad architecture must define:

- Number of banks.
- Bank width.
- Bank depth.
- Port configuration.
- Read/write latency.
- Arbitration.
- Conflict behavior.
- Access from vector and tensor execution.
- DMA access.
- Address mapping.

The actual parameters must be established through architecture evaluation and implementation evidence.

9.4 DMA

DMA must perform real memory transactions.

A state machine that only simulates transfer progress is insufficient.

The canonical DMA engine must support:

- Source and destination addresses.
- Transfer length.
- Data movement.
- Completion status.
- Error handling.
- Memory arbitration.
- Backpressure.
- Defined interaction with scratchpad and external memory.

---

10. NOC AND INTERCONNECT

The interconnect subsystem must provide consistent communication between:

- Control.
- Scalar execution.
- Vector execution.
- Tensor execution.
- Scratchpad.
- DMA.
- External memory interfaces.

10.1 Requirements

- Defined transaction format.
- Address and data width.
- Flow control.
- Arbitration.
- Routing.
- Deadlock prevention strategy.
- Error propagation.
- Reset behavior.
- Performance counters or observable metrics.

10.2 Width conversion

Any width conversion must be explicit.

A 512-bit vector transfer must not be silently truncated or treated as multiple unrelated transactions without preserving the original transaction semantics.

10.3 NoC integration

Existing router and mesh modules must be evaluated for reuse.

The final architecture must have one authoritative interconnect contract.

---

11. CONTROL, PIPELINE, AND INSTRUCTION DECODE

The control subsystem must be aligned with N200 ISA v3.0.0.

11.1 Instruction decode

There must be one authoritative decoder interface.

The decoder must provide consistent definitions for:

- Instruction validity.
- Instruction class or domain.
- Opcode and suboperation.
- Destination register.
- Source registers.
- Immediate fields.
- Data format.
- Vector length behavior.
- Mask controls.
- Exception conditions.

The current differences between decoder interfaces must be reconciled.

In particular, differences involving ".class" versus ".domain", destination/source field widths, and illegal-instruction signaling must not remain unresolved.

11.2 Pipeline control

The pipeline architecture must define:

- Instruction acceptance.
- Dispatch.
- Operand availability.
- Execution initiation.
- Completion.
- Writeback.
- Hazards.
- Dependencies.
- Exceptions.
- Flush and recovery behavior.

11.3 Latency and throughput

Latency and throughput must be measured separately.

No fixed execution latency may be claimed without implementation evidence.

Operations with variable completion time must use defined completion signaling.

---

12. EXTERNAL AND INTERNAL INTERFACE STANDARD

All canonical modules must use documented interface contracts.

12.1 General interface requirements

Where applicable, interfaces must define:

- "valid"
- "ready"
- "data"
- "address"
- "operation"
- "size"
- "mask"
- "status"
- "error"
- "completion"

Signal names may differ, but semantics must be consistent.

12.2 Width rules

Architectural widths must be explicit.

The following must not be confused:

- Architectural vector width.
- Physical execution lane width.
- Memory bank width.
- Interconnect width.
- Scalar register width.
- Tensor operand width.

12.3 Parameter rules

Parameters must have documented legal ranges and relationships.

Examples include:

- Vector width.
- Number of vector registers.
- Number of lanes.
- Data format.
- Scratchpad bank count.
- Memory data width.
- Tensor dimensions.

Invalid configurations must be rejected rather than silently accepted.

---

13. CANONICAL SOURCE ORGANIZATION

The following organization is the recommended target for the consolidated RTL.
src/
├── top/
│   └── N200_Top.sv
│
├── control/
│   ├── instruction_fetch.sv
│   ├── instruction_decoder.sv
│   ├── pipeline_controller.sv
│   ├── hazard_controller.sv
│   └── exception_controller.sv
│
├── scalar/
│   ├── scalar_register_file.sv
│   ├── scalar_alu.sv
│   └── scalar_execution_unit.sv
│
├── vector/
│   ├── vector_register_file.sv
│   ├── vector_length_controller.sv
│   ├── vector_mask_register_file.sv
│   ├── vector_lane_controller.sv
│   ├── vector_operand_router.sv
│   ├── vector_integer_unit.sv
│   ├── vector_mac_unit.sv
│   ├── vector_fp8_unit.sv
│   ├── vector_fp16_unit.sv
│   ├── vector_bf16_unit.sv
│   ├── vector_fp32_unit.sv
│   └── vector_execution_controller.sv
│
├── tensor/
│   ├── tensor_controller.sv
│   ├── matrix_operand_buffer.sv
│   ├── systolic_array.sv
│   ├── systolic_pe.sv
│   ├── accumulator_array.sv
│   └── tensor_result_controller.sv
│
├── memory/
│   ├── vector_memory_interface.sv
│   ├── scalar_memory_interface.sv
│   ├── memory_transaction_controller.sv
│   ├── scratchpad_controller.sv
│   ├── scratchpad_bank.sv
│   ├── dma_engine.sv
│   └── memory_arbiter.sv
│
├── interconnect/
│   ├── internal_data_fabric.sv
│   ├── noc_interface.sv
│   ├── router.sv
│   └── mesh_interconnect.sv
│
├── system/
│   ├── clock_reset_controller.sv
│   ├── performance_counters.sv
│   └── system_status_controller.sv
│
└── isa/
    ├── n200_isa_defs.sv
    └── n200_decode_defs.sv

This is a target organization.
The migration must consider current repository conventions, dependencies, build scripts, and testbench references before creating or moving files.
No bulk relocation is authorized by this document alone.
14. ISA V3.0.0 ALIGNMENT
N200 ISA v3.0.0 is the proposed engineering baseline for the redesigned N200.
The RTL implementation must not independently invent architectural behavior.
Before implementation of each instruction family, the corresponding ISA specification must define:

Encoding.
Operand semantics.
Destination behavior.
Data formats.
Mask behavior.
Tail behavior.
Exceptions.
Memory semantics.
Architectural state changes.
14.1 Required instruction families
Scalar.
Vector.
Tensor.
Memory.
DMA.
Synchronization.
System and control.
Agent-oriented instructions, where included in the approved ISA scope.
14.2 Cross-implementation consistency
The following implementations must agree:

ISA specification.
RTL decoder.
RTL execution units.
Compiler.
Emulator.
Rust runtime.
Golden reference tests.
A test that validates only one implementation is not sufficient to establish cross-implementation conformance.
15. VERIFICATION ARCHITECTURE
Verification must be organized around architectural capabilities.
15.1 Unit verification
Every canonical module must have isolated tests covering:

Normal operation.
Boundary values.
Invalid inputs.
Reset.
Backpressure.
Concurrent activity.
Error conditions.
Parameter variations.
15.2 Vector verification
Mandatory tests include:
All 32 vector registers.
All 512 bits per register.
Full-width reads and writes.
Lane ordering.
INT8 operations.
INT16 operations.
FP8 operations.
FP16 operations.
BF16 operations.
FP32 operations.
Masks.
Tail handling.
Vector length.
Aliasing.
Read-before-write behavior.
64-byte load/store.
Alignment and boundary cases.
15.3 Tensor verification
Tests must cover:
Individual processing elements.
Operand propagation.
Accumulation.
Matrix dimensions.
Numeric formats.
Result collection.
Backpressure.
Memory interaction.
15.4 Memory verification

Tests must cover:
Bank selection.
Concurrent accesses.
Arbitration.
Read/write correctness.
512-bit architectural transfers.
Partial transfers.
DMA.
Error behavior.
Ordering requirements.
15.5 System verification
The complete N200 top-level must demonstrate:
Instruction fetch and decode.
Scalar execution.
Vector execution.
Tensor execution.
Memory transactions.
DMA operation.
Interconnect behavior.
Architectural writeback.
Exception behavior.
Correct system reset and recovery.

15.6 Differential verification
RTL, compiler, emulator, and runtime results must be compared against a common reference model for supported instruction subsets.
All unsupported instructions and unimplemented features must be reported explicitly.

16. SOFTWARE STACK ALIGNMENT

The hardware redesign requires coordinated software updates.

16.1 Compiler

The compiler must be migrated from the historical ISA v2.0.0 assumptions to the finalized ISA v3.0.0.

It must support:

- New instruction encodings.
- Vector register allocation.
- Data-format selection.
- Mask and tail semantics.
- Memory operations.
- Tensor operations.
- Legal instruction validation.

16.2 Emulator

The emulator must model:

- 32 × 512-bit vector registers.
- Architectural scalar state.
- VLEN.
- Masks.
- Supported numeric formats.
- Memory semantics.
- Tensor operations when implemented.
- Exceptions and architectural state transitions.

16.3 Rust runtime

The runtime must be aligned with the same architectural behavior.

It must distinguish between:

- Host CPU execution.
- N200 architectural emulation.
- Future hardware-backed execution.

Host parallelism must not be presented as proof of N200 hardware parallel execution.

16.4 Software conformance

Compiler, emulator, and runtime updates must be versioned and tested against the same ISA specification and reference vectors.

---

17. ASAP7 PHYSICAL RESEARCH ALIGNMENT

ASAP7 v1.7 is the primary physical research target for the redesigned N200.

It is a predictive research PDK and must not be represented as proof of production silicon manufacturability.

17.1 Frequency objective

The primary design objective is:

300 MHz

Nominal clock period:

3.333333 ns

This is a target, not an achieved result.

17.2 Required timing evidence

A frequency claim requires appropriate evidence from:

- Valid timing constraints.
- Library characterization and provenance.
- Synthesis.
- Static timing analysis.
- Placement.
- Clock-tree synthesis.
- Routing.
- Extracted parasitics.
- Relevant process, voltage, and temperature corners.
- Setup and hold analysis.
- Reproducible reports.

17.3 Architectural timing strategy

The RTL architecture should be designed with:

- Controlled combinational depth.
- Explicit pipeline boundaries.
- Manageable fanout.
- Localized operand distribution.
- Banked storage.
- Scalable interconnect.
- Defined execution latency.
- Physical-design-aware subsystem boundaries.

These are design objectives, not guarantees of timing closure.

17.4 Synthesis gating

The existing ASAP7 acquisition and provenance status remains subject to its documented limitations.

The following conditions must be resolved before synthesis authorization can be requested:

- License compliance review.
- Required physical-design collateral availability.
- Library provenance and integrity.
- RTL compatibility review.
- Library compatibility review.
- Timing constraint review.
- Toolchain qualification.
- Reproducibility preparation.
- Independent readiness audit.

SYNTHESIS AUTHORIZATION: NOT APPROVED

This document does not grant synthesis permission.

---

18. IMPLEMENTATION PHASES

Implementation must follow controlled phases.

Phase 0 — Architecture consolidation

Objectives:

- Approve the canonical hierarchy.
- Establish module ownership.
- Inventory existing RTL.
- Classify all relevant modules.
- Identify dependencies.
- Define interface contracts.
- Identify legacy code.

Exit criteria:

- Canonical hierarchy approved.
- Module disposition register complete.
- Dependency map complete.
- No unresolved ownership conflicts.

Phase 1 — ISA v3.0.0 closure

Objectives:

- Finalize architectural state.
- Finalize instruction encoding.
- Finalize scalar behavior.
- Finalize vector behavior.
- Finalize tensor behavior.
- Finalize memory behavior.
- Finalize exceptions and synchronization.

Exit criteria:

- ISA specification internally consistent.
- Instruction matrix complete.
- Architectural semantics testable.
- RTL implementation baseline approved.

Phase 2 — Architectural state and vector register file

Objectives:

- Implement scalar architectural state.
- Implement 32 × 512-bit vector register file.
- Implement mask register file.
- Implement VLEN.
- Verify full-width state behavior.

Exit criteria:

- All 32 vector registers independently tested.
- Every bit position verified.
- Masks and VLEN validated.
- Reset and aliasing semantics verified.

Phase 3 — Functional 512-bit vector datapath

Objectives:

- Implement operand routing.
- Implement lane control.
- Implement integer arithmetic.
- Implement MAC operations.
- Implement floating-point execution units.
- Implement mask and tail handling.
- Implement writeback.

Exit criteria:

- Full-width operations pass.
- All supported data formats have explicit test evidence.
- No silent truncation.
- Architectural state updates are correct.

Phase 4 — Tensor and systolic execution

Objectives:

- Integrate systolic processing elements.
- Implement operand buffers.
- Implement accumulators.
- Integrate tensor control.
- Connect tensor memory access.

Exit criteria:

- Functional matrix operations pass.
- Defined dimensions and formats are verified.
- Accumulation and result collection pass.
- Scaling tests are reproducible.

Phase 5 — Memory, DMA, and NoC

Objectives:

- Establish canonical memory contracts.
- Implement 64-byte vector transfers.
- Implement banked scratchpad.
- Implement DMA transactions.
- Consolidate interconnect.
- Verify arbitration and flow control.

Exit criteria:

- Complete vector load/store behavior demonstrated.
- DMA moves real data.
- Memory arbitration verified.
- No data truncation or transaction loss.
- Interconnect tests pass.

Phase 6 — Pipeline and complete top-level integration

Objectives:

- Integrate instruction fetch and decode.
- Integrate execution subsystems.
- Implement hazards and dependencies.
- Implement completion and exception handling.
- Establish canonical N200 top-level.

Exit criteria:

- Top-level elaboration succeeds.
- Integrated testbench passes.
- No unresolved interface mismatch.
- Architectural state transitions are verified.

Phase 7 — Compiler, emulator, and runtime migration

Objectives:

- Align compiler with ISA v3.0.0.
- Align emulator with architectural state.
- Align Rust runtime with supported operations.
- Implement shared reference vectors.

Exit criteria:

- Supported instruction subsets pass differential tests.
- Unsupported features are identified.
- Software and RTL semantics agree.

Phase 8 — Full verification and design qualification

Objectives:

- Execute unit and integration verification.
- Execute regression.
- Run differential conformance.
- Review synthesis readiness prerequisites.
- Prepare reproducible engineering evidence.

Exit criteria:

- Verification reports complete.
- Regressions resolved or explicitly classified.
- Architecture implementation audit passes.
- Synthesis readiness can be independently evaluated.

Phase 9 — ASAP7 synthesis and physical research

This phase requires a separate explicit authorization.

Objectives, after approval:

- Synthesis.
- Timing analysis.
- Placement.
- Clock-tree synthesis.
- Routing.
- Parasitic extraction.
- Power analysis.
- PPA reporting.
- 300 MHz objective evaluation.

Exit criteria:

- Reproducible physical-design evidence.
- Timing and physical limitations documented.
- Results classified by implementation stage.
- No unsupported performance claims.

---

19. GITHUB ACTIONS AND CI GOVERNANCE

GitHub Actions is the primary continuous verification environment.

The existing workflows must remain available until their responsibilities are reviewed.

The consolidated CI architecture should eventually separate:

1. RTL syntax and elaboration.
2. Module-level simulation.
3. Vector 512-bit verification.
4. Numeric-format verification.
5. Tensor and systolic verification.
6. Memory and DMA verification.
7. NoC and interconnect verification.
8. Full-system integration.
9. ISA differential conformance.
10. Compiler and emulator verification.
11. Runtime verification.
12. Documentation and architecture audits.
13. ASAP7 provenance and reproducibility audits.
14. Physical-design workflows, only after authorization.

19.1 CI requirements

- Pin action versions.
- Prefer supported Node.js 24-compatible actions.
- Preserve reproducible tool versions.
- Archive relevant logs and reports.
- Record commit SHA.
- Record tool versions.
- Distinguish simulation success from synthesis success.
- Distinguish elaboration from functional verification.
- Never report an unexecuted test as passed.

19.2 Existing workflow preservation

The existing Golden Check N200 workflow must remain a separate verification signal.

Its success must not be interpreted as proof of complete 512-bit functionality or 300 MHz timing closure.

The documentation audit must remain separate from RTL functional verification.

---

20. HISTORICAL BASELINE PRESERVATION

The following historical baselines must remain identifiable:

- N200 ISA v2.0.0.
- ICS55 V2.
- Historical 75 MHz reference.
- Existing simulation and verification reports.
- Historical RTL implementations.
- Historical CI workflows and results.

They are preserved for provenance, comparison, and regression analysis.

They do not constrain the new architecture unless explicitly adopted by a later approved decision.

The new engineering baseline is N200 ISA v3.0.0, subject to specification closure and implementation.

---

21. MIGRATION SAFEGUARDS

The consolidation must not introduce uncontrolled repository changes.

Mandatory safeguards:

1. Do not delete historical RTL before replacement verification.
2. Do not perform bulk file moves without dependency analysis.
3. Do not connect legacy modules to the canonical top-level without review.
4. Do not maintain multiple competing canonical decoders.
5. Do not declare a module implemented based only on compilation.
6. Do not claim full-width execution from parameter declarations.
7. Do not claim 300 MHz from an SDC target.
8. Do not execute synthesis before separate authorization.
9. Do not alter historical ICS55 evidence.
10. Do not silently change ISA semantics during RTL implementation.

Each migration must include:

- Source path.
- Destination path, if applicable.
- Reason for migration.
- Dependencies.
- Interface changes.
- Verification evidence.
- Rollback or historical preservation strategy.

22. ARCHITECTURAL ACCEPTANCE CRITERIA

The N200 architectural consolidation shall be considered complete only when the following requirements have been implemented and independently verified.

22.1 Canonical RTL architecture

- A single canonical N200 RTL hierarchy is established.
- "N200_Top" is the authoritative integration top-level.
- All retained RTL modules have documented ownership, interfaces, and integration responsibilities.
- Duplicate, obsolete, experimental, and historical implementations are explicitly classified.
- No undocumented parallel implementation is treated as an authoritative source.

22.2 Full 512-bit vector execution

- The architectural vector width is 512 bits.
- Thirty-two architectural vector registers are implemented per context.
- Vector register reads and writes support the complete 512-bit value.
- Vector operations execute across the architecturally defined lanes.
- Lane selection and numeric-format behavior are consistent with the ISA.
- Vector masks and tail behavior are implemented and verified.
- Vector load/store supports the architectural 64-byte transfer contract.
- Alignment, exceptions, memory ordering, and boundary conditions are verified.
- No implementation may claim full-width execution based only on register declarations, parameter values, or interface widths.

22.3 Numeric and AI execution

- Supported numeric formats are implemented according to the finalized ISA.
- Arithmetic behavior is deterministic and independently testable.
- Tensor operations have defined architectural semantics.
- Systolic execution is integrated into the canonical compute hierarchy.
- Accumulation precision, overflow, rounding, and conversion behavior are documented.
- AI workloads can be mapped to the supported execution resources.
- Performance claims require reproducible measurements.

22.4 Memory and data movement

- Register files, scratchpad, SRAM interfaces, DMA, and global memory have documented contracts.
- Banking and interleaving strategies support efficient movement of complete vector values.
- DMA transfers are functional rather than simulated state transitions.
- Data consistency and synchronization behavior are verified.
- Memory bandwidth limitations are measured and reported.

22.5 Control and integration

- Decode, issue, execution, writeback, and exception handling are coherently integrated.
- Instruction dependencies and register hazards are handled correctly.
- Scalar, vector, tensor, and memory operations have consistent control semantics.
- Reset, interrupts, synchronization, and illegal-instruction behavior are verified.
- All canonical interfaces have explicit widths, timing assumptions, and protocol definitions.

22.6 Software compatibility

- ISA v3.0.0 is implemented consistently across RTL, compiler, emulator, and runtime.
- Instruction encoding and decoding are independently validated.
- Compiler-generated programs execute correctly in the emulator and RTL verification environment.
- Runtime execution supports the implemented architectural capabilities.
- Cross-implementation differential tests demonstrate consistent results.

22.7 Verification and physical research

- Verification covers architectural functionality, integration, corner cases, and regression.
- The 512-bit requirements have dedicated end-to-end tests.
- The 300 MHz objective has a reproducible timing methodology.
- Timing results identify the relevant design stage and operating assumptions.
- ASAP7 library and technology provenance are documented.
- Synthesis, placement, clock-tree synthesis, routing, and timing analysis are reported separately.
- No physical-frequency achievement is claimed without the corresponding evidence.

---

23. STATUS CLASSIFICATION

Every subsystem shall have an explicit and evidence-based status.

Classification| Meaning
NOT STARTED| No implementation work has been demonstrated.
MISSING| Required implementation does not exist.
PARTIAL| Some functionality exists, but architectural requirements remain incomplete.
IMPLEMENTED| Implementation exists, but full verification may remain outstanding.
VERIFIED| Required tests have passed with reproducible evidence.
BLOCKED| Progress depends on an unresolved external or technical dependency.
DEPRECATED| Implementation is no longer part of the canonical architecture.
HISTORICAL| Preserved for traceability and comparison, not active development.

23.1 Evidence requirements

A status classification must be supported by at least one of the following, as appropriate:

- Source-code inspection.
- Successful compilation.
- Passing simulation.
- Formal verification.
- Differential conformance testing.
- Synthesis reports.
- Static timing analysis.
- Physical-design reports.
- Reproducible benchmark results.

A successful workflow does not automatically establish that every subsystem is verified.

23.2 Independent validation dimensions

The following dimensions must remain independent:

1. Architectural implementation status.
2. Functional verification status.
3. ISA conformance status.
4. Integration status.
5. Performance measurement status.
6. Physical-design validation status.
7. Reproducibility status.
8. Execution authorization status.

A subsystem can be implemented while remaining unverified. A design can pass functional tests while failing timing requirements. A timing result can be valid for one implementation stage without demonstrating final physical feasibility.

These distinctions must be maintained in all reports and dashboards.

---

24. IMMEDIATE NEXT ACTIONS

The implementation shall proceed in controlled phases.

24.1 Phase A — Baseline and source ownership

1. Preserve the current repository state and historical evidence.
2. Establish the canonical RTL source hierarchy.
3. Inventory all existing N200 RTL modules.
4. Assign every module a canonical, historical, experimental, deprecated, or pending classification.
5. Identify duplicate functionality and conflicting interfaces.
6. Establish the authoritative top-level integration contract.
7. Create machine-readable architecture inventory and ownership records.

24.2 Phase B — ISA v3.0.0 engineering closure

1. Define the architectural register model.
2. Define the complete 512-bit vector execution contract.
3. Define VLEN, masks, tail behavior, and exceptions.
4. Define numeric formats and arithmetic semantics.
5. Define tensor and systolic instruction semantics.
6. Define memory and 64-byte vector transfer semantics.
7. Define synchronization, control, and exception behavior.
8. Establish instruction encoding and decoder requirements.
9. Publish the finalized ISA v3.0.0 specification.
10. Generate machine-readable instruction and verification manifests.

ISA v3.0.0 must be finalized before dependent RTL and software implementations are declared conformant.

24.3 Phase C — RTL foundational implementation

1. Implement the canonical scalar register file.
2. Implement the 32 × 512-bit vector register file.
3. Implement architectural mask and vector-length state.
4. Establish the 512-bit datapath and lane organization.
5. Implement vector arithmetic and numeric-format support.
6. Implement vector load/store and memory interfaces.
7. Integrate functional DMA and scratchpad access.
8. Integrate tensor and systolic execution.
9. Integrate decode, issue, pipeline, and writeback.
10. Establish the canonical N200 top-level hierarchy.

Each implementation must include explicit interfaces and dedicated tests.

24.4 Phase D — Software and verification integration

1. Align the compiler with ISA v3.0.0.
2. Align the emulator with the same architectural state and semantics.
3. Align the Rust runtime with the supported instruction and execution model.
4. Create instruction-level tests.
5. Create register-file and full-width datapath tests.
6. Create vector memory and DMA tests.
7. Create tensor and systolic tests.
8. Create complete workload tests.
9. Implement differential verification.
10. Establish regression workflows using Node.js 24 where Node.js tooling is required.

24.5 Phase E — ASAP7 qualification and physical research

1. Complete the outstanding ASAP7 provenance and license review.
2. Validate the required timing and physical libraries.
3. Establish RTL-to-library compatibility.
4. Validate timing constraints and clock definitions.
5. Establish synthesis-tool compatibility and reproducibility.
6. Complete the required technical and authorization reviews.
7. Obtain explicit synthesis authorization before executing synthesis.
8. Evaluate the 300 MHz objective through reproducible implementation stages.
9. Record area, timing, power, energy, and physical-design evidence.
10. Report limitations and failed experiments without suppressing them.

Important: Completion of the preceding documentation, architecture, or RTL phases does not automatically authorize synthesis.

24.6 Required implementation order

The preferred dependency order is:

"Architecture → ISA → Canonical RTL → Register Files → 512-bit Datapath → Memory → Tensor/Systolic → Pipeline Integration → Compiler/Emulator/Runtime → Verification → ASAP7 Qualification → Authorized Synthesis → Physical Design"

Parallel development is permitted when interfaces and dependencies are explicitly controlled.

---

25. FINAL GOVERNANCE STATEMENT

The N200 redesign is an engineering program to establish a coherent, AI-optimized architecture with genuine 512-bit vector execution and a measurable 300 MHz design objective.

The redesign is not restricted by the historical ICS55 V2 implementation or the previous ISA v2.0.0 architecture. These assets shall remain preserved for traceability, regression, and historical comparison.

ASAP7 is the active research direction. Its predictive technology assumptions must be clearly distinguished from production-qualified silicon processes.

All architectural changes must be documented, reviewed, versioned, and validated. All performance claims must be supported by reproducible evidence. All implementation stages must preserve a clear distinction between design objectives, implemented functionality, verified behavior, and measured physical results.

The project shall prioritize architectural correctness, functional completeness, AI execution efficiency, reproducibility, and long-term extensibility over superficial performance claims.

The 512-bit execution target and the 300 MHz frequency objective are mandatory engineering goals, but neither may be declared achieved before the required evidence exists.

The synthesis authorization boundary remains independent and unchanged until all required qualification and approval conditions are satisfied.

---

FINAL STATUS

- N200 RTL ARCHITECTURE CONSOLIDATION PLAN: ESTABLISHED
- N200 512-BIT IMPLEMENTATION: NOT YET VERIFIED
- 300 MHz ACHIEVEMENT: NOT YET VERIFIED
- SYNTHESIS AUTHORIZATION: NOT APPROVED

END OF DOCUMENT — N200 RTL ARCHITECTURE CONSOLIDATION PLAN v1.0.0

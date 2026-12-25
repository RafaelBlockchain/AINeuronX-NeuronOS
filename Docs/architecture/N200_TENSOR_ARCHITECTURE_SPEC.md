N200 TENSOR ARCHITECTURE SPECIFICATION

- Document ID: "N200-TENSOR-ARCH-001"
- Document Version: "0.1.0"
- Architecture: AINeuronX N200 AI-NATIVE
- Architecture Target: N200 ISA v3.0.0
- Status: PROPOSED — ARCHITECTURAL REVIEW REQUIRED
- Document Authority: LEVEL 3 — NORMATIVE SUBSYSTEM SPECIFICATION (PROPOSED)
- Parent Requirements: "Docs/architecture/N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md"
- Parent Architecture: "Docs/architecture/N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md"
- Historical Implementation Audit: "Docs/architecture/N200_TENSOR_AND_SYSTOLIC_SUBSYSTEM_AUDIT.md"
- Target Implementation Platform: ASAP7 v1.7
- Target Frequency: 300 MHz — NOT YET ACHIEVED
- Synthesis Authorization: NOT APPROVED

---

1. PURPOSE

This document establishes the proposed architectural specification for the N200 AI-NATIVE Tensor Subsystem.

The objective is to define a coherent tensor execution architecture compatible with the N200 ISA v3.0.0 redesign.

The subsystem must integrate:

- Tensor instruction execution.
- Matrix operand acquisition.
- Numeric format selection.
- Systolic computation.
- Multiply-accumulate execution.
- Accumulator management.
- Memory and DMA transactions.
- Result collection and writeback.
- Concurrent operation management.
- Dependency tracking.
- Backpressure and completion control.
- Architectural verification.

The specification preserves reusable functionality from the existing integer systolic implementation without making the historical implementation the architectural authority.

This document does not authorize RTL implementation, synthesis or physical design.

2. ARCHITECTURAL AUTHORITY

This specification is subordinate to:

1. "Docs/architecture/N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md"
2. "Docs/architecture/N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md"
3. "Docs/architecture/N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md"

The specification must remain consistent with the approved N200 architectural requirements.

N200 ISA v2.0.0 is historical.

The tensor subsystem must be designed for the new N200 ISA v3.0.0 architecture.

This document does not allocate instruction opcodes, instruction encodings or architectural register fields.

Those definitions belong to the ISA v3.0.0 specification.

3. ARCHITECTURAL DESIGN PRINCIPLE

The N200 Tensor Subsystem must be a first-class AI execution resource.

It must not be implemented as an isolated systolic array with manually supplied matrix inputs.

Its architecture must provide a complete and verifiable execution path:

N200 ISA v3
    |
    v
Tensor Instruction Acceptance
    |
    v
Instruction / Operation Validation
    |
    v
Tensor Operation Management
    |
    +----------------------+
    |                      |
    v                      v
Memory / DMA          Dependency Control
    |                      |
    v                      |
Operand Buffers <----------+
    |
    v
Numeric Format Handling
    |
    v
Systolic Execution Array
    |
    v
Accumulator Management
    |
    v
Result Collection
    |
    v
Memory Writeback
    |
    v
Operation Completion
    |
    v
Architectural Retirement

Every stage must have an explicit interface and verifiable behavior.

A module declaration or internal connection does not establish end-to-end architectural functionality.

4. REUSABLE IMPLEMENTATION FOUNDATION

The following existing modules are retained as implementation candidates.

Existing module| Proposed disposition
"src/core_compute/tensor/systolic_pe.sv"| Preserve integer MAC logic as a candidate for adaptation
"src/core_compute/tensor/systolic_array.sv"| Preserve systolic propagation structure as a candidate
"src/core_compute/tensor/systolic_buffer.sv"| Preserve scheduling concepts; redesign buffer architecture
"src/core_compute/tensor/systolic_ctrl.sv"| Preserve useful control concepts; redesign operation management
"src/core_compute/Tile_Core_Compute.sv"| Redesign integration around architectural interfaces

The existing PE and array are not approved as final N200 implementations.

Their reuse is conditional on:

- Arithmetic correctness.
- Pipeline correctness.
- Numeric compatibility.
- Interface compatibility.
- Timing feasibility.
- Complete verification.

No existing module may be deleted during the architectural redesign merely because a replacement is planned.

5. TENSOR OPERATION MODEL

5.1 Primary operation

The primary tensor computation is matrix multiplication:

[
C_{M \times N} = A_{M \times K} \times B_{K \times N}
]

Each output element is:

[
C_{i,j} = \sum_{k=0}^{K-1} A_{i,k} \times B_{k,j}
]

The architecture must support an explicitly defined accumulation mode where an existing accumulator or destination value participates in the operation.

The exact accumulation mode, initialization behavior and result semantics must be defined by the ISA v3.0.0 contract.

5.2 Required tensor operations

The architecture must provide a defined implementation path for:

1. Matrix multiplication.
2. Matrix multiply-accumulate.
3. Convolution.
4. Tensor activation.
5. Tensor data movement.
6. Tensor layout handling.
7. Tensor dimension and stride validation.
8. Tensor synchronization.

The first implementation milestone must prioritize general matrix multiplication and multiply-accumulate.

Convolution and activation must not be declared implemented merely because matrix multiplication is available.

Their execution semantics and verification must be specified independently.

5.3 Matrix dimensions

The architecture must support configurable dimensions.

The following dimensions are architectural parameters:

- M: output rows.
- N: output columns.
- K: reduction dimension.

The architecture must not impose the historical 2×2 or 8×8 configurations as universal architectural limits.

The supported dimension limits must be established through:

- Memory capacity analysis.
- Buffer organization.
- Accumulator capacity.
- Execution resource analysis.
- Timing analysis.
- Verification feasibility.

No maximum architectural matrix dimension is approved by this document.

5.4 Non-square matrices

The tensor architecture must support non-square matrices.

Verification must include:

- M different from N.
- M different from K.
- N different from K.
- Boundary dimensions.
- Multiple tiles where the operation exceeds the physical array dimensions.

6. NUMERIC FORMAT ARCHITECTURE

6.1 Candidate and required formats

The N200 numeric architecture identifies the following formats for tensor evaluation and support:

Format| Operand width| Status
INT8| 8 bits| Required architectural evaluation
INT16| 16 bits| Required architectural evaluation
FP8 E4M3FN| 8 bits| Required architectural evaluation
FP8 E5M2| 8 bits| Required architectural evaluation
FP16| 16 bits| Required architectural evaluation
BF16| 16 bits| Required architectural evaluation
FP32| 32 bits| Required architectural evaluation

These formats are architectural requirements to formalize and verify.

Their presence in this table does not claim that the existing RTL implements them.

6.2 Format identification

The tensor operation contract must identify:

- Input format A.
- Input format B.
- Accumulator format.
- Result format.
- Conversion behavior, if any.

The format selection must be unambiguous for every operation.

FP8 E4M3FN and FP8 E5M2 must be distinguishable.

BF16 must be explicitly represented in the new architecture.

The historical ISA v2.0.0 data type encoding must not be reused as an implicit ISA v3 definition.

6.3 Arithmetic semantics

Every supported numeric combination must define:

- Operand decoding.
- Product precision.
- Accumulator precision.
- Result conversion.
- Rounding mode.
- Overflow behavior.
- Underflow behavior.
- Saturation behavior, where applicable.
- NaN behavior.
- Infinity behavior.
- Subnormal handling.
- Invalid operation behavior.
- Exception reporting.

No numeric behavior may be implementation-dependent.

6.4 Integer accumulation

The architecture must define the exact integer accumulation width and overflow semantics.

The evaluation must include:

- INT8 × INT8.
- INT16 × INT16.
- Product sign extension.
- Accumulator width.
- Accumulator overflow.
- Optional saturation, if approved.
- Result narrowing.

INT32 and wider accumulation must be evaluated against supported K dimensions and worst-case operand values.

No accumulator width is declared final by this document.

6.5 Floating-point accumulation

Floating-point tensor execution must define:

- Product precision.
- Accumulator precision.
- Intermediate rounding.
- Final conversion.
- Exceptional value propagation.
- Deterministic result behavior.

FP32 accumulation is a candidate baseline for lower-precision floating-point inputs.

The final format combinations and exact rounding semantics require explicit architectural closure.

6.6 Numeric implementation separation

The architecture must distinguish:

1. Operand representation.
2. Multiplication implementation.
3. Accumulation implementation.
4. Result conversion.
5. Rounding and exception handling.

The existing integer MAC implementation cannot be treated as a floating-point implementation by changing only its operand width.

7. SYSTOLIC EXECUTION ARCHITECTURE

7.1 Architectural organization

The tensor engine must support a two-dimensional systolic execution structure.

The physical array dimensions are implementation parameters.

The architectural operation dimensions M, N and K must remain independent of the physical array dimensions.

The implementation must support tiling when the complete operation exceeds the available physical array.

7.2 Processing element

Each processing element must provide a defined contract for:

- Operand acceptance.
- Operand propagation.
- Numeric operation selection.
- Multiplication.
- Accumulation.
- Accumulator initialization.
- Accumulator state.
- Validity propagation.
- Stall handling.
- Result availability.

The PE must not assume that an input valid signal alone guarantees that the downstream pipeline can accept data.

The final interface must support the selected backpressure protocol.

7.3 Reusable integer MAC

The existing "systolic_pe.sv" provides a candidate signed integer multiply-accumulate implementation.

Its current behavior is based on:

[
ACC \leftarrow ACC + (A \times B)
]

Its existing pipeline and operand forwarding must be preserved as historical implementation evidence.

Before integration, the implementation must be reviewed for:

- Validity alignment.
- Accumulator clear timing.
- Product pipeline behavior.
- Operand forwarding.
- Simultaneous clear and MAC behavior.
- Parameter boundary conditions.
- Backpressure compatibility.

7.4 Systolic propagation

The existing array propagates:

- A operands horizontally.
- B operands vertically.

This propagation structure is a reusable architectural candidate.

The redesigned implementation must define:

- Operand injection.
- Wavefront scheduling.
- Propagation latency.
- Invalid-cycle behavior.
- Stall propagation.
- Pipeline flushing.
- Tile boundaries.
- Final partial-sum availability.

7.5 Dataflow organization

The architecture should evaluate output-stationary execution as the initial implementation candidate because the existing PE maintains local accumulation state.

This is a design direction, not a final physical microarchitecture decision.

Alternative dataflow organizations may be evaluated if they provide measurable architectural or implementation advantages.

Any alternative must preserve the specified tensor operation semantics.

7.6 Physical array dimensions

The existing 8×8 configuration is retained as a reference configuration.

It is not the final architectural maximum.

The physical array dimensions must be selected after analysis of:

- Cell area.
- Routing.
- Register cost.
- Accumulator organization.
- Clock distribution.
- Pipeline depth.
- Critical path.
- Memory bandwidth.
- Expected tensor workload.

No larger array is approved merely because parameterized RTL can elaborate it.

8. OPERAND BUFFER ARCHITECTURE

8.1 Architectural responsibilities

The operand buffer subsystem must provide:

- Matrix A storage.
- Matrix B storage.
- Operand loading.
- Format metadata.
- Matrix dimensions.
- Strides.
- Buffer ownership.
- Feed scheduling.
- Validity tracking.
- Load completion.
- Stall management.

The buffers must not be treated as an independent architectural memory system.

They are part of the tensor execution subsystem and must cooperate with the canonical memory and DMA architecture.

8.2 Memory-backed loading

Tensor operands must be loadable from the N200 memory subsystem.

The design must support DMA-assisted movement.

The architecture must define:

- Source address.
- Transfer length.
- Matrix dimensions.
- Element format.
- Byte strides.
- Alignment.
- Transaction completion.
- Error status.

The exact transaction structures must be coordinated with the future N200 Memory and DMA specifications.

8.3 Buffer capacity

Buffer capacity must be established through architectural and physical analysis.

No fixed matrix capacity or number of banks is approved here.

The design must evaluate:

- Single-buffer execution.
- Double-buffered execution.
- Independent A and B buffer ownership.
- Reuse of previously loaded operands.
- Overlapping operand loading and computation.

Double buffering is a candidate optimization, not a mandatory implementation assumption.

8.4 Buffer ownership

The subsystem must define when a buffer is:

- Available.
- Being loaded.
- Ready for execution.
- In use.
- Awaiting release.
- Invalid due to an error.

A buffer must not be overwritten while an active operation still depends on its contents.

9. MEMORY AND DMA INTERFACE

9.1 Architectural requirement

The tensor subsystem must use the canonical N200 memory transaction architecture.

It must not rely on direct matrix input pins as its only operational data source.

9.2 Transaction contract

The final memory interface must define:

- Request valid.
- Request acceptance.
- Address.
- Read or write operation.
- Transfer size.
- Byte enables.
- Transaction identifier.
- Response valid.
- Response status.
- Backpressure.
- Ordering requirements.

The exact signal names and transaction widths belong to the approved N200 memory architecture.

9.3 DMA responsibilities

DMA must provide actual operand movement and result transfer.

The tensor subsystem must coordinate with DMA without assuming that descriptor decoding itself performs a transfer.

The architecture must distinguish:

- Descriptor acceptance.
- Descriptor validation.
- DMA request acceptance.
- Data movement.
- Transfer completion.
- Transfer error.
- Tensor operation readiness.

9.4 Historical descriptor exclusion

"Docs/architecture/N200_TENSOR_DMA_DESCRIPTOR_SPEC.md" is a historical ISA v2.0.0 specification.

Its 64-byte descriptor layout is not automatically inherited by this architecture.

The new tensor and DMA descriptor contracts must be defined and approved through the active N200 architecture hierarchy.

10. ACCUMULATOR ARCHITECTURE

10.1 Responsibilities

The accumulator subsystem must manage:

- Accumulator initialization.
- Partial-sum updates.
- Accumulator precision.
- Accumulator ownership.
- Result validity.
- Accumulator overflow.
- Final result extraction.
- Result conversion.
- Writeback readiness.

10.2 Accumulator organization

The architecture must evaluate:

- PE-local accumulators.
- Centralized accumulator storage.
- Banked accumulator storage.
- Tiled accumulation.
- Partial-sum transfer between execution stages.

The selected organization must support the required operation dimensions and concurrency model.

10.3 Initialization

Every operation must have a defined accumulator initialization mode.

The architecture must prevent stale accumulator contents from affecting a new operation.

Accumulator clearing must be associated with an accepted operation and its execution context.

10.4 Accumulator ownership

An accumulator must not be reused by another operation until the previous owner has completed or has been safely cancelled.

Concurrent operations must not corrupt each other's partial sums.

10.5 Result validity

The design must distinguish:

1. Intermediate MAC activity.
2. Individual accumulator validity.
3. Completed output element.
4. Completed output tile.
5. Completed tensor operation.
6. Architectural operation retirement.

A PE-level valid signal must never be interpreted automatically as completion of the complete tensor operation.

11. RESULT COLLECTION AND WRITEBACK

11.1 Result collection

The subsystem must collect completed results in a deterministic order.

The architecture must define:

- Result coordinates.
- Tile coordinates.
- Element format.
- Accumulator format.
- Output address.
- Output stride.
- Result validity.
- Error status.

11.2 Writeback

Results must be transferred through the canonical memory interface.

The subsystem must support writeback backpressure.

A result must not be discarded when the receiving memory subsystem is unable to accept it.

11.3 Completion

An operation may report successful completion only after all required computation and architectural result transfers have reached the completion condition defined by the final memory and execution contracts.

The completion contract must distinguish successful completion from error termination.

11.4 Partial failures

The architecture must define how errors occurring after partial result production are reported.

The memory and tensor specifications must jointly define whether partial writes can be externally visible and how software identifies incomplete operations.

No implicit atomicity guarantee is assumed.

12. CONCURRENT EXECUTION

12.1 Architectural requirement

The tensor subsystem must provide a foundation for concurrent N200 execution.

It must not assume that the complete tensor engine can execute only one operation forever.

The exact number of concurrent operations and contexts is subject to architectural and resource analysis.

12.2 Operation identification

Every accepted operation must have an identifiable execution context.

The final contract must define an operation identifier or equivalent tracking mechanism.

The identifier must remain associated with:

- Operand loading.
- Buffer ownership.
- Systolic execution.
- Accumulator state.
- Result collection.
- Writeback.
- Completion.
- Error reporting.

12.3 Dependency tracking

The subsystem must identify dependencies involving:

- Input buffers.
- Accumulator resources.
- Output destinations.
- Memory transactions.
- Shared execution resources.
- Operation ordering.

An operation must not consume an operand or accumulator resource that is still owned by an incompatible operation.

12.4 Scheduling

The tensor scheduler must manage:

- Operation acceptance.
- Resource availability.
- Execution eligibility.
- Dependency resolution.
- Dispatch.
- Completion.
- Resource release.

Scheduling policy must prevent resource corruption and undefined execution ordering.

Fairness and starvation prevention must be evaluated.

12.5 Multiple outstanding operations

The architecture must evaluate support for multiple outstanding tensor operations.

The queue depth and number of simultaneously active operations are not fixed by this document.

They must be determined through:

- Resource analysis.
- Memory bandwidth analysis.
- Accumulator capacity.
- Buffer capacity.
- Scheduling complexity.
- Physical timing evaluation.

13. BACKPRESSURE AND FLOW CONTROL

13.1 General requirement

Every inter-subsystem interface must define a lossless flow-control contract.

A valid transaction must not be silently dropped because a downstream resource is busy.

13.2 Required interfaces

Flow control must cover:

- Instruction acceptance.
- Operand loading.
- DMA requests.
- Memory responses.
- Operand-buffer feeds.
- PE propagation.
- Accumulator updates.
- Result collection.
- Writeback.
- Completion reporting.

13.3 Ready/valid contract

A ready/valid protocol is the preferred candidate for transaction-oriented interfaces.

Its exact adoption and signal contract must be coordinated across the N200 subsystems.

Where ready/valid is used:

- A transfer occurs only when valid and ready are both asserted.
- A producer must preserve transaction information while stalled.
- A consumer must not accept a transaction unless ready is asserted.
- Valid transactions must remain stable until accepted.
- No transaction may be duplicated or silently discarded.

13.4 Systolic stalls

The systolic implementation must define how stalls propagate through the array.

The design must prevent:

- Operand loss.
- Operand duplication.
- A/B validity misalignment.
- Accumulator corruption.
- Premature completion.
- Incorrect wavefront timing.

A fixed feed counter is not sufficient when the execution pipeline can stall.

14. ERROR AND EXCEPTION HANDLING

The tensor subsystem must define error behavior for:

- Invalid dimensions.
- Unsupported formats.
- Invalid numeric combinations.
- Invalid addresses.
- Misalignment.
- Invalid strides.
- Address arithmetic overflow.
- Descriptor validation failures.
- Memory transaction errors.
- DMA errors.
- Resource exhaustion.
- Invalid operation state.
- Unsupported operation.
- Execution timeout, if defined.
- Cancellation, if supported.

Errors must be associated with the correct operation identifier.

An error must not be reported as successful completion.

The exact architectural exception and software-visible status encoding belongs to the ISA and system-control specifications.

15. RESET, CANCELLATION AND RECOVERY

The architecture must define:

- Reset behavior.
- Reset during active execution.
- Pipeline flush behavior.
- Accumulator invalidation.
- Buffer ownership recovery.
- Pending memory transaction handling.
- Operation cancellation.
- Error recovery.
- Restart behavior.

Reset must not leave stale operation state that can be mistaken for a valid new operation.

Cancellation semantics must be coordinated with memory and DMA so that outstanding transactions cannot corrupt a subsequently reused buffer.

16. ISA V3.0.0 INTERFACE CONTRACT

16.1 Instruction independence

This specification defines tensor execution behavior but does not allocate ISA instruction encodings.

ISA v3.0.0 must define the instructions that invoke and control tensor execution.

16.2 Required architectural information

The ISA and tensor execution interface must jointly define how an operation supplies:

- Operation type.
- Source operand references.
- Destination reference.
- Matrix dimensions.
- Input formats.
- Accumulator format.
- Output format.
- Accumulation mode.
- Memory or descriptor references.
- Synchronization behavior.

The exact representation may use architectural registers, descriptors, instruction operands or a combination.

16.3 Acceptance and retirement

The ISA v3 contract must distinguish:

- Instruction decode.
- Tensor operation acceptance.
- Tensor operation execution.
- Tensor operation completion.
- Architectural retirement.

An instruction must not retire as successfully completed merely because the tensor controller accepted its request.

16.4 Architectural state

The tensor architecture must coordinate with the ISA v3 definition of:

- Tensor registers.
- Descriptor references.
- Operation identifiers.
- Completion state.
- Error state.
- Synchronization state.

The historical tensor register and opcode definitions are not automatically normative for ISA v3.

17. PERFORMANCE AND IMPLEMENTATION REQUIREMENTS

The tensor subsystem must be designed for the N200 300 MHz engineering objective.

This target is not an achieved frequency.

The design must evaluate:

- PE critical path.
- Multiplier implementation.
- Accumulator timing.
- Systolic propagation.
- Buffer access.
- Memory transaction latency.
- Result collection.
- Routing congestion.
- Clock distribution.
- Pipeline depth.
- Backpressure overhead.

Performance evaluation must distinguish:

- Peak theoretical MAC throughput.
- Sustained MAC throughput.
- Effective tensor throughput.
- Memory-limited throughput.
- End-to-end operation latency.
- Concurrent operation throughput.

No TOPS, TFLOPS, utilization or frequency claim may be made without reproducible evidence.

18. VERIFICATION REQUIREMENTS

Verification must cover arithmetic correctness, transaction correctness, architectural integration and concurrency.

18.1 Reference model

Tensor results must be compared against an independent reference model.

The reference model must not reuse the same RTL arithmetic implementation as its only oracle.

18.2 Matrix multiplication

Tests must include:

- 1×1 operations.
- Small square matrices.
- Non-square matrices.
- General non-identity matrices.
- K dimensions greater than two.
- Multiple output tiles.
- Multiple input tiles.
- Signed positive and negative values.
- Zero values.
- Maximum and minimum values.

18.3 Numeric formats

Every approved format combination must have dedicated tests.

Tests must cover:

- Normal values.
- Boundary values.
- Rounding.
- Overflow.
- Underflow.
- NaNs where applicable.
- Infinities where applicable.
- Subnormals where applicable.
- Conversion.
- Accumulation.

18.4 Accumulator tests

Verification must include:

- Initial accumulator state.
- Accumulator clearing.
- Multiple MAC operations.
- Accumulator overflow.
- Accumulator precision.
- Final result extraction.
- Independent accumulator ownership.
- Repeated operations.

18.5 Memory and DMA tests

Tests must include:

- Operand loading.
- Multiple transactions.
- Address alignment.
- Byte strides.
- Memory stalls.
- DMA completion.
- DMA errors.
- Writeback.
- Writeback stalls.
- Large transfers.
- Invalid addresses.

18.6 Backpressure tests

Verification must deliberately stall:

- Operand loading.
- Memory responses.
- Systolic feeds.
- Accumulator access.
- Result collection.
- Writeback.
- Completion reporting.

The reference result must remain correct under arbitrary legal stall patterns.

18.7 Concurrency tests

Tests must include:

- Independent operations.
- Shared resource contention.
- Dependency stalls.
- Multiple outstanding operations, when supported.
- Completion ordering.
- Resource release.
- Starvation scenarios.
- Error isolation.
- Reset during execution.

18.8 End-to-end tests

The final verification path must demonstrate:

ISA v3 Tensor Instruction
    -> Decode
    -> Operation Acceptance
    -> Validation
    -> Memory / DMA Operand Loading
    -> Tensor Buffer
    -> Systolic Execution
    -> Accumulation
    -> Result Collection
    -> Memory Writeback
    -> Completion
    -> Architectural Retirement

A standalone systolic test does not establish end-to-end tensor conformance.

19. EXISTING RTL MIGRATION PLAN

The migration must preserve historical evidence.

Module| Migration direction
"systolic_pe.sv"| Preserve integer MAC concept; adapt arithmetic and flow-control contract
"systolic_array.sv"| Preserve propagation structure; redesign validity and stall behavior
"systolic_buffer.sv"| Replace internal-only matrix loading with memory-backed buffer architecture
"systolic_ctrl.sv"| Replace fixed-cycle controller with operation-aware scheduling
"Tile_Core_Compute.sv"| Redesign around canonical tensor interfaces
"N200_Top.sv"| Remove reliance on register-mapped prototype as the final tensor architecture
3D compute wrappers| Integrate only after canonical tensor execution is established

No source file may be overwritten until its current GitHub version has been fetched, audited and assigned an explicit migration action.

No legacy source may be deleted as part of this specification.

20. IMPLEMENTATION PHASES

The tensor subsystem should be implemented in the following dependency order.

Phase A — Architectural closure

1. Approve tensor operation semantics.
2. Close supported numeric formats.
3. Close accumulator precision and overflow behavior.
4. Define ISA v3 tensor operation interface.
5. Define memory and DMA dependencies.
6. Define operation identity and completion semantics.
7. Establish concurrency requirements.

Phase B — Microarchitecture

1. Select systolic dataflow organization.
2. Define PE interfaces.
3. Define array configuration.
4. Define operand buffers.
5. Define accumulator organization.
6. Define scheduler and dependency tracking.
7. Define backpressure behavior.
8. Define result collection.

Phase C — RTL foundation

1. Adapt the integer MAC candidate.
2. Implement the canonical PE interface.
3. Implement the systolic array interface.
4. Implement operand buffering.
5. Implement accumulator management.
6. Implement tensor operation control.
7. Implement memory and DMA integration.
8. Implement result writeback.

Phase D — Integration

1. Integrate ISA v3 decode.
2. Integrate operation acceptance.
3. Integrate dependency control.
4. Integrate memory transactions.
5. Integrate DMA.
6. Integrate writeback and retirement.
7. Integrate runtime and emulator behavior.

Phase E — Verification

1. Unit-level arithmetic verification.
2. PE verification.
3. Array verification.
4. Buffer verification.
5. Accumulator verification.
6. Backpressure verification.
7. Memory and DMA verification.
8. Concurrency verification.
9. End-to-end tensor verification.
10. Reproducible regression through GitHub Actions.

Phase F — Physical qualification

Physical implementation preparation must follow the approved ASAP7 methodology.

Synthesis remains prohibited until the separate qualification and explicit authorization requirements are satisfied.

21. ARCHITECTURAL ACCEPTANCE CRITERIA

The tensor subsystem cannot be declared architecturally complete until all of the following are demonstrated:

1. ISA v3-compatible tensor operation interface.
2. Defined tensor operation semantics.
3. Defined numeric format behavior.
4. Correct multiplication and accumulation.
5. Correct general matrix multiplication.
6. Configurable matrix dimensions within documented limits.
7. Memory-backed operand loading.
8. Functional DMA integration.
9. Correct accumulator ownership.
10. Correct result collection.
11. Functional memory writeback.
12. Explicit operation completion.
13. Correct error reporting.
14. Dependency tracking.
15. Lossless backpressure behavior.
16. Supported concurrency behavior.
17. Independent reference-model verification.
18. End-to-end reproducible CI evidence.

A successful PE test or systolic array simulation is insufficient for architectural acceptance.

22. OPEN ARCHITECTURAL DECISIONS

The following decisions require explicit closure before the specification can become an approved normative baseline.

Decision| Required closure
Numeric format combinations| Define every supported input and output combination
Integer accumulator| Select width and overflow semantics
Floating-point accumulator| Select precision and rounding behavior
Physical array dimensions| Complete area, timing and workload analysis
Systolic dataflow| Approve output-stationary or alternative
Buffer capacity| Define capacity and ownership
Double buffering| Evaluate and approve or reject
Descriptor architecture| Coordinate with ISA v3 and DMA
Memory transaction interface| Adopt canonical memory contract
Operation identifiers| Define width and lifecycle
Outstanding operation count| Establish through resource analysis
Scheduler policy| Define ordering, fairness and dependencies
Cancellation| Define outstanding transaction behavior
Result visibility| Define partial-write and error semantics

No unresolved decision may be silently converted into an implementation assumption.

23. GOVERNANCE AND CHANGE CONTROL

This document is a proposed Level 3 subsystem specification.

It becomes normative only after:

1. Architectural review.
2. Resolution of required open decisions.
3. Consistency review against Level 1 and Level 2 documents.
4. Explicit approval.
5. Version and status update.

Changes to the ISA instruction contract must be coordinated with the ISA v3.0.0 specification.

Changes to memory transactions must be coordinated with the N200 Memory Architecture Specification.

Changes to DMA behavior must be coordinated with the N200 DMA Architecture and Descriptor Specification.

Changes to concurrency and synchronization must be coordinated with the N200 Parallel and Concurrent Execution Specification.

24. FINAL ARCHITECTURAL STATEMENT

The N200 Tensor Subsystem will retain the existing integer MAC and systolic propagation implementation as reusable engineering candidates.

The new architecture will not be constrained by the limitations of the historical implementation.

The final subsystem must provide a complete, verifiable execution path from ISA v3 tensor operations to memory-backed operand loading, systolic computation, accumulation, result writeback and architectural completion.

Numeric behavior, concurrency, dependencies and backpressure must be precisely defined.

No subsystem capability or performance target may be declared achieved without reproducible implementation and verification evidence.

Synthesis authorization remains independent and unchanged.

---

END OF DOCUMENT — N200 TENSOR ARCHITECTURE SPECIFICATION v0.1.0 PROPOSED


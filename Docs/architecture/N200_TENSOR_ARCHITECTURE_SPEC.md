N200 TENSOR ARCHITECTURE SPECIFICATION

- Document ID: "N200-TENSOR-ARCH-001"
- Document Version: "0.2.1"
- Architecture: AINeuronX N200 AI-NATIVE
- Architecture Target: N200 ISA v3.0.0
- Status: "PROPOSED — CONSISTENCY REVIEW COMPLETED; NORMATIVE APPROVAL PENDING"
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
- Cancellation and error recovery.
- Architectural verification.

The specification preserves reusable functionality from the existing integer systolic implementation without making the historical implementation the architectural authority.

This document does not authorize RTL implementation, synthesis or physical design.

2. ARCHITECTURAL AUTHORITY

This specification is subordinate to:

1. "Docs/architecture/N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md"
2. "Docs/architecture/N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md"
3. "Docs/architecture/N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md"

The specification must remain consistent with the approved N200 architectural requirements and master architecture.

N200 ISA v2.0.0 is historical.

The tensor subsystem must be designed for the new N200 ISA v3.0.0 architecture.

This document does not allocate instruction opcodes, instruction encodings or architectural register fields. Those definitions belong to the ISA v3.0.0 specification.

Where this document depends on memory, DMA, concurrency or ISA contracts that have not yet been finalized, those dependencies remain explicitly open. This specification must not invent conflicting subsystem-level contracts.

3. ARCHITECTURAL DESIGN PRINCIPLE

The N200 Tensor Subsystem must be a first-class AI execution resource.

It must not be implemented as an isolated systolic array with manually supplied matrix inputs.

Its architecture must provide a complete and verifiable execution path:

N200 ISA v3
    |
Tensor Instruction Acceptance
    |
Instruction / Operation Validation
    |
Tensor Operation Management
    |
    +---------------------------+
    |                           |
Memory / DMA              Dependency Control
    |                           |
Operand Buffers <---------------+
    |
Numeric Format Handling
    |
Systolic Execution Array
    |
Accumulator Management
    |
Result Collection
    |
Memory Writeback
    |
Operation Completion
    |
Architectural Retirement

Every stage must have an explicit interface and verifiable behavior.

A module declaration, internal connection, descriptor decode or completion flag does not establish end-to-end architectural functionality.

The architecture must preserve operation identity and data integrity throughout the complete execution path.

4. REUSABLE IMPLEMENTATION FOUNDATION

The following existing modules are retained as implementation candidates.

Existing module| Proposed disposition
"src/core_compute/tensor/systolic_pe.sv"| Preserve integer MAC logic as a candidate for adaptation
"src/core_compute/tensor/systolic_array.sv"| Preserve systolic propagation structure as a candidate
"src/core_compute/tensor/systolic_buffer.sv"| Preserve useful concepts; redesign buffer architecture
"src/core_compute/tensor/systolic_ctrl.sv"| Preserve useful control concepts; redesign operation management
"src/core_compute/Tile_Core_Compute.sv"| Redesign integration around architectural interfaces

The existing processing element (PE) and systolic array are not approved as final N200 implementations.

Their reuse is conditional on:

- Arithmetic correctness.
- Pipeline correctness.
- Numeric compatibility.
- Interface compatibility.
- Operation isolation.
- Backpressure compatibility.
- Timing feasibility.
- Complete verification.

The integer MAC and systolic propagation structure are retained as engineering candidates. This does not require preserving their current widths, interfaces, scheduling assumptions or internal organization.

No existing module may be deleted during the architectural redesign merely because a replacement is planned.

No historical implementation may be represented as conformant without corresponding evidence.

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

The exact instruction-level accumulation mode, initialization behavior, source and destination references, and retirement semantics must be defined by the ISA v3.0.0 contract.

5.2 Required tensor operation capabilities

The architecture must provide a defined implementation path for:

1. General matrix multiplication.
2. Matrix multiply-accumulate.
3. Convolution.
4. Tensor activation.
5. Tensor data movement.
6. Tensor layout handling.
7. Tensor dimension and stride validation.
8. Tensor synchronization.

The first implementation milestone must prioritize general matrix multiplication and multiply-accumulate.

Convolution and activation must not be declared implemented merely because matrix multiplication is available. Their execution semantics and verification must be specified independently.

5.3 Matrix dimensions

The architecture must support configurable dimensions.

The architectural dimensions are:

- "M": output rows.
- "N": output columns.
- "K": reduction dimension.

The architecture must not impose historical 2×2 or 8×8 configurations as universal architectural limits.

Supported dimension limits must be established through:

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

- "M" different from "N".
- "M" different from "K".
- "N" different from "K".
- Boundary dimensions.
- Partial tiles.
- Multiple tiles where an operation exceeds the physical array dimensions.

5.5 Tiled execution

Matrices larger than the available physical execution array must be divided into tiles.

Tiling must preserve:

- Original matrix dimensions.
- Reduction semantics.
- Element ordering.
- Accumulation correctness.
- Operation identity.
- Result coordinates.
- Final writeback layout.

Tile boundaries must not introduce duplicate, missing or reordered arithmetic contributions.

The physical tile dimensions are implementation parameters and remain subject to resource analysis.

6. NUMERIC FORMAT AND ACCUMULATION ARCHITECTURE

6.1 Numeric format set

The N200 Tensor architecture adopts the following seven formats as the approved architectural evaluation set:

Format| Operand width| Architectural status
INT8| 8 bits| Approved for architectural evaluation
INT16| 16 bits| Approved for architectural evaluation
FP8 E4M3FN| 8 bits| Approved for architectural evaluation
FP8 E5M2| 8 bits| Approved for architectural evaluation
FP16| 16 bits| Approved for architectural evaluation
BF16| 16 bits| Approved for architectural evaluation
FP32| 32 bits| Approved for architectural evaluation

Approval of this format set does not claim that every format or format combination is implemented.

Each format and each supported combination must pass its dedicated arithmetic and integration verification before being declared implemented or supported by a release.

FP8 E4M3FN and FP8 E5M2 must remain distinct formats with independently defined encoding and arithmetic behavior.

BF16 must be explicitly represented in the new architecture.

The historical ISA v2.0.0 data type encoding must not be reused as an implicit ISA v3 definition.

6.2 Format identification

Every tensor operation must unambiguously identify:

- Input format A.
- Input format B.
- Accumulator format.
- Result format.
- Any conversion behavior.
- Any required exception behavior.

The legal input, accumulator and output combinations must be defined by the ISA v3.0.0 and numeric architecture contracts.

A format appearing in the supported evaluation set does not automatically imply that every possible pairwise combination is legal.

6.3 Integer accumulation

The tensor proposal retains 64-bit modular integer accumulation as its proposed arithmetic baseline for architectural evaluation.

This is a tensor-level proposal and is not, by itself, a finalized N200-wide numeric decision.

The final accumulator width and integer accumulation semantics must be reconciled with the Level 2 numeric architecture requirements and formally established by the future N200 Numeric Architecture and ISA v3.0.0 contracts.

The proposed 64-bit behavior is:

- Candidate accumulator width: 64 bits.
- Candidate accumulator arithmetic: modular.
- Candidate overflow behavior: wrap modulo (2^{64}).
- Implicit saturation: not permitted unless explicitly defined by the approved numeric and ISA contracts.

For the proposed 64-bit modular evaluation model:

[
ACC_{new} = (ACC_{old} + A \times B) \bmod 2^{64}
]

Operand interpretation, signedness, product formation, sign extension and result narrowing must be defined by the numeric and ISA contracts.

The 64-bit modular model must not be declared globally normative or implemented as a conformance requirement until its compatibility with the global accumulator architecture has been formally established.

6.4 Floating-point accumulation

FP32 is retained as the proposed floating-point tensor accumulation baseline.

Its final normative status must be coordinated with the N200 Numeric Architecture and ISA v3.0.0 specifications.

Floating-point tensor operations using lower-precision input formats must use the explicitly selected accumulator format defined by the approved operation contract.

FP32 accumulation approval within this proposal does not imply that every input-format combination has already been implemented, verified or globally approved.

Exceptional values, subnormal handling, overflow, underflow and invalid operations must have deterministic, documented behavior before conformance can be claimed.

6.5 Fused multiply-add

Floating-point fused multiply-add (FMA) is the proposed arithmetic behavior for tensor operations explicitly defined as fused multiply-accumulate.

A fused operation must compute the product and addition with a single final rounding step, rather than silently rounding the product as an independent intermediate result.

The exact operand formats, accumulator format, result conversion and exception behavior must be specified for each legal operation combination.

The final normative FMA contract must be coordinated with the N200 Numeric Architecture and ISA v3.0.0 specifications.

Integer modular accumulation must not be reinterpreted as floating-point FMA.

6.6 Rounding

Round to nearest, ties to even (RNE) is the proposed default rounding mode for numeric conversions and rounded floating-point results.

The final normative rounding contract must be coordinated with the N200 Numeric Architecture and ISA v3.0.0 specifications.

The numeric contract must identify every point where rounding occurs.

An implementation must not introduce additional intermediate rounding steps that change the specified result.

6.7 Saturation and overflow

Implicit saturation is not permitted as an undocumented implementation behavior.

Integer accumulator overflow must follow the final approved integer accumulation contract.

The proposed 64-bit modular behavior in Section 6.3 remains subject to global numeric architecture reconciliation.

Floating-point overflow and exceptional-value behavior must follow the selected floating-point format and the finalized numeric contract.

Any future saturating operation must be explicitly defined by the ISA v3.0.0 contract. It must not be inferred from an implementation detail.

6.8 Numeric implementation separation

The architecture must distinguish:

1. Operand representation.
2. Operand decoding.
3. Multiplication implementation.
4. Product precision.
5. Accumulation implementation.
6. Accumulator precision.
7. Result conversion.
8. Rounding.
9. Exception handling.

The existing integer MAC implementation cannot be treated as a floating-point implementation by changing only its operand width.

6.9 Verification requirement

Every format and legal format combination must be verified against an independent reference model.

Tests must cover:

- Normal values.
- Boundary values.
- Positive and negative values where applicable.
- Rounding and tie cases.
- Overflow.
- Underflow.
- NaNs where applicable.
- Infinities where applicable.
- Subnormals where applicable.
- Conversion behavior.
- Accumulation behavior.
- FMA behavior.
- Repeated accumulation.

No format may be declared supported solely because its encoding or datapath interface exists.

7. SYSTOLIC EXECUTION ARCHITECTURE

7.1 Architectural organization

The N200 Tensor Engine must support a two-dimensional systolic execution structure.

The architectural matrix dimensions "M", "N" and "K" must remain independent of the physical array dimensions.

The implementation must support tiled execution when a complete matrix operation exceeds the available physical array.

The selected reference dataflow organization is Output-Stationary.

7.2 Output-Stationary reference organization

Output-Stationary is the proposed architectural reference organization for the N200 Tensor systolic execution model.

Its defining behavior is:

- Each processing element maintains its assigned output accumulation state locally during the relevant computation interval.
- Operand A propagates horizontally through the systolic structure.
- Operand B propagates vertically through the systolic structure.
- Each PE performs the multiplication and accumulation associated with its assigned output contribution.
- Partial sums remain associated with the correct output element and operation.
- Completed output values are collected after their required reduction contributions have been processed.
- Results are transferred to the result collection and writeback subsystem.

The architecture must preserve correct operand alignment and accumulation ownership throughout the wavefront.

Output-Stationary is the reference organization, not a prohibition against future evaluation of other dataflows.

7.3 Processing element contract

Each processing element must provide a defined contract for:

- Operand acceptance.
- Operand propagation.
- Numeric operation selection.
- Multiplication.
- Accumulation.
- Accumulator initialization.
- Accumulator ownership.
- Accumulator state.
- Validity propagation.
- Stall handling.
- Result availability.
- Operation identity association.

A PE must not assume that an input valid signal alone guarantees that the downstream pipeline can accept data.

The final interface must support the selected lossless backpressure protocol.

7.4 Reusable integer MAC

The existing "systolic_pe.sv" provides a candidate signed integer multiply-accumulate implementation.

Its existing behavior is based on:

[
ACC \leftarrow ACC + (A \times B)
]

Its existing pipeline and operand forwarding must be preserved as historical implementation evidence.

Before any adaptation or integration, the implementation must be reviewed for:

- Validity alignment.
- Accumulator clear timing.
- Product pipeline behavior.
- Operand forwarding.
- Simultaneous clear and MAC behavior.
- Parameter boundary conditions.
- Integer overflow semantics.
- Operation ownership.
- Backpressure compatibility.

The existing implementation is not automatically compliant with the proposed 64-bit modular accumulator or the floating-point arithmetic contract.

7.5 Systolic propagation

The reference propagation direction is:

- Operand A: horizontal propagation.
- Operand B: vertical propagation.

The redesigned implementation must define:

- Operand injection.
- Wavefront scheduling.
- Propagation latency.
- Invalid-cycle behavior.
- Stall propagation.
- Pipeline flushing.
- Tile boundaries.
- Operation identity propagation.
- Accumulator ownership.
- Final partial-sum availability.

Operand A and B validity must remain aligned according to the operation's reduction index.

A stall must not cause operand duplication, operand loss or incorrect pairing.

7.6 Alternative dataflow evaluation

Output-Stationary is the initial reference organization.

Weight-Stationary, Input-Stationary or other dataflow organizations may be evaluated in later engineering analysis.

Any alternative must preserve:

- Matrix multiplication semantics.
- Numeric precision.
- Accumulation behavior.
- Operation identity.
- Concurrency isolation.
- Backpressure correctness.
- Result ordering.
- Memory visibility.

An alternative dataflow must not silently become normative without architectural review and a documented comparison.

7.7 Physical array dimensions

The historical 8×8 configuration is retained as a reference configuration only.

It is not the architectural maximum and does not establish the final physical array dimensions.

The physical array dimensions must be selected after analysis of:

- Cell area.
- Routing.
- Register cost.
- Accumulator organization.
- Clock distribution.
- Pipeline depth.
- Critical path.
- Memory bandwidth.
- Operand reuse.
- Expected tensor workload.
- Concurrent execution requirements.

No larger array is approved merely because parameterized RTL can elaborate it.

No fixed physical array dimensions are approved by this specification.

8. OPERAND BUFFER ARCHITECTURE

8.1 Architectural responsibilities

The operand buffer subsystem must provide:

- Matrix A storage.
- Matrix B storage.
- Operand loading.
- Format metadata.
- Matrix dimensions.
- Byte strides.
- Buffer ownership.
- Feed scheduling.
- Validity tracking.
- Load completion.
- Operation association.
- Stall management.
- Safe buffer release.

The buffers are part of the tensor execution subsystem. They must cooperate with the canonical N200 memory and DMA architecture.

They must not be treated as an independent architectural memory system.

8.2 Memory-backed loading

Tensor operands must be loadable from the N200 memory subsystem.

DMA-assisted movement must be supported through the approved memory and DMA contracts.

The operand-loading contract must account for:

- Source address.
- Transfer length.
- Matrix dimensions.
- Element format.
- Byte strides.
- Alignment.
- Operation identity.
- Transaction identity.
- Transfer completion.
- Error status.

The exact transaction structures must be coordinated with the future N200 Memory Architecture and DMA Architecture specifications.

8.3 Buffer capacity

Buffer capacity must be established through architectural and physical analysis.

No fixed matrix capacity, number of banks or buffer width is approved here.

The design must evaluate:

- Single-buffer execution.
- Double-buffered execution.
- Independent A and B buffer ownership.
- Reuse of previously loaded operands.
- Overlapping operand loading and computation.
- Concurrent operation requirements.
- Backpressure and memory latency.

8.4 Double buffering and prefetch

The architecture must permit evaluation of double buffering and prefetch.

When resources allow, the subsystem should prepare subsequent operand tiles while the current tile is being processed.

This overlap must not compromise:

- Buffer ownership.
- Operation isolation.
- Data integrity.
- Memory ordering.
- Accumulator correctness.
- Backpressure behavior.

Double buffering is an architectural capability to evaluate, not a fixed physical implementation requirement.

The number of buffers and their capacities remain open pending resource analysis.

8.5 Buffer ownership and lifecycle

The subsystem must define when a buffer is:

- Available.
- Reserved.
- Being loaded.
- Ready for execution.
- In use.
- Awaiting release.
- Invalid due to an error.

Every buffer reservation must be associated with the operation or operations that own it.

A buffer must not be overwritten while an active operation or unresolved transaction still depends on its contents.

A buffer must not be released merely because a local computation stage has stopped requesting data.

8.6 Operand validity

The subsystem must distinguish:

- Data received.
- Data validated.
- Complete operand tile.
- Operand tile available for execution.
- Operand tile consumed.
- Buffer safe for reuse.

A DMA completion signal must not be interpreted as tensor operation completion.

9. MEMORY AND DMA INTEGRATION

9.1 Architectural requirement

The tensor subsystem must use the canonical N200 memory transaction architecture.

It must not rely on direct matrix input pins as its only operational data source.

The tensor subsystem must support real operand acquisition and result transfer through memory and DMA.

9.2 Transaction contract

The final memory interface must define:

- Request validity.
- Request acceptance.
- Address.
- Read or write operation.
- Transfer size.
- Byte enables.
- Transaction identifier.
- Response validity.
- Response status.
- Backpressure.
- Ordering requirements.
- Error handling.

The exact signal names, transaction widths, ordering rules and outstanding transaction limits belong to the approved N200 Memory Architecture Specification.

This document does not create a competing memory protocol.

9.3 DMA responsibilities

DMA must provide actual data movement for tensor operands and results.

Descriptor decoding or descriptor acceptance alone does not establish DMA functionality.

The architecture must distinguish:

1. Descriptor acceptance.
2. Descriptor validation.
3. DMA request acceptance.
4. Source memory access.
5. Actual data movement.
6. Destination memory access.
7. Transfer completion.
8. Transfer error.
9. Tensor operation readiness.

A tensor operation must not begin consuming an operand tile until the required data has been received and validated.

9.4 Operation and transaction association

Memory and DMA transactions associated with tensor operations must preserve sufficient identity to associate responses, errors and completion events with the correct operation.

The exact identifier widths and transaction-tag mapping must be defined jointly with the canonical memory and DMA contracts.

A response must not be attributed to another operation because of reuse of a buffer, transaction slot or operation identifier.

9.5 Historical descriptor exclusion

"Docs/architecture/N200_TENSOR_DMA_DESCRIPTOR_SPEC.md" is a historical ISA v2.0.0 specification.

Its historical 64-byte descriptor layout is not automatically inherited by this architecture.

The new tensor and DMA descriptor contracts must be defined and approved through the active N200 architecture hierarchy.

No descriptor field layout, descriptor version or opcode is allocated by this document.

9.6 Writeback integration

Tensor results must be written through the canonical memory transaction interface.

Writeback must preserve:

- Result coordinates.
- Output address.
- Output strides.
- Element format.
- Operation identity.
- Transaction identity.
- Error status.
- Completion status.

The subsystem must tolerate writeback backpressure without losing or duplicating results.

9.7 Parameters reserved for joint analysis

The following values remain open:

- Physical memory bus width.
- Number of memory banks.
- Number and capacity of operand buffers.
- DMA descriptor layout.
- DMA transfer limits.
- Transaction identifier width.
- Outstanding memory transaction depth.
- Arbitration policy.
- Memory response ordering.
- Buffer-to-memory mapping.

These parameters must be resolved through coordinated specifications and resource analysis, not independently assumed by the tensor subsystem.

10. ACCUMULATOR ARCHITECTURE

10.1 Responsibilities

The accumulator subsystem must manage:

- Accumulator initialization.
- Partial-sum updates.
- Accumulator precision.
- Accumulator ownership.
- Operation identity.
- Result validity.
- Accumulator overflow.
- Final result extraction.
- Result conversion.
- Writeback readiness.

10.2 Accumulator organization

Output-Stationary requires local accumulation state associated with the output contribution assigned to each PE during execution.

The architecture must evaluate the complete accumulator organization, including:

- PE-local accumulators.
- Additional accumulator storage when required.
- Tiled accumulation.
- Partial-sum transfer between execution stages.
- State preservation across stalls.
- State isolation across concurrent operations.

The selected implementation must support the approved numeric semantics and concurrency model.

10.3 Initialization

Every operation must have a defined accumulator initialization mode.

The architecture must prevent stale accumulator contents from affecting a new operation.

Accumulator initialization must be associated with an accepted operation and its execution context.

An accumulator must not be cleared or reused while another active operation still owns it.

10.4 Accumulator ownership

Every active accumulator state must have an identifiable owner.

An accumulator must not be reused by another operation until the previous owner has completed or has been safely cancelled and all dependent transactions have been resolved.

Concurrent operations must not corrupt each other's partial sums.

10.5 Accumulator arithmetic

Integer accumulation must follow the final integer accumulation contract established by the N200 Numeric Architecture and ISA v3.0.0 specifications.

The proposed 64-bit modular model in Section 6.3 is a tensor evaluation baseline pending global numeric architecture reconciliation.

Floating-point accumulation must follow the final approved floating-point accumulator, FMA and rounding contracts.

The proposed FP32, FMA and RNE behavior in Section 6 remains subject to that coordination.

No implementation may silently substitute a narrower accumulator or different overflow behavior from the finally approved contract.

10.6 Result validity

The design must distinguish:

1. Intermediate MAC activity.
2. Individual accumulator validity.
3. Completed output element.
4. Completed output tile.
5. Completed tensor operation.
6. Successful memory writeback where required.
7. Architectural operation completion.
8. Architectural retirement.

A PE-level valid signal must never be interpreted automatically as completion of the complete tensor operation.

11. RESULT COLLECTION AND WRITEBACK

11.1 Result collection

The subsystem must collect completed results in a deterministic and verifiable manner.

The result collection contract must preserve:

- Result coordinates.
- Tile coordinates.
- Element format.
- Accumulator format.
- Output address.
- Output stride.
- Operation identity.
- Result validity.
- Error status.

11.2 Writeback

Results must be transferred through the canonical memory interface.

The subsystem must support writeback backpressure.

A result must not be discarded, duplicated or silently overwritten when the receiving memory subsystem is unable to accept it.

11.3 Completion condition

An operation may report successful completion only after:

- All required computation is complete.
- All required output elements are valid.
- Result collection is complete.
- Required memory writeback transactions have reached their defined successful completion condition.
- No unresolved operation error prevents successful completion.

The completion contract must distinguish successful completion from error termination.

11.4 Result visibility

A result must not be exposed as a completed architectural result while it is incomplete.

The architecture must distinguish:

- Internal partial sums.
- Completed output elements.
- Completed output tiles.
- Results awaiting writeback.
- Successfully written results.
- Failed or incomplete results.

A consumer operation must not use a producer's result as a completed dependency until the producer has reached the required visibility condition.

11.5 Partial failures

The architecture must define how errors occurring after partial result production are reported.

The memory and tensor specifications must jointly define whether partial writes can be externally visible and how software identifies incomplete operations.

No implicit atomicity guarantee is assumed.

A failed operation must not publish incomplete output as a successful final result.

11.6 Completion identity

Every completion event must identify the operation to which it belongs.

Completion reporting must not depend on operations finishing in acceptance order.

A completion event must be generated exactly once for the corresponding terminal outcome.

12. CONCURRENT EXECUTION AND OPERATION MANAGEMENT

12.1 Architectural requirement

The tensor subsystem must provide a foundation for multiple pending and concurrent N200 tensor operations.

It must not assume that the complete tensor engine can execute only one operation at a time.

The architecture must support independent operation tracking, resource ownership, execution eligibility and completion.

12.2 Operation identification

Every accepted tensor operation must receive a unique Operation ID within the applicable identifier lifetime and scope.

The Operation ID must remain associated with:

- Operation acceptance.
- Operand loading.
- Buffer ownership.
- Memory and DMA transactions.
- Dependency tracking.
- Systolic execution.
- Accumulator state.
- Result collection.
- Writeback.
- Completion.
- Error reporting.
- Cancellation and recovery.

The identifier width, allocation mechanism, reuse rules and lifetime must be coordinated with the ISA v3.0.0 and system-level execution contracts.

No fixed Operation ID width is approved here.

12.3 Operation isolation

Each active operation must maintain isolated logical state.

Isolation must cover:

- Accumulator ownership.
- Buffer ownership.
- Result coordinates.
- Dependency state.
- Error state.
- Cancellation state.
- Completion state.

Physical resources may be shared when the scheduler and ownership mechanisms guarantee correct isolation.

A resource must never be reassigned while an unresolved operation or transaction can still modify or consume it.

12.4 Dependency tracking

The subsystem must track explicit dependencies involving:

- Input buffers.
- Accumulator resources.
- Output destinations.
- Memory transactions.
- DMA transfers.
- Shared execution resources.
- Producer and consumer operations.
- Required operation ordering.

An operation must not consume an operand, accumulator or result that is still owned by an incompatible operation.

Dependency resolution must distinguish data availability from successful producer completion.

12.5 Multiple outstanding operations

Multiple tensor operations may remain outstanding simultaneously.

The maximum number of accepted, pending and active operations is not fixed by this document.

The implementation must establish and verify its supported limits through:

- Resource analysis.
- Memory bandwidth analysis.
- Accumulator capacity.
- Buffer capacity.
- Operation tracking resources.
- Scheduling complexity.
- Physical timing evaluation.

The architecture must not assume a fixed maximum such as 2, 4, 8 or 16 without supporting analysis.

12.6 Independent completion

Operations may complete independently of their acceptance order.

The subsystem must associate every completion, failure or cancellation event with its correct Operation ID.

An operation waiting for a dependency or resource must not prevent unrelated eligible operations from progressing unless an explicitly documented shared-resource constraint requires it.

12.7 Scheduler requirements

The tensor scheduler must manage:

- Operation acceptance.
- Operation ID allocation.
- Resource availability.
- Buffer ownership.
- Dependency resolution.
- Execution eligibility.
- Dispatch.
- Backpressure.
- Completion.
- Cancellation.
- Error handling.
- Resource release.

Scheduling policy must prevent resource corruption and undefined execution ordering.

Fairness and starvation prevention must be evaluated and verified.

No specific scheduling algorithm or priority policy is fixed by this document.

13. BACKPRESSURE AND FLOW CONTROL

13.1 General requirement

Every inter-subsystem interface must define a lossless flow-control contract.

A valid transaction must not be silently dropped because a downstream resource is busy.

Backpressure must propagate correctly across the complete tensor execution path.

13.2 Required interfaces

Flow control must cover:

- Instruction acceptance.
- Operation acceptance.
- Operand loading.
- DMA requests.
- Memory responses.
- Operand-buffer feeds.
- PE propagation.
- Accumulator updates.
- Result collection.
- Writeback.
- Completion reporting.
- Cancellation handling.

13.3 Ready/valid contract

A ready/valid protocol is the preferred candidate for transaction-oriented interfaces.

Its exact adoption and signal contract must be coordinated across the N200 subsystems.

Where ready/valid is used:

- A transfer occurs only when valid and ready are both asserted.
- A producer must preserve transaction information while stalled.
- A consumer must not accept a transaction unless ready is asserted.
- Valid transaction information must remain stable until accepted.
- No transaction may be duplicated or silently discarded.
- Operation and transaction identity must remain associated with the accepted transfer.

13.4 Systolic stalls

The systolic implementation must define how stalls propagate through the array.

The design must prevent:

- Operand loss.
- Operand duplication.
- A/B validity misalignment.
- Reduction-index corruption.
- Accumulator corruption.
- Operation identity corruption.
- Premature completion.
- Incorrect wavefront timing.

A fixed feed counter is not sufficient when the execution pipeline can stall.

13.5 Resource-level backpressure

Backpressure must reflect the actual availability of the resource that receives the transaction.

It must be possible to distinguish stalls caused by:

- Memory.
- DMA.
- Operand buffers.
- Systolic execution.
- Accumulator availability.
- Result collection.
- Writeback.
- Completion reporting.

The exact signal-level implementation remains subject to the canonical subsystem interfaces.

13.6 Backpressure and concurrency

A stalled operation must preserve its state and ownership.

Unrelated operations may continue when independent resources are available and scheduling permits.

Backpressure must not cause one operation's transactions to be attributed to another operation.

14. OPERATION STATES, ERRORS AND EXCEPTIONS

14.1 Required operation states

The operation management model must distinguish the following states:

State| Meaning
Accepted| Operation request has been accepted
Pending| Operation is waiting for dependencies or scheduling
Executing| Operation is actively using execution resources
Waiting for resources| Operation cannot progress because a required resource is unavailable
Cancelling| Cancellation has been requested and safe termination is in progress
Completed| Operation has completed successfully
Failed| Operation has terminated with an error

The implementation may use additional internal states when necessary.

State transitions must be explicit and verifiable.

A state name alone does not establish that all required transactions or resource releases have completed.

14.2 Error categories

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
- Cancellation.
- Reset during execution.

14.3 Error isolation

Every error must be associated with the correct Operation ID.

An error in one operation must not corrupt unrelated operations.

The subsystem must preserve sufficient information to identify:

- The failed operation.
- The failing stage.
- The error category.
- Relevant transaction identity, where applicable.
- Whether partial output was produced.
- Whether writeback occurred.
- Whether resources remain pending release.

14.4 Error and completion distinction

An error must never be reported as successful completion.

A failed operation must not publish incomplete output as a valid final result.

Completion and error reporting must be independently identifiable for each operation.

14.5 Timeout behavior

Timeout mechanisms may be used to detect operations that fail to make progress within a defined policy.

A timeout must not automatically be classified as an arithmetic error.

The architecture must distinguish:

- Lack of progress.
- Resource starvation.
- Memory or DMA delay.
- Execution timeout.
- Explicit cancellation.
- Arithmetic or numeric exception.
- Transaction failure.

Timeout thresholds and recovery policy remain subject to system-level analysis.

15. CANCELLATION, RESET AND RECOVERY

15.1 Explicit cancellation

The architecture must support an explicit cancellation request associated with an Operation ID.

Cancellation must be distinguishable from successful completion and ordinary error termination.

15.2 Safe cancellation

Cancellation must not release or reuse buffers, accumulators or transaction resources while unresolved activity can still access them.

The cancellation process must account for:

- Active systolic work.
- Pending operand requests.
- Outstanding DMA transfers.
- Outstanding memory transactions.
- Result collection.
- Pending writeback.
- Completion reporting.

A cancellation request does not mean that every resource is immediately safe to reuse.

15.3 Cancellation completion

An operation may reach its terminal cancellation outcome only after the subsystem has established that:

- Further computation for the operation cannot modify architectural results.
- Relevant outstanding transactions have been resolved, safely terminated or otherwise accounted for under the memory and DMA contracts.
- Owned resources are safe to release.
- No stale response can corrupt a subsequently allocated operation.
- The cancellation outcome is associated with the correct Operation ID.

The exact handling of transactions that cannot be cancelled at the memory interface must be coordinated with the canonical memory and DMA specifications.

15.4 Reset behavior

The architecture must define:

- Reset behavior.
- Reset during active execution.
- Pipeline flush behavior.
- Accumulator invalidation.
- Buffer ownership recovery.
- Pending memory transaction handling.
- Operation cancellation or termination.
- Error recovery.
- Restart behavior.

Reset must not leave stale operation state that can be mistaken for a valid new operation.

15.5 Global and per-operation recovery

The architecture must evaluate recovery at both levels:

- Global subsystem reset.
- Operation-level cancellation and recovery.

The implementation must not assume that an operation-level recovery mechanism is equivalent to a global reset.

The exact reset scope and state-retention policy remain open for coordinated system-level definition.

15.6 Resource release

Resources may be released only after ownership and outstanding transaction conditions have been resolved.

Resource release must be deterministic and traceable.

A released resource must not retain valid state that can affect a future operation.

15.7 Diagnostic preservation

Recovery must preserve sufficient diagnostic information to identify the cause and stage of failure.

Diagnostic retention must not permit stale execution state to be interpreted as a valid result.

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
- Required dependency information, where architecturally exposed.

The exact representation may use architectural registers, descriptors, instruction operands or a combination.

No opcode, descriptor field layout or register field allocation is made by this document.

16.3 Acceptance and retirement

The ISA v3 contract must distinguish:

- Instruction decode.
- Tensor operation acceptance.
- Tensor operation execution.
- Tensor operation completion.
- Architectural retirement.

An instruction must not retire as successfully completed merely because the tensor controller accepted its request.

For asynchronous operations, the ISA must define how software observes completion, errors and synchronization.

16.4 Operation identity

The ISA and system execution contracts must define how an operation is associated with its Operation ID or equivalent tracking mechanism.

The identifier lifecycle must avoid ambiguity when identifiers are reused.

An operation identifier must not be reused while unresolved transactions or completion events can still refer to its previous owner.

16.5 Architectural state

The tensor architecture must coordinate with the ISA v3 definition of:

- Tensor registers, if defined.
- Descriptor references.
- Operation identifiers.
- Completion state.
- Error state.
- Synchronization state.
- Cancellation behavior.

Historical tensor register and opcode definitions are not automatically normative for ISA v3.

17. PERFORMANCE AND IMPLEMENTATION REQUIREMENTS

17.1 Frequency target

The tensor subsystem must be designed for the N200 300 MHz engineering objective.

This target is not an achieved frequency.

The corresponding nominal clock period is approximately 3.333 ns.

17.2 Timing evaluation

The design must evaluate:

- PE critical path.
- Multiplier implementation.
- Accumulator timing.
- Systolic propagation.
- Buffer access.
- Memory transaction latency.
- DMA interaction.
- Result collection.
- Routing congestion.
- Clock distribution.
- Pipeline depth.
- Backpressure overhead.
- Concurrent operation control.

17.3 Throughput evaluation

Performance evaluation must distinguish:

- Peak theoretical MAC throughput.
- Sustained MAC throughput.
- Effective tensor throughput.
- Memory-limited throughput.
- End-to-end operation latency.
- Tile execution latency.
- Concurrent operation throughput.
- Buffer utilization.
- Stall cycles.

Theoretical peak throughput must not be represented as measured throughput.

17.4 Performance evidence

No TOPS, TFLOPS, utilization, latency or frequency claim may be made without reproducible evidence.

All performance reports must identify:

- Implementation revision.
- Configuration.
- Numeric formats.
- Matrix dimensions.
- Memory assumptions.
- Concurrency level.
- Tool versions.
- Measurement methodology.
- Known limitations.

17.5 Physical parameters

The physical array dimensions, buffer capacities, pipeline depth and number of concurrent operations remain subject to analysis.

No parameter may be selected solely to produce a favorable theoretical throughput estimate.

18. VERIFICATION REQUIREMENTS

18.1 Verification principles

Verification must cover arithmetic correctness, transaction correctness, architectural integration, concurrency, cancellation and recovery.

A passing isolated test does not establish complete tensor conformance.

Every conformance claim must identify the implementation revision, test scope and reproducible execution evidence.

18.2 Independent reference model

Tensor results must be compared against an independent reference model.

The reference model must not reuse the same RTL arithmetic implementation as its only oracle.

The model must implement the final approved numeric and accumulation semantics.

Until the global numeric contracts are approved, tests of the proposed 64-bit modular, FP32, FMA and RNE behavior must be identified as proposal-level evaluation tests rather than final architectural conformance tests.

18.3 Matrix multiplication

Tests must include:

- 1×1 operations.
- Small square matrices.
- Non-square matrices.
- General non-identity matrices.
- K dimensions greater than two.
- Multiple output tiles.
- Multiple input tiles.
- Partial tiles.
- Signed positive and negative values.
- Zero values.
- Maximum and minimum values.
- Repeated accumulation.
- Boundary dimensions.

A single 2×2 test is insufficient to establish general matrix multiplication correctness.

18.4 Numeric formats

Every approved format and every legal format combination must have dedicated tests.

Tests must cover:

- Normal values.
- Boundary values.
- Rounding.
- Tie cases for RNE.
- Overflow.
- Underflow.
- NaNs where applicable.
- Infinities where applicable.
- Subnormals where applicable.
- Conversion.
- Accumulation.
- FMA behavior.

Integer tests must verify the final approved integer accumulation semantics and absence of implicit saturation.

Until the global accumulator contract is approved, 64-bit modular accumulation tests must be identified as evaluation tests.

Floating-point tests must verify the final approved accumulator precision and fused rounding behavior.

18.5 Accumulator tests

Verification must include:

- Initial accumulator state.
- Accumulator initialization.
- Accumulator clearing.
- Multiple MAC operations.
- Integer modular overflow.
- Floating-point precision.
- FMA behavior.
- Final result extraction.
- Independent accumulator ownership.
- Repeated operations.
- Stalls during accumulation.
- Operation cancellation.

Tests of proposed numeric behavior must remain distinguished from final conformance evidence until the corresponding global contracts are approved.

18.6 Memory and DMA tests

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
- Operation and transaction association.
- Buffer ownership during transfer.
- Safe resource release.

Tests must demonstrate actual data movement, not merely descriptor acceptance or simulated completion flags.

18.7 Backpressure tests

Verification must deliberately stall:

- Operand loading.
- Memory responses.
- DMA transfers.
- Systolic feeds.
- Accumulator access.
- Result collection.
- Writeback.
- Completion reporting.

The reference result must remain correct under arbitrary legal stall patterns.

Tests must detect transaction loss, duplication, reordering where prohibited and operation identity corruption.

18.8 Concurrency tests

Tests must include:

- Independent operations.
- Multiple pending operations.
- Multiple active operations within the implemented limit.
- Shared resource contention.
- Dependency stalls.
- Multiple outstanding operations.
- Completion in a different order from acceptance.
- Resource release.
- Starvation scenarios.
- Error isolation.
- Accumulator isolation.
- Buffer isolation.
- Cancellation of one operation while others continue.

18.9 Cancellation and recovery tests

Tests must include:

- Cancellation while pending.
- Cancellation while waiting for resources.
- Cancellation during operand loading.
- Cancellation during systolic execution.
- Cancellation during result collection.
- Cancellation with outstanding memory or DMA transactions.
- Safe resource release.
- Reset during execution.
- Recovery after failure.

18.10 End-to-end tests

The final verification path must demonstrate:

ISA v3 Tensor Instruction
    -> Decode
    -> Operation Acceptance
    -> Operation ID Allocation
    -> Validation
    -> Dependency Resolution
    -> Memory / DMA Operand Loading
    -> Tensor Buffer
    -> Systolic Execution
    -> Accumulation
    -> Result Collection
    -> Memory Writeback
    -> Completion or Error
    -> Architectural Retirement

A standalone PE test, systolic array simulation or 2×2 matrix test does not establish end-to-end tensor conformance.

18.11 Full-load verification

Verification must include prolonged workloads with:

- Repeated matrix operations.
- Multiple concurrent operations.
- Sustained memory and DMA traffic.
- Variable backpressure.
- Buffer reuse.
- Resource contention.
- Error injection where applicable.
- Cancellation and recovery.
- Repeated completion and retirement.

The tests must detect state leakage, resource leaks, deadlock, starvation, data corruption and operation identity errors.

18.12 Reproducibility and CI

Required verification must be reproducible through documented automated workflows, including GitHub Actions.

Evidence must identify:

- Source revision.
- Testbench revision.
- Reference model revision.
- Configuration.
- Tool versions.
- Test results.
- Failure logs where applicable.

A test that has not been executed successfully must remain marked as pending.

A workflow definition alone is not evidence that its tests passed.

19. EXISTING RTL MIGRATION AND PRESERVATION PLAN

19.1 Migration principles

The migration must preserve historical evidence.

Existing RTL must be evaluated against the new architectural contracts before reuse.

The current implementation must not constrain the new architecture merely because it already exists.

19.2 Module migration

Module| Migration direction
"systolic_pe.sv"| Preserve integer MAC concept; adapt arithmetic and flow-control contract
"systolic_array.sv"| Preserve propagation structure; redesign validity, operation ownership and stall behavior
"systolic_buffer.sv"| Replace internal-only matrix loading with memory-backed buffer architecture
"systolic_ctrl.sv"| Replace fixed-cycle controller with operation-aware scheduling
"Tile_Core_Compute.sv"| Redesign around canonical tensor interfaces
"N200_Top.sv"| Remove reliance on register-mapped prototype as the final tensor architecture
3D compute wrappers| Integrate only after canonical tensor execution is established

19.3 Migration conditions

Any reused module must demonstrate:

- Correct arithmetic.
- Correct pipeline behavior.
- Compatibility with the approved numeric formats.
- Correct operation identity.
- Correct resource ownership.
- Lossless backpressure.
- Correct completion behavior.
- Compatibility with the canonical memory and DMA interfaces.
- Reproducible verification.

19.4 Source preservation

No source file may be overwritten until its current GitHub version has been fetched, audited and assigned an explicit migration action.

No legacy source may be deleted as part of this specification.

Historical modules, testbenches, CI workflows and implementation evidence must remain traceable.

A replacement module does not automatically invalidate the historical implementation.

20. IMPLEMENTATION AND QUALIFICATION PHASES

The tensor subsystem must follow a controlled implementation sequence.

These phases define a future engineering roadmap. They do not authorize implementation or synthesis by themselves.

PHASE A — ARCHITECTURAL CLOSURE

1. Incorporate the approved tensor operation model.
2. Incorporate the approved numeric and accumulator semantics.
3. Establish Output-Stationary as the reference dataflow.
4. Establish multiple-operation execution requirements.
5. Establish operation identity and dependency requirements.
6. Establish memory and DMA integration requirements.
7. Establish result visibility and writeback requirements.
8. Establish cancellation and recovery requirements.
9. Establish mandatory verification requirements.
10. Identify all remaining cross-subsystem dependencies.

Acceptance:

The tensor architectural decisions are documented, traceable and consistent with the Level 1 and Level 2 architecture.

PHASE B — CROSS-SUBSYSTEM CONTRACT CLOSURE

1. Coordinate tensor interfaces with ISA v3.0.0.
2. Coordinate memory transactions with the N200 Memory Architecture Specification.
3. Coordinate actual data movement with the N200 DMA Architecture and Descriptor Specification.
4. Coordinate operation dependencies with the N200 Parallel and Concurrent Execution Specification.
5. Resolve identifier lifecycle and transaction association.
6. Resolve cancellation behavior for outstanding transactions.
7. Resolve result visibility and partial-write handling.
8. Document all remaining microarchitectural parameters.

Acceptance:

All required architectural dependencies have approved contracts or explicitly documented implementation constraints.

PHASE C — MICROARCHITECTURE

1. Analyze physical systolic array dimensions.
2. Define PE interfaces.
3. Define operand injection and wavefront scheduling.
4. Define operand buffer capacity and ownership.
5. Evaluate double buffering and prefetch.
6. Define accumulator resource organization.
7. Define scheduler and dependency tracking.
8. Define backpressure behavior.
9. Define result collection and writeback resources.
10. Evaluate supported concurrent operation limits.

Acceptance:

A reviewed microarchitecture demonstrates how the approved architectural behavior can be implemented within analyzed resource constraints.

PHASE D — RTL FOUNDATION

Subject to separate implementation authorization:

1. Adapt the integer MAC candidate.
2. Implement the canonical PE interface.
3. Implement the systolic array interface.
4. Implement operand buffering.
5. Implement numeric datapaths.
6. Implement accumulator management.
7. Implement tensor operation control.
8. Implement operation identity and dependency tracking.
9. Implement memory and DMA integration.
10. Implement result writeback.
11. Implement cancellation and recovery.

Acceptance:

The implementation has passed the applicable unit-level verification requirements.

PHASE E — INTEGRATION

1. Integrate ISA v3 decode.
2. Integrate operation acceptance.
3. Integrate operation ID allocation.
4. Integrate dependency control.
5. Integrate memory transactions.
6. Integrate DMA.
7. Integrate concurrent scheduling.
8. Integrate writeback and retirement.
9. Integrate runtime and emulator behavior.

Acceptance:

The complete architectural execution path is operational and has reproducible integration evidence.

PHASE F — VERIFICATION

1. Numeric reference-model verification.
2. PE verification.
3. Array verification.
4. Buffer verification.
5. Accumulator verification.
6. Backpressure verification.
7. Memory and DMA verification.
8. Concurrency verification.
9. Cancellation and recovery verification.
10. General matrix multiplication verification.
11. End-to-end tensor verification.
12. Full-load and prolonged regression.
13. Reproducible GitHub Actions execution.

Acceptance:

All required tensor conformance criteria are demonstrated with reproducible evidence.

PHASE G — ASAP7 QUALIFICATION

Physical implementation preparation must follow the approved ASAP7 methodology.

Before synthesis, the project must independently satisfy all applicable qualification and authorization requirements.

Synthesis remains prohibited until:

- The required qualification conditions are complete.
- The synthesis configuration is reviewed.
- The user gives explicit synthesis authorization.

Acceptance:

A separately authorized and reproducible synthesis evaluation is completed.

PHASE H — PHYSICAL IMPLEMENTATION AND TIMING

Only after the applicable authorization:

1. Floorplanning.
2. Placement.
3. Clock-tree synthesis.
4. Routing.
5. Parasitic extraction.
6. Static timing analysis.
7. Physical implementation audit.
8. Area and power evaluation.
9. Timing evaluation against the 300 MHz objective.

Acceptance:

Reproducible physical-design evidence establishes the achieved results and remaining limitations.

21. ARCHITECTURAL ACCEPTANCE CRITERIA

The N200 Tensor Subsystem cannot be declared architecturally complete until all applicable requirements are demonstrated and the relevant cross-subsystem contracts have been approved.

ID| Requirement| Acceptance evidence
TENSOR-001| ISA v3-compatible tensor operation interface| ISA and integration conformance
TENSOR-002| General matrix multiplication| Independent differential tests
TENSOR-003| Matrix multiply-accumulate| Arithmetic reference tests
TENSOR-004| Seven-format evaluation set| Dedicated format verification
TENSOR-005| Integer accumulation semantics| Bit-exact tests against the final approved accumulator contract
TENSOR-006| Floating-point accumulation| Numeric reference tests against the final approved accumulator contract
TENSOR-007| FMA and rounding behavior| Bit-exact arithmetic tests against the final approved numeric contract
TENSOR-008| Output-Stationary reference execution| PE and array verification
TENSOR-009| Correct systolic operand propagation| Wavefront and stall tests
TENSOR-010| Non-square matrix execution| General matrix tests
TENSOR-011| Tiled matrix execution| Multi-tile differential tests
TENSOR-012| Memory-backed operand loading| Actual memory transaction tests
TENSOR-013| Functional DMA integration| Real data-movement tests
TENSOR-014| Correct buffer ownership| Ownership and reuse tests
TENSOR-015| Correct accumulator ownership| Concurrent accumulation tests
TENSOR-016| Multiple outstanding operations| Concurrency tests
TENSOR-017| Operation ID integrity| Identity and lifecycle tests
TENSOR-018| Explicit dependency tracking| Producer-consumer tests
TENSOR-019| Independent completion| Out-of-order completion tests
TENSOR-020| Lossless backpressure| Adversarial stall tests
TENSOR-021| Correct result collection| Coordinate and ordering tests
TENSOR-022| Functional memory writeback| Memory visibility tests
TENSOR-023| Correct error isolation| Error injection tests
TENSOR-024| Safe cancellation| Cancellation and resource tests
TENSOR-025| Recovery correctness| Reset and recovery tests
TENSOR-026| Full end-to-end execution| ISA-to-memory integration tests
TENSOR-027| Full-load reliability| Prolonged workload regression
TENSOR-028| Reproducible verification| GitHub Actions evidence

An unverified requirement must remain explicitly marked as pending.

A successful PE test or systolic array simulation is insufficient for architectural acceptance.

A successful 2×2 matrix test is insufficient to claim general matrix multiplication.

A declared interface is insufficient to claim functional memory, DMA or writeback behavior.

Numeric acceptance criteria must use the final approved N200 numeric and ISA contracts. Evaluation against a proposed numeric baseline does not establish final architectural conformance.

22. CLOSED DECISIONS WITHIN THIS PROPOSAL

The following architectural decisions are closed within the scope of the v0.2.1 tensor proposal.

Their closure means that this proposal has selected a coherent reference direction. It does not mean that every decision has received independent Level 1 or Level 2 normative approval.

Decision area| Proposed tensor baseline
Numeric format set| INT8, INT16, FP8 E4M3FN, FP8 E5M2, FP16, BF16 and FP32 as the architectural evaluation set
Integer accumulation| 64-bit modular arithmetic proposed for evaluation; pending global numeric architecture reconciliation
Floating-point accumulation| FP32 proposed baseline; pending global numeric architecture reconciliation
Floating-point fused operation| FMA proposed behavior; pending global numeric architecture reconciliation
Rounding| RNE proposed default; pending global numeric architecture reconciliation
Implicit saturation| Not permitted as an undocumented behavior
Reference dataflow| Output-Stationary
PE accumulation| Local accumulation state associated with output ownership
Operand A propagation| Horizontal
Operand B propagation| Vertical
Matrix execution| Tiled execution, including non-square matrices
Historical 8×8 array| Reference only, not architectural maximum
Concurrency| Multiple pending and concurrent operations
Operation identity| Unique Operation ID within its defined lifecycle and scope
Dependencies| Explicit tracking
Operation state| Isolated ownership and execution state
Completion| Independent of acceptance order
Memory integration| Canonical transaction-based N200 memory architecture
DMA| Actual data movement with verified transfer completion
Operand buffers| Operation-aware ownership and safe reuse
Prefetch| Permitted when resources allow
Double buffering| Required evaluation, not fixed physical assumption
Writeback| Transactional, with backpressure
Result visibility| Final results exposed only after required completion conditions
Cancellation| Explicit and operation-associated
Error handling| Isolated by operation
Recovery| Safe resource release and diagnostic preservation
Verification| Independent reference models, general matrices, concurrency, full-load and end-to-end tests

The decisions in this table establish the internal architectural direction of this proposal.

They do not establish that the corresponding RTL, runtime, DMA or physical implementation already exists.

They do not override the Level 1 requirements, Level 2 master architecture, ISA v3.0.0 or future global numeric contracts.

Any decision requiring authority outside this Level 3 tensor specification remains conditional on that authority.

23. OPEN PARAMETERS AND CROSS-SUBSYSTEM DEPENDENCIES

The tensor proposal closes its internal reference architecture while leaving the following implementation parameters and cross-subsystem contracts open.

Open item| Required analysis or authority
Legal numeric format combinations| Numeric architecture and ISA v3
Final integer accumulator width and overflow semantics| N200 Numeric Architecture and ISA v3
Final floating-point accumulator semantics| N200 Numeric Architecture and ISA v3
Exact floating-point exceptional-value behavior| Numeric architecture
Physical systolic array dimensions| Area, timing, routing and workload analysis
PE pipeline depth| Microarchitecture and timing analysis
Operand buffer capacity| Memory bandwidth and resource analysis
Number of buffer banks| Memory and physical analysis
Double-buffer implementation details| Resource and throughput analysis
Prefetch scheduling details| Memory, DMA and scheduler contracts
Descriptor field layout| ISA v3 and DMA specification
Memory transaction width| N200 Memory Architecture Specification
Memory bank organization| N200 Memory Architecture Specification
Transaction identifier width| Memory and DMA contracts
Operation ID width| ISA and system execution contracts
Maximum active operation count| Buffer, accumulator and scheduler resource analysis
Outstanding memory transaction depth| Memory and DMA architecture
Scheduler algorithm and priority policy| Parallel and Concurrent Execution Specification
Fairness implementation| Scheduler microarchitecture
Exact cancellation of outstanding transactions| Memory and DMA contracts
Global reset scope| System architecture
Partial-write visibility and recovery| Memory and tensor contracts
Physical implementation limits| ASAP7 qualification and implementation analysis

These open items do not invalidate the proposed tensor reference architecture.

They must not be converted silently into implementation assumptions or normative global decisions.

The 64-bit modular integer accumulation, FP32 floating-point accumulation, FMA and RNE selections remain proposed tensor baselines until the global numeric architecture and ISA contracts establish their final normative status.

24. GOVERNANCE AND CHANGE CONTROL

This document is a proposed Level 3 subsystem specification.

It remains subordinate to the document hierarchy established by:

"Docs/architecture/N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md"

The Level 1 N200 requirements and Level 2 master architecture remain authoritative.

24.1 Normative approval conditions

This document becomes an approved normative baseline only after:

1. Architectural review.
2. Consistency review against Level 1 and Level 2 documents.
3. Cross-subsystem dependency review.
4. Resolution or explicit assignment of remaining open contracts.
5. Explicit architectural approval.
6. Version and status update.

The consistency review recorded in version 0.2.1 does not, by itself, constitute normative architectural approval.

24.2 Cross-subsystem change control

Changes to the ISA instruction contract must be coordinated with the ISA v3.0.0 specification.

Changes to memory transactions must be coordinated with the N200 Memory Architecture Specification.

Changes to DMA behavior must be coordinated with the N200 DMA Architecture and Descriptor Specification.

Changes to concurrency and synchronization must be coordinated with the N200 Parallel and Concurrent Execution Specification.

Changes to numeric behavior must be coordinated with the N200 Numeric Architecture and ISA specifications.

24.3 Implementation governance

Experimental implementations must not silently become normative architecture.

Implementation files must follow the approved architectural specifications and their corresponding requirements.

Every conformance claim must be traceable to its requirement, implementation revision and verification evidence.

No existing historical module may be treated as an approved implementation solely because it is retained as a candidate.

24.4 Synthesis and physical design restrictions

This document does not authorize synthesis or physical implementation execution.

Synthesis authorization remains independent of architectural approval.

The required qualification conditions and explicit user authorization remain mandatory.

SYNTHESIS AUTHORIZATION: NOT APPROVED.

25. FINAL ARCHITECTURAL STATEMENT

The N200 Tensor Subsystem will retain the existing integer MAC and systolic propagation implementation as reusable engineering candidates.

The new architecture will not be constrained by the limitations of the historical implementation.

Output-Stationary is the proposed reference organization for systolic execution.

The subsystem must support multiple independent tensor operations with explicit operation identity, dependency tracking, resource ownership, isolated accumulator state and independent completion.

Memory-backed operand acquisition, real DMA data movement, transactional writeback and end-to-end backpressure are mandatory architectural requirements.

Numeric behavior must follow the seven-format architectural evaluation set.

The proposed 64-bit modular integer accumulation, FP32 floating-point accumulation, FMA behavior and RNE rounding rules remain tensor-level evaluation baselines pending reconciliation with the global N200 Numeric Architecture and ISA v3.0.0 contracts.

The final subsystem must provide a complete and verifiable execution path from ISA v3 tensor operations to memory-backed operand loading, systolic computation, accumulation, result writeback and architectural completion.

General matrix correctness, concurrency, error isolation, cancellation, recovery and full-load reliability must be demonstrated through independent reference models and reproducible verification evidence.

No subsystem capability or performance target may be declared achieved without reproducible implementation and verification evidence.

The 300 MHz target remains an engineering objective, not an achieved result.

Synthesis authorization remains independent and unchanged.

---

END OF DOCUMENT — N200 TENSOR ARCHITECTURE SPECIFICATION v0.2.1 PROPOSED

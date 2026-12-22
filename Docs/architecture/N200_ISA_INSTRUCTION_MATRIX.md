AINeuronX N200 — ISA Instruction Matrix

- Document ID: "N200-ISA-MATRIX-001"
- Architecture Version: "v2.0.0"
- Status: "HISTORICAL — N200 ISA v2.0.0; NOT CURRENT NORMATIVE AUTHORITY"
- Historical Canonical Specification (ISA v2.0.0): "Docs/architecture/N200_ISA_SPEC.md"
- Instruction Width: Fixed 32-bit, Little-Endian
- Vector Register Width: 512-bit (64 bytes)
- Vector Register Count: 32 ("V0"–"V31")
- Tensor Descriptor Size: 64 bytes
- DMA Descriptor Size: 64 bytes
- Descriptor Alignment: 64 bytes
- Copyright: Copyright (c) 2026 AINeuronX. All rights reserved.

---

HISTORICAL ARCHIVE NOTICE — N200 ISA v2.0.0

DOCUMENT CLASSIFICATION: HISTORICAL IMPLEMENTATION MATRIX

This document preserves the N200 ISA v2.0.0 instruction matrix, architectural register matrix, implementation tracking records, and associated historical validation requirements.

N200 ISA v2.0.0 is no longer the current normative architecture for the N200 redesign. This matrix is not an active normative specification and MUST NOT be used to constrain, define, or validate N200 ISA v3.0.0.

The active N200 architectural authority is governed by:

- "Docs/architecture/N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md"
- "Docs/architecture/N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md"
- "Docs/architecture/N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md"

The redesigned N200 instruction set is being developed as N200 ISA v3.0.0. ISA v3.0.0 will become the normative ISA only after its specification is formally reviewed and approved under the N200 document governance process.

All references below to canonical specifications, authority rules, implementation closure, instruction definitions, register definitions, and conformance tracking apply exclusively to the historical N200 ISA v2.0.0 baseline. References to the v2.0.0 ISA specification and Tensor/DMA descriptor specification identify the historical documents governing that version only.

The matrix is retained for traceability, compatibility analysis, and preservation of prior engineering evidence. Its implementation statuses and validation records are historical evidence; they do not establish conformance of the redesigned architecture.

Current status: HISTORICAL REFERENCE ONLY — NOT THE ACTIVE N200 ISA INSTRUCTION MATRIX.

---

1. Purpose and Normative Authority

This document provides the instruction matrix and implementation tracking reference for the AINeuronX N200 Instruction Set Architecture.

The canonical normative specification is:

"Docs/architecture/N200_ISA_SPEC.md"

The Tensor and DMA descriptor binary layouts are additionally defined by:

"Docs/architecture/N200_TENSOR_DMA_DESCRIPTOR_SPEC.md"

Authority rules:

1. The canonical N200 ISA specification governs instruction encoding and architectural behavior.
2. The Tensor/DMA descriptor specification governs descriptor binary layouts.
3. This matrix MUST remain consistent with both documents.
4. In case of disagreement, the canonical ISA specification governs instruction behavior, and the descriptor specification governs descriptor field layouts.
5. This matrix MUST NOT independently introduce instruction encodings, register widths, data types, or architectural semantics that contradict the governing specifications.

Implementation status and architectural definition are separate concepts.

Status| Meaning
"SPECIFIED"| Architectural behavior is defined.
"IMPLEMENTED"| Implementation exists but has not completed conformance validation.
"CONFORMANT"| Implementation has passed applicable architectural conformance tests.
"RESERVED"| Not available for execution.
"PENDING"| Implementation evidence is not yet available or complete.

No instruction is considered "CONFORMANT" solely because it appears in this matrix.

---

2. Architectural Register Matrix

All architectural register specifiers use five bits unless explicitly stated otherwise.

Register File| Registers| Count| Width| Architectural Purpose
Scalar| "S0"–"S31"| 32| 32-bit| Scalar arithmetic, counters, addresses and predicates
Vector| "V0"–"V31"| 32| 512-bit| Variable-lane SIMD processing
Tensor| "T0"–"T31"| 32| 64-bit| Tensor descriptor pointers
DMA| "D0"–"D31"| 32| 64-bit| DMA descriptor pointers
Vector Mask| "M0"–"M7"| 8| 64-bit| Per-lane predication

2.1 Scalar Registers

- All 32 scalar registers are general-purpose.
- "S0" is not hardwired to zero.
- Scalar arithmetic uses 32-bit modular arithmetic unless otherwise specified.
- Source operands MUST be read before destination writeback.
- Source/destination aliasing is permitted.
- Format M local-address calculations use the unsigned scalar value, zero-extended to 64 bits, before adding the immediate offset.
- Address overflow MUST be detected.

2.2 Vector Registers

The N200 vector register architecture is fixed at 512 bits per register.

Property| Architectural Requirement
Register count| 32
Register identifiers| "V0"–"V31"
Register width| 512 bits
Register size| 64 bytes
Element ordering| Little-endian
Lane 0| Least significant element
Aliasing| Permitted
Source read behavior| Read before destination writeback

2.3 Variable Lane Capacity

Element Width| Maximum Lanes| Register Width
8-bit| 64| 512-bit
16-bit| 32| 512-bit
32-bit| 16| 512-bit

The 512-bit register width defines storage capacity. It does not establish FP64 or INT64 arithmetic support.

2.4 Vector Length and Masks

- "VLEN" is a seven-bit architectural value.
- Valid range is 0–64.
- Active lanes MUST NOT exceed the capacity of the selected element type.
- Eight mask registers are defined: "M0"–"M7".
- Each mask register contains 64 bits.
- A mask bit of "1" enables its corresponding lane.
- A mask bit of "0" disables its corresponding lane.
- Masked-off destination lanes MUST preserve their previous values.
- Inactive tail lanes MUST NOT cause architecturally visible out-of-range memory accesses.
- No dedicated VLEN or mask-control opcode is allocated in N200 ISA v2.0.0.

2.5 Tensor Registers

- "T0"–"T31" are 64-bit architectural registers.
- Each Tensor register contains an unsigned 64-bit pointer to a Tensor descriptor.
- Each Tensor descriptor is exactly 64 bytes.
- Descriptor pointers MUST be 64-byte aligned.
- Tensor registers do not directly contain tensor payload data.
- Tensor payload addresses are obtained from the descriptor's "data_addr" field.

2.6 DMA Registers

- "D0"–"D31" are 64-bit architectural registers.
- Each DMA register contains an unsigned 64-bit pointer to a DMA descriptor.
- Each DMA descriptor is exactly 64 bytes.
- Descriptor pointers MUST be 64-byte aligned.
- DMA registers do not directly contain DMA payload data.
- DMA descriptors define transfer addresses, dimensions, transport, completion and error information.

---

3. Instruction Encoding

All instructions use a fixed 32-bit encoding.

3.1 Format R — Compute

31      28 27      22 21      17 16      12 11       7 6         0
+----------+----------+----------+----------+----------+-----------+
|  Domain  |  Opcode  |   dst    |   src0   |   src1   |   flags   |
|  4 bits  |  6 bits  |  5 bits  |  5 bits  |  5 bits  |  7 bits   |
+----------+----------+----------+----------+----------+-----------+

3.2 Format M — Memory / DMA

31      28 27      22 21      17 16      12 11                    0
+----------+----------+----------+----------+----------------------+
|  Domain  |  Opcode  |   reg    |   base   |         imm          |
|  4 bits  |  6 bits  |  5 bits  |  5 bits  |       12 bits        |
+----------+----------+----------+----------+----------------------+

3.3 Format S — Control / Synchronization

31      28 27      22 21      17 16      12 11                    0
+----------+----------+----------+----------+----------------------+
|  Domain  |  Opcode  |  scope   |   cond   |      imm / offset    |
|  4 bits  |  6 bits  |  5 bits  |  5 bits  |       12 bits        |
+----------+----------+----------+----------+----------------------+

3.4 Field Interpretation

Field| Bits| Width| Meaning
Domain| "[31:28]"| 4| Architectural execution domain
Opcode| "[27:22]"| 6| Operation identifier
Destination / Register / Scope| "[21:17]"| 5| Destination, descriptor register or scope
Source 0 / Base / Condition| "[16:12]"| 5| Source, base register or condition
Source 1| "[11:7]"| 5| Second source register
Flags| "[6:0]"| 7| Data type and instruction modifiers
Immediate| "[11:0]"| 12| Immediate or offset in Formats M and S

3.5 Encoding Requirements

- Every instruction MUST be exactly 32 bits.
- Reserved bits MUST be encoded as zero.
- Unassigned field combinations MUST be rejected unless explicitly permitted by the canonical specification.
- Format M offsets are unsigned 12-bit byte offsets unless otherwise specified.
- Format S branch offsets are signed 12-bit values scaled by four bytes.
- Format M local-address addition MUST be performed using 64-bit arithmetic after zero-extending the scalar base value.
- Address overflow MUST be detected rather than silently wrapped.

---

4. Domain Allocation

Domain| Hex| Execution Unit| Legal Opcode Allocation
"DOMAIN_SCALAR"| "0x0"| Scalar Control ALU| "0x00"–"0x0F"
"DOMAIN_VECTOR"| "0x1"| 512-bit Variable-Lane SIMD| "0x10"–"0x1F"
"DOMAIN_TENSOR"| "0x2"| Tensor / Systolic Subsystem| "0x20"–"0x2F"
"DOMAIN_DMA"| "0x3"| DMA Engine| "0x30"–"0x37"
"DOMAIN_SYNC"| "0x4"| Synchronization Controller| "0x38"–"0x3F"
Reserved| "0x5"–"0xE"| Future N300 extensions| None
Reserved| "0xF"| No N200 allocation| None

Reserved domains and unassigned opcodes MUST raise "illegal_instr".

Domain "0xF" is reserved. No System Trap or Debug instruction is allocated in N200 ISA v2.0.0.

---

5. Numeric Data Types

Encoding| Identifier| Element Width| Arithmetic Accumulator
"000"| "DTYPE_INT8"| 8-bit| INT32
"001"| "DTYPE_INT16"| 16-bit| INT32
"010"| "DTYPE_FP8"| 8-bit| FP32
"011"| "DTYPE_FP16"| 16-bit| FP32
"100"| "DTYPE_FP32"| 32-bit| FP32
"101"–"111"| Reserved| —| —

5.1 FP8 Subtypes

FP8 supports two explicitly identified representations:

Subtype Bit| Representation
"0"| E4M3FN
"1"| E5M2

For Tensor descriptor dtype encoding:

- Bits "[2:0]" identify the DType.
- Bit "[3]" identifies the FP8 subtype.
- Bits "[7:4]" MUST be zero.
- For non-FP8 types, bit "[3]" MUST be zero.

The same FP8 subtype identity applies to instruction flags only where the instruction explicitly defines FP8 subtype handling.

5.2 Instruction Flags

Bits| Meaning
"[2:0]"| DType where defined by the instruction
"[3]"| FP8 subtype where explicitly supported
"[6:4]"| Instruction-specific modifiers

Unsupported or unallocated flag combinations MUST raise "illegal_instr".

5.3 Numeric Conformance

The following remain implementation-closure requirements:

- Bit-exact FP8 arithmetic.
- E4M3FN and E5M2 behavior.
- NaN handling.
- Subnormal handling.
- Saturation behavior.
- Rounding behavior.
- Floating-point conversion and accumulation behavior.

No implementation may claim bit-exact numeric conformance without applicable tests.

---

6. Instruction Matrix — Scalar Domain

"DOMAIN_SCALAR = 0x0"

Mnemonic| Opcode| Format| Syntax| Architectural Semantics| Definition Status
"SC_NOP"| "0x00"| R| "SC_NOP"| Advances PC by four bytes without architectural state change.| SPECIFIED
"SC_ADD"| "0x01"| R| "SC_ADD dst, src0, src1"| "S[dst] = S[src0] + S[src1]", 32-bit modular arithmetic.| SPECIFIED
"SC_SUB"| "0x02"| R| "SC_SUB dst, src0, src1"| "S[dst] = S[src0] - S[src1]", 32-bit modular arithmetic.| SPECIFIED
"SC_BRANCH"| "0x03"| S| "SC_BRANCH cond, imm"| If "S[cond] != 0", "PC = PC + sign_ext(imm << 2)".| SPECIFIED

Only the instructions listed in this table are allocated in the canonical scalar domain.

---

7. Instruction Matrix — Vector Domain

"DOMAIN_VECTOR = 0x1"

All vector instructions operate on the 512-bit vector register architecture.

Mnemonic| Opcode| Format| Syntax| Architectural Semantics| Definition Status
"V_LOAD"| "0x10"| M| "V_LOAD dst, base, imm"| Loads 512 bits from "S[base] + imm" into "V[dst]".| SPECIFIED
"V_STORE"| "0x11"| M| "V_STORE src, base, imm"| Stores 512 bits from "V[src]" to "S[base] + imm".| SPECIFIED
"V_ADD"| "0x12"| R| "V_ADD dst, src0, src1, flags"| Lane-wise addition using selected DType and active vector length.| SPECIFIED
"V_MUL"| "0x13"| R| "V_MUL dst, src0, src1, flags"| Lane-wise multiplication using selected DType and active vector length.| SPECIFIED
"V_MAC"| "0x14"| R| "V_MAC dst, src0, src1, flags"| Lane-wise multiply-accumulate using the defined accumulator class.| SPECIFIED
"V_REDUCE"| "0x15"| R| "V_REDUCE dst, src0, flags"| Horizontal sum across active lanes, writing the result into lane 0 of "V[dst]".| SPECIFIED

7.1 Vector Lane Mapping

Data Type| Element Width| Maximum Lanes
"DTYPE_INT8"| 8-bit| 64
"DTYPE_FP8"| 8-bit| 64
"DTYPE_INT16"| 16-bit| 32
"DTYPE_FP16"| 16-bit| 32
"DTYPE_FP32"| 32-bit| 16

7.2 Vector Execution Requirements

1. Active lane count MUST NOT exceed the selected type's lane capacity.
2. Lane 0 MUST occupy the least significant element position.
3. Element packing MUST be little-endian.
4. Source values MUST be captured before destination writeback.
5. Source/destination aliasing MUST be supported.
6. Masked-off destination lanes MUST preserve their previous values.
7. Tail lanes MUST remain inactive and preserve their previous destination values.
8. Full-register loads and stores MUST transfer exactly 64 bytes.
9. No arithmetic operation may infer FP64 or INT64 from register width.
10. Integer ADD and MUL MUST use modular arithmetic at the element width.
11. Integer MAC MUST use the defined 32-bit accumulator class.
12. Floating-point arithmetic MUST follow the bit-exact behavior established by the applicable numeric specification.

7.3 Vector Features Not Yet Allocated

The following capabilities do not have dedicated instruction encodings in this version:

- Explicit VLEN configuration instruction.
- Explicit mask-register load/store instruction.
- Dedicated vector compare instruction.
- Dedicated vector select instruction.
- Dedicated vector conversion instruction.
- Dedicated vector activation instructions.
- Dedicated vector exponential or reciprocal-square-root instructions.

Implementations MUST NOT assign undocumented opcodes to these features.

---

8. Instruction Matrix — Tensor Domain

"DOMAIN_TENSOR = 0x2"

Tensor registers contain descriptor pointers. They do not directly contain matrix tiles or tensor payload data.

Mnemonic| Opcode| Format| Syntax| Architectural Semantics| Definition Status
"T_LOAD"| "0x20"| M| "T_LOAD dst, base, imm"| Loads a 64-bit Tensor descriptor pointer from memory at "S[base] + imm" into "T[dst]".| SPECIFIED
"T_STORE"| "0x21"| M| "T_STORE src, base, imm"| Stores the 64-bit Tensor descriptor pointer in "T[src]" to memory at "S[base] + imm".| SPECIFIED
"T_MATMUL"| "0x22"| R| "T_MATMUL dst, src0, src1, flags"| Executes descriptor-defined matrix multiplication: "C = A × B".| SPECIFIED
"T_CONV"| "0x23"| R| "T_CONV dst, src0, src1, flags"| Executes descriptor-defined two-dimensional convolution.| SPECIFIED
"T_ACT"| "0x24"| R| "T_ACT dst, src0, flags"| Applies the activation selected by instruction flags to the source descriptor's tensor data.| SPECIFIED

8.1 Tensor Descriptor Contract

Property| Requirement
Descriptor size| 64 bytes
Descriptor alignment| 64 bytes
Pointer width| 64 bits
Magic| "N2TD"
Descriptor version| 1
Byte ordering| Little-endian
Tensor pointer registers| "T0"–"T31"

Descriptor fields are defined in:

"Docs/architecture/N200_TENSOR_DMA_DESCRIPTOR_SPEC.md"

8.2 Tensor Descriptor Validation

Before execution, implementations MUST validate:

- Descriptor pointer alignment.
- Descriptor magic.
- Descriptor version.
- DType and FP8 subtype.
- Rank.
- Layout.
- Dimensions.
- Strides.
- Accumulator type.
- Reserved fields.
- Operation-specific parameters.
- Payload address validity under the implementation's memory contract.

Invalid descriptors MUST NOT be executed.

Tensor descriptor validation MUST complete before output data is modified.

8.3 T_LOAD and T_STORE

"T_LOAD" loads a 64-bit descriptor pointer from memory into a Tensor register.

"T_STORE" stores a 64-bit descriptor pointer from a Tensor register into memory.

These instructions transfer descriptor references only.

They MUST NOT be interpreted as tensor payload or matrix tile transfers.

8.4 T_MATMUL

Register interpretation:

Register| Meaning
"T[dst]"| Output matrix C
"T[src0]"| Input matrix A
"T[src1]"| Input matrix B

Operation:

"C = A × B"

All descriptors MUST specify:

- Rank 2.
- ROW_MAJOR layout.
- Compatible dimensions.
- Valid byte strides.
- Compatible DType and accumulator type.

Dimensions:

- A: "[M, K]"
- B: "[K, N]"
- C: "[M, N]"

Required equalities:

- "A.dim1 = B.dim0"
- "C.dim0 = A.dim0"
- "C.dim1 = B.dim1"

The final element stride MUST equal the element width in bytes. Row strides MUST be sufficient to contain the corresponding row.

"param0" and "param1" MUST be zero.

Instruction flags:

- "[2:0]": DType.
- "[3]": FP8 subtype where applicable.
- "[6:4]": MUST be zero.

Instruction flags MUST match the participating descriptors.

8.5 T_CONV

Register interpretation:

Register| Meaning
"T[dst]"| Output tensor
"T[src0]"| Input tensor
"T[src1]"| Filter tensor

Required layouts:

Tensor| Layout| Dimensions
Input| NHWC| "[N, H, W, Cin]"
Filter| HWIO| "[Kh, Kw, Cin, Cout]"
Output| NHWC| "[N, Hout, Wout, Cout]"

Input channels MUST equal filter input channels.

Output channels MUST equal filter output channels.

Batch dimension MUST be preserved.

"param0":

- "[7:0]": "stride_h"
- "[15:8]": "stride_w"
- "[23:16]": "dilation_h"
- "[31:24]": "dilation_w"

"param1":

- "[7:0]": "pad_top"
- "[15:8]": "pad_bottom"
- "[23:16]": "pad_left"
- "[31:24]": "pad_right"

Stride and dilation values MUST be in the range 1–255.

Padding values MUST be in the range 0–255.

Output dimensions MUST match the canonical specification:

"Hout = floor((H + pad_top + pad_bottom - dilation_h × (Kh - 1) - 1) / stride_h) + 1"

"Wout = floor((W + pad_left + pad_right - dilation_w × (Kw - 1) - 1) / stride_w) + 1"

Non-positive or inconsistent output dimensions MUST be rejected.

Instruction flags:

- "[2:0]": DType.
- "[3]": FP8 subtype where applicable.
- "[6:4]": MUST be zero.

8.6 T_ACT

Register interpretation:
- "T[dst]": Output tensor.
- "T[src0]": Input tensor.
- "src1" MUST be zero.

Input and output dimensions MUST match.

Flags:

Bits| Meaning
"[2:0]"| DType
"[3]"| FP8 subtype where applicable
"[6:4]"| Activation

Activation values:

Bits "[6:4]"| Activation
"000"| Identity
"001"| ReLU
"010"| ReLU6
Other| Reserved and illegal

Definitions:

- ReLU: "max(x, 0)"
- ReLU6: "min(max(x, 0), 6)"

The DType and FP8 subtype MUST match the input and output descriptor data types.

8.7 Tensor Completion

- Tensor operations MUST validate required descriptors before modifying output data.
- Tensor operations MUST complete their architectural effects before retiring.
- A retired Tensor operation MUST have completed its specified output writes or raised an architectural execution fault.
- "SYNC" remains a pipeline ordering fence for covered operations that may still be in flight.
- Tensor retirement MUST NOT be confused with asynchronous DMA completion.

No Tensor instruction is considered implementation-conformant without applicable execution and descriptor-validation tests.

---

9. Instruction Matrix — DMA Domain

"DOMAIN_DMA = 0x3"

Mnemonic| Opcode| Format| Syntax| Architectural Semantics| Definition Status
"DMA_LOAD"| "0x30"| M| "DMA_LOAD reg, base, imm"| Initiates HOST transfer from remote memory to local memory.| SPECIFIED
"DMA_STORE"| "0x31"| M| "DMA_STORE reg, base, imm"| Initiates HOST transfer from local memory to remote memory.| SPECIFIED
"DMA_WAIT"| "0x32"| M| "DMA_WAIT reg, 0, 0"| Waits for the selected DMA descriptor to reach COMPLETE or ERROR.| SPECIFIED
"DMA_SEND"| "0x33"| M| "DMA_SEND reg, base, imm"| Initiates NoC transfer from local memory to remote memory.| SPECIFIED
"DMA_RECV"| "0x34"| M| "DMA_RECV reg, base, imm"| Initiates NoC transfer from remote memory to local memory.| SPECIFIED

9.1 DMA Descriptor Contract

Property| Requirement
Descriptor size| 64 bytes
Descriptor alignment| 64 bytes
Pointer width| 64 bits
Magic| "N2DM"
Descriptor version| 1
Byte ordering| Little-endian
DMA pointer registers| "D0"–"D31"

Descriptor fields are defined in:

"Docs/architecture/N200_TENSOR_DMA_DESCRIPTOR_SPEC.md"

9.2 DMA Descriptor Validation

Before accepting a transfer, implementations MUST validate:

- Descriptor pointer alignment.
- Descriptor magic.
- Descriptor version.
- Transport.
- Flags.
- Remote address.
- Transfer length.
- Row dimensions.
- Strides.
- Remote endpoint.
- Completion status.
- Error fields.
- Reserved fields.

A descriptor MUST NOT be modified by software while its transfer is active.

Invalid descriptors MUST NOT start a partial transfer.

9.3 DMA Transport Selection

Instruction| Required Transport| Direction
"DMA_LOAD"| HOST ("0x00")| Remote to local
"DMA_STORE"| HOST ("0x00")| Local to remote
"DMA_SEND"| NOC ("0x01")| Local to remote
"DMA_RECV"| NOC ("0x01")| Remote to local

A transport/opcode mismatch MUST be rejected.

For HOST transport, "remote_endpoint" MUST be zero.

For NOC transport, "remote_endpoint" MUST identify a valid endpoint.

9.4 DMA Address Calculation

The local address is:

"local_addr = zero_extend_64(S[base]) + imm"

The addition MUST use 64-bit arithmetic.

Address overflow MUST be rejected.

The remote address is obtained from the descriptor's 64-bit "remote_addr" field.

Transfer direction:

- "DMA_LOAD": remote source, local destination.
- "DMA_STORE": local source, remote destination.
- "DMA_SEND": local source, NoC remote destination.
- "DMA_RECV": NoC remote source, local destination.
- "DMA_RECV": NoC remote source, local destination.

---

10. Instruction Matrix — Synchronization Domain

"DOMAIN_SYNC = 0x4"

Mnemonic| Opcode| Format| Syntax| Architectural Semantics| Definition Status
"SYNC"| "0x38"| S| "SYNC"| Pipeline fence for covered active Vector and Tensor operations.| SPECIFIED
"BARRIER"| "0x39"| S| "BARRIER scope"| Synchronization barrier using the encoded tile-group scope.| SPECIFIED
"SYNC_DMA"| "0x3A"| S| "SYNC_DMA"| Architectural visibility fence for covered completed DMA writes.| SPECIFIED

10.1 SYNC

"SYNC" waits until all previously issued Vector and Tensor operations covered by its architectural scope have retired or faulted.

Requirements:

- Covered operations MUST reach architectural retirement or fault.
- "SYNC" MUST NOT be treated as DMA completion.
- "SYNC" MUST NOT replace "DMA_WAIT".
- "SYNC" MUST NOT independently establish DMA destination-memory visibility.

10.2 SYNC_DMA

"SYNC_DMA" establishes the architectural visibility fence for completed DMA writes within its defined visibility scope.

Requirements:

- Transfer acceptance MUST NOT be interpreted as completion.
- Implementations MUST NOT expose a DMA transfer as complete before required destination visibility is established.
- DMA visibility behavior MUST be consistent across hardware, emulator and applicable tests.

10.3 BARRIER

"BARRIER" synchronizes the participating tile group identified by its scope field.

10.3.1 BARRIER Encoding

BARRIER uses Format S.

Field| Bits| Width| Requirement
scope| "[21:17]"| 5| Configured tile-group ID, 0–31
cond| "[16:12]"| 5| MUST equal zero
imm| "[11:0]"| 12| MUST equal zero

Encoding requirements:

- "scope[4:0]" identifies a configured tile-group ID in the range 0–31.
- "cond[4:0]" MUST be zero.
- "imm[11:0]" MUST be zero.
- Any nonzero "cond" or "imm" value MUST raise "illegal_instr".
- The five-bit scope field permits 32 possible group identifiers. It does not imply that all identifiers are configured or available.

10.3.2 Tile-Group Configuration

- The platform MUST define the tile-group configuration before BARRIER execution.
- Each configured group ID MUST identify at least one participating tile.
- Group IDs range from 0 through 31.
- A scope referring to an unconfigured group MUST raise "illegal_instr".
- Tile-group membership MUST remain stable while a barrier operation for that group is pending.
- The same tile-group configuration MUST be used by compiler target validation, emulator execution, and RTL execution.
- The target platform configuration MUST identify the participating tiles associated with every configured group ID.
- An empty or undefined tile group MUST NOT be treated as a valid configured group.

10.3.3 BARRIER Synchronization Behavior

- Every participating tile MUST reach the matching BARRIER before the group barrier is released.
- A tile MUST NOT pass the barrier until all participating tiles in that configured group have reached the same barrier instance.
- Barrier completion MUST release all participating tiles consistently.
- Implementations MUST prevent mismatched group membership or configuration changes from causing premature barrier release.
- A barrier operation MUST be associated with its configured group and matching barrier instance.
- A tile outside the configured group MUST NOT be counted as a participant in that group's barrier.
- A tile MUST NOT be released from a barrier before all configured participants have reached the matching barrier instance.

10.3.4 BARRIER Validation Requirements

Compiler:

- The compiler MUST validate the scope against the target platform's configured tile groups.
- The compiler MUST reject a scope that is not configured for the selected target.
- The compiler MUST reject nonzero "cond" and "imm" fields.
- Target topology information MUST be available to the compiler's target-validation process.

Emulator:

- The emulator MUST use the configured tile-group mapping for the selected target.
- The emulator MUST reject scopes that do not identify a configured group.
- The emulator MUST reject nonzero "cond" and "imm" fields.
- The emulator MUST enforce configured group membership and matching barrier behavior.

RTL:

- The RTL MUST use the configured tile-group mapping for the implemented target.
- The RTL MUST reject scopes that do not identify a configured group.
- The RTL MUST reject nonzero "cond" and "imm" fields.
- The RTL MUST enforce configured group membership and barrier release behavior.

Cross-implementation requirements:

- Compiler, emulator, and RTL MUST agree on group membership and barrier behavior.
- Invalid scope encodings or unconfigured group IDs MUST be rejected as "illegal_instr".
- An implementation MUST NOT silently substitute a default tile group for an unconfigured scope.
- A configuration mismatch MUST NOT produce a successful BARRIER execution.

10.3.5 BARRIER Conformance

BARRIER implementation conformance requires tests covering:

- All 32 possible scope field encodings.
- Configured group acceptance.
- Unconfigured group rejection.
- Empty group rejection.
- Nonzero "cond" rejection.
- Nonzero "imm" rejection.
- Single-tile configured group behavior.
- Multi-tile group synchronization.
- Waiting for all configured participants.
- Consistent release of participating tiles.
- Exclusion of nonparticipating tiles.
- Tile-group membership stability while a barrier is pending.
- Compiler target-topology validation.
- Emulator configured-group validation.
- RTL configured-group validation.
- Compiler/emulator/RTL configuration agreement.
- Invalid configuration and scope fault behavior.

No BARRIER implementation is considered conformant solely because it decodes opcode "0x39".

---

11. Reserved and Unallocated Instructions

The following opcode ranges remain unallocated:

Domain| Allocated Instructions| Unallocated Range
Scalar| "0x00"–"0x03"| "0x04"–"0x0F"
Vector| "0x10"–"0x15"| "0x16"–"0x1F"
Tensor| "0x20"–"0x24"| "0x25"–"0x2F"
DMA| "0x30"–"0x34"| "0x35"–"0x37"
Synchronization| "0x38"–"0x3A"| "0x3B"–"0x3F"

Unallocated opcodes MUST raise "illegal_instr".

Domains "0x5"–"0xE" are reserved for future architectural generations.

Domain "0xF" is reserved and has no N200 Trap or Debug instruction allocation.

Implementations MUST reject reserved domains and unallocated opcodes.

---

12. Illegal Instructions and Architectural Faults

The following conditions MUST be rejected:

1. Reserved domain.
2. Unassigned opcode.
3. Reserved DType.
4. Unsupported instruction modifier.
5. Invalid register specifier.
6. Invalid VLEN or lane configuration.
7. Invalid Tensor descriptor.
8. Invalid DMA descriptor.
9. Invalid Tensor operation dimensions or layouts.
10. Invalid DMA transport/opcode combination.
11. DMA_WAIT with nonzero base or immediate fields.
12. Invalid BARRIER scope.
13. Invalid descriptor alignment.
14. Address overflow.
15. BARRIER with nonzero "cond" field.
16. BARRIER with nonzero "imm" field.
17. BARRIER referencing an unconfigured tile-group ID.
18. BARRIER referencing an undefined or empty tile group.
19. BARRIER execution using an undefined or changing tile-group configuration.

A descriptor validation failure MUST NOT silently initiate a partial Tensor operation or DMA transfer.

A DMA execution error MUST be reported through the descriptor status/error contract and the architectural fault mechanism.

Hardware, emulator and compiler legality checks MUST agree.

The exact exception delivery mechanism is implementation-specific. Architectural fault classification MUST remain consistent.

BARRIER configuration validation MUST distinguish a syntactically valid five-bit scope value from a configured tile-group ID. A scope value between 0 and 31 is not sufficient to establish that the corresponding group exists.

---

13. Implementation Conformance Tracking

Architectural specification status MUST remain separate from implementation evidence.

Component| Required Evidence| Status
Instruction decoder| Exact domain, opcode, format and illegal-instruction tests| PENDING
Scalar register file| 32 usable registers and scalar operation tests| PENDING
512-bit vector register storage| 32 registers × 512 bits| PENDING
Variable-lane SIMD| 8/16/32/64 lane capacity tests where applicable to storage and active-lane boundaries| PENDING
Vector masks| Masked-off lane preservation tests| PENDING
Vector tail handling| Active-lane boundary tests| PENDING
Vector memory| Full 64-byte load/store tests| PENDING
Vector arithmetic| Bit-exact integer and floating-point tests| PENDING
Tensor register file| 32 × 64-bit descriptor pointers| PENDING
Tensor descriptor handling| 64-byte descriptor validation tests| PENDING
Tensor MATMUL| Matrix dimensions, strides and execution tests| PENDING
Tensor CONV| NHWC/HWIO mapping and output-dimension tests| PENDING
Tensor ACT| Identity, ReLU and ReLU6 tests| PENDING
DMA register file| 32 × 64-bit descriptor pointers| PENDING
DMA descriptor handling| 64-byte descriptor validation tests| PENDING
DMA HOST engine| Actual transfer and error tests| PENDING
DMA NoC engine| Endpoint and transfer tests| PENDING
DMA completion| Status transitions and DMA_WAIT tests| PENDING
DMA visibility| Destination visibility and SYNC_DMA tests| PENDING
SYNC synchronization| Vector and Tensor retirement tests| PENDING
BARRIER encoding validation| Scope, cond and imm legality tests| PENDING
BARRIER tile-group configuration| Configured group mapping and membership validation| PENDING
BARRIER synchronization| Multi-tile arrival, waiting and release tests| PENDING
BARRIER cross-implementation agreement| Compiler, emulator and RTL topology and behavior agreement| PENDING
Compiler| Encoding and decoding agreement, including target topology validation| PENDING
Emulator| Architectural execution agreement, including configured BARRIER groups| PENDING
RTL| Decoder and execution conformance, including configured BARRIER groups| PENDING
N200 Virtual Runtime| Architectural compatibility and execution tests| PENDING

A component may be marked "CONFORMANT" only after the applicable tests pass and the evidence is recorded.

Passing decoder tests does not establish Tensor or DMA execution conformance.

A simulation-only DMA state machine does not establish real memory-transfer conformance.

A narrower runtime implementation MUST NOT be declared fully conformant with the 512-bit N200 ISA architecture.

BARRIER conformance MUST NOT be declared without evidence that compiler, emulator, and RTL use equivalent configured tile-group mappings and synchronization behavior.

---

14. Required Architectural Validation Suite

The N200 ISA validation suite MUST include the following categories.

14.1 Encoding Tests

- Fixed 32-bit instruction width.
- Correct domain extraction.
- Correct opcode extraction.
- Correct Format R, M and S field extraction.
- Reserved domain rejection.
- Unallocated opcode rejection.
- Reserved DType rejection.
- Unsupported modifier rejection.
- Reserved field validation.
- Cross-domain opcode rejection.

14.2 Scalar Tests

- All 32 scalar registers are writable and readable.
- No hardwired-zero register behavior.
- 32-bit modular ADD and SUB.
- Branch condition behavior.
- Signed branch offset calculation.
- Source/destination aliasing.
- Read-before-write semantics.

14.3 Vector Tests

- 32 registers of 512 bits each.
- Full 64-byte vector load/store.
- Little-endian lane packing.
- INT8: 64 lanes.
- FP8: 64 lanes.
- INT16: 32 lanes.
- FP16: 32 lanes.
- FP32: 16 lanes.
- VLEN boundary values.
- Masked-off lane preservation.
- Tail handling.
- Source/destination aliasing.
- Integer overflow behavior.
- Bit-exact floating-point behavior.
- FP8 E4M3FN and E5M2 behavior.
- Invalid lane capacity rejection.

14.4 Tensor Tests

- 64-byte Tensor descriptor layout.
- Descriptor pointer alignment.
- Descriptor magic and version validation.
- Descriptor DType and subtype validation.
- Descriptor dimension and stride validation.
- T_LOAD pointer transfer.
- T_STORE pointer transfer.
- T_MATMUL dimensions and matrix multiplication.
- T_MATMUL output semantics "C = A × B".
- T_CONV NHWC/HWIO mapping.
- T_CONV output-dimension validation.
- T_ACT Identity behavior.
- T_ACT ReLU behavior.
- T_ACT ReLU6 behavior.
- Invalid descriptor rejection.
- Output preservation on descriptor validation failure.
- Tensor retirement behavior.

14.5 DMA Tests

- 64-byte DMA descriptor layout.
- Descriptor pointer alignment.
- Descriptor magic and version validation.
- HOST transport selection.
- NoC transport selection.
- Transfer direction.
- Local and remote address calculations.
- Address overflow rejection.
- Transfer byte count.
- Row count and row byte validation.
- Stride validation.
- Endpoint validation.
- Completion status transitions.
- Error code reporting.
- Descriptor protection during active transfer.
- DMA_WAIT terminal-state behavior.
- DMA execution fault behavior.
- Destination memory visibility.

14.6 Synchronization Tests

SYNC:

- SYNC Vector retirement.
- SYNC Tensor retirement.
- SYNC behavior for covered operations.
- SYNC must not be interpreted as DMA completion.

SYNC_DMA:

- SYNC_DMA completed-write visibility.
- DMA destination visibility before completion exposure.
- Hardware/emulator visibility agreement.

BARRIER encoding:

- Correct Format S field extraction.
- All 32 possible scope field encodings.
- Nonzero cond rejection.
- Nonzero imm rejection.
- Invalid scope rejection.
- Unconfigured group ID rejection.
- Undefined group rejection.
- Empty group rejection.

BARRIER tile-group configuration:

- Configured group lookup.
- Target topology validation.
- Compiler configured-group validation.
- Emulator configured-group validation.
- RTL configured-group validation.
- Identical group membership across compiler, emulator and RTL.
- Stable membership while a barrier is pending.
- Rejection of undefined or inconsistent configuration.

BARRIER synchronization:

- Single-tile group synchronization.
- Multi-tile group synchronization.
- Waiting for all configured participants.
- Prevention of premature barrier release.
- Consistent release of all participating tiles.
- Exclusion of nonparticipating tiles.
- Matching barrier instance behavior.
- Hardware/emulator consistency.
- RTL/emulator synchronization agreement.

14.7 Cross-Implementation Tests

- Compiler versus emulator instruction encoding.
- Emulator versus RTL architectural behavior.
- RTL versus canonical instruction matrix.
- Descriptor parsing agreement.
- Fault classification agreement.
- DMA status and visibility agreement.
- Compiler target topology versus emulator tile-group configuration.
- Emulator tile-group configuration versus RTL tile-group configuration.
- BARRIER encoding legality agreement.
- BARRIER group membership agreement.
- BARRIER synchronization and release agreement.

---

15. Version Compatibility

- This matrix corresponds to N200 ISA "v2.0.0".
- The canonical specification remains "N200-ISA-SPEC-001 v2.0.0".
- The 512-bit vector register architecture remains mandatory.
- Tensor registers remain 64-bit descriptor pointers.
- DMA registers remain 64-bit descriptor pointers.
- Tensor and DMA descriptors remain version 1 and exactly 64 bytes.
- This update does not create an ISA v2.1 release.
- No domain, opcode assignment, instruction width or instruction format is added or changed.
- N300 extensions remain outside the N200 instruction allocation.
- Any future incompatible ISA encoding or architectural register change requires a separately approved architecture revision.

---

16. Change Record

Version 2.0.0 — Matrix Reconciliation Update

- Synchronized the matrix with "N200-ISA-SPEC-001 v2.0.0".
- Preserved all existing domain allocations.
- Preserved all existing opcode assignments.
- Preserved the fixed 32-bit instruction format.
- Standardized 512-bit vector registers.
- Standardized 32 vector registers ("V0"–"V31").
- Standardized 64-byte full-register transfers.
- Standardized 32 Tensor registers containing 64-bit descriptor pointers.
- Standardized 32 DMA registers containing 64-bit descriptor pointers.
- Incorporated the 64-byte Tensor descriptor contract.
- Incorporated the 64-byte DMA descriptor contract.
- Replaced obsolete Tensor tile-transfer descriptions with descriptor-reference semantics.
- Defined "T_MATMUL" as "C = A × B".
- Added Tensor matrix multiplication dimension and stride requirements.
- Added Tensor convolution layout and parameter requirements.
- Added Tensor activation definitions.
- Defined FP8 E4M3FN and E5M2 subtype identification.
- Defined DMA HOST and NoC transport relationships.
- Defined DMA address calculation and overflow behavior.
- Defined DMA transfer dimensions and stride requirements.
- Defined DMA completion status and error codes.
- Defined the complete "DMA_WAIT" Format M encoding restriction.
- Distinguished Tensor retirement from DMA completion and visibility.
- Clarified "SYNC", "SYNC_DMA" and "BARRIER".
- Defined BARRIER scope as a configured tile-group identifier in the range 0–31.
- Defined BARRIER Format S field restrictions: cond and imm MUST be zero.
- Defined tile-group configuration and nonempty group requirements.
- Defined tile-group membership stability while a barrier is pending.
- Defined BARRIER participant arrival, matching barrier instance and release behavior.
- Required compiler target-topology validation for configured tile groups.
- Required emulator and RTL validation against the same tile-group configuration.
- Required cross-implementation agreement for BARRIER configuration and execution.
- Expanded BARRIER illegal-instruction conditions and architectural fault validation.
- Expanded synchronization conformance tracking and required architectural tests.
- Reserved domain "0xF" without Trap or Debug opcode allocation.
- Separated architectural definition from implementation conformance.
- Expanded the required architectural validation suite.
- Preserved N200 ISA version "v2.0.0".

End of N200 ISA Instruction Matrix

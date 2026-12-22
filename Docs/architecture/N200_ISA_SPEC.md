AINeuronX N200 Instruction Set Architecture (ISA) Specification

- Document ID: "N200-ISA-SPEC-001"
- Architecture Version: "v2.0.0"
- Status: "HISTORICAL — N200 ISA v2.0.0; NOT CURRENT NORMATIVE AUTHORITY"
- Target Implementation: "55 nm CMOS (ICS55)" @ "75 MHz" nominal
- Instruction Width: Fixed "32-bit" word
- Byte Ordering: Little-endian
- Vector Register Width: "512-bit"
- Vector Register Count: "32" ("V0"–"V31")
- Tensor Descriptor Specification: "N200-TD-DMA-001"
- Tensor Descriptor Size: "64 bytes"
- DMA Descriptor Size: "64 bytes"
- Descriptor Alignment: "64 bytes"
- Supersedes: "v1.0.0" and "N200-ISA-MATRIX-001" (Reconciliation Draft)

HISTORICAL ARCHIVE NOTICE — N200 ISA v2.0.0

DOCUMENT CLASSIFICATION: HISTORICAL ARCHITECTURAL RECORD

This document preserves the complete N200 ISA v2.0.0 specification as an immutable historical engineering reference.

N200 ISA v2.0.0 is no longer the current normative architecture for the N200 redesign.

The active N200 architectural authority is governed by:

- "Docs/architecture/N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md"
- "Docs/architecture/N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md"
- "Docs/architecture/N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md"

The redesigned N200 instruction set is being developed as N200 ISA v3.0.0. ISA v3.0.0 will become the normative ISA only after its specification is formally reviewed and approved under the N200 document governance process.

All instruction encodings, register definitions, descriptor relationships, implementation-closure statements, and normative language below describe the historical v2.0.0 architecture only. They must not be interpreted as requirements or restrictions on the v3.0.0 redesign.

This archive is retained to preserve historical decisions, compatibility information, implementation evidence, and traceability. It is not deleted, superseded in place, or retroactively rewritten.

Current status: HISTORICAL REFERENCE ONLY — NOT THE ACTIVE N200 ISA SPECIFICATION.

---

1. Architectural Overview and Governing Rules

2. The AINeuronX N200 ISA is an independent, clean-sheet 32-bit instruction set designed for systolic tensor acceleration, SIMD vector processing, and deterministic DMA orchestration. It is not a derivative of RISC-V, ARM, or CUDA.

3. This document is the canonical architectural specification for N200 ISA v2.0.0. Any discrepancy between this document, the instruction matrix, compiler, emulator, RTL, and virtual runtime MUST be resolved through the N200 v2.0.0 closure process.

4. Bits "[31:28]" with values "0x5" through "0xE" are reserved for future N300 extensions. These domains MUST be rejected by N200 implementations.

5. Domain "0xF" is reserved. No System Trap or Debug instruction is architecturally allocated in N200 ISA v2.0.0.

6. Every instruction is exactly 32 bits. Instruction addresses advance in four-byte units unless modified by a control-flow instruction.

7. Register specifiers are five bits wide and address 32 entries per architectural register file, except the eight-entry vector mask file.

8. The vector register file consists of 32 registers, each exactly 512 bits (64 bytes). This is an architectural requirement independent of any narrower current implementation.

9. An instruction being specified does not imply that it is implemented in RTL, emulator, compiler, or N200 Virtual Runtime. Implementation conformance MUST be verified independently.

10. A 512-bit vector register does not imply FP64 or INT64 arithmetic. Only explicitly defined data types are valid for arithmetic instructions.

11. Tensor and DMA descriptor contracts are defined by this document together with "Docs/architecture/N200_TENSOR_DMA_DESCRIPTOR_SPEC.md". The descriptor document is normative for binary descriptor layouts; this document is normative for instruction encoding and architectural instruction behavior.

12. Architectural Register Model

Each processing tile ("AINeuronX_TILE_XY") and global controller exposes partitioned, domain-specific register files.

Register File| Count| Width| Addressing| Architectural Role
Scalar ("S0"–"S31")| 32| 32-bit| 5-bit| Loop counters, base addresses, branch predicates
Vector ("V0"–"V31")| 32| 512-bit| 5-bit| Variable-lane SIMD operations and activations
Tensor ("T0"–"T31")| 32| 64-bit| 5-bit| Tensor descriptor pointers
DMA ("D0"–"D31")| 32| 64-bit| 5-bit| DMA descriptor pointers
Vector Mask ("M0"–"M7")| 8| 64-bit| 3-bit| Per-lane predication

2.1 Scalar Register File

- "S0" through "S31" are general-purpose 32-bit registers.
- No scalar register is architecturally reserved as a hardwired zero register.
- Scalar arithmetic uses 32-bit modular wrap-around unless an instruction explicitly defines another behavior.
- Register aliasing is permitted.
- Source operands MUST be read before destination writeback.
- Format M local-address calculations use the unsigned value of the selected scalar register, zero-extended to 64 bits, before adding the immediate offset.

2.2 Vector Register File

- 32 architectural registers: "V0"–"V31".
- Each register is exactly 512 bits or 64 bytes.
- Lane interpretation depends on the instruction's DType.
- Vector elements use little-endian packing.
- Lane 0 occupies the least significant element bits.

Element Width| Maximum Lane Capacity
8-bit| 64
16-bit| 32
32-bit| 16

The 64-bit storage capacity of a vector register does not authorize 64-bit arithmetic.

2.3 Vector Length

- "VLEN" is a seven-bit architectural value.
- Valid range: "0" through "64".
- Active lane count MUST NOT exceed the capacity of the selected element type.
- An operation exceeding the valid lane capacity MUST raise an illegal-operation exception.
- The reset value of "VLEN" is architecturally undefined.
- A scalar-control operation may modify "VLEN"; no dedicated VLEN opcode is allocated in v2.0.0. Implementations MUST NOT invent an instruction encoding for it.

2.4 Vector Mask Registers

- Eight mask registers are defined: "M0"–"M7".
- Each mask register contains 64 bits.
- Each bit corresponds to a vector lane.
- A bit set to "1" enables its lane; a bit set to "0" disables it.
- Masked-off destination lanes MUST preserve their previous values.
- Inactive lanes MUST NOT cause architecturally visible out-of-range memory accesses.

2.5 Vector Aliasing and Tail Handling

- Source and destination register aliasing is permitted.
- All source operands MUST be obtained from the architectural pre-instruction state.
- Destination writeback MUST occur only after the required source values have been captured.
- Operations MUST process only active lanes.
- Tail lanes and masked-off lanes MUST preserve their previous destination values.

2.6 Vector Memory Transfers

- A full vector register transfer is exactly 512 bits (64 bytes).
- "V_LOAD" transfers one complete 512-bit vector register.
- "V_STORE" transfers one complete 512-bit vector register.
- Memory addresses are byte-addressed.
- Alignment and fault behavior MUST be consistent across hardware and emulator.

2.7 Tensor and DMA Register Files

Tensor registers "T0"–"T31" contain unsigned 64-bit pointers to Tensor descriptors. DMA registers "D0"–"D31" contain unsigned 64-bit pointers to DMA descriptors.

Neither register file contains tensor payload data or DMA payload data directly.

Descriptor structures, offsets, magic values, alignment, and field encodings are defined in "N200_TENSOR_DMA_DESCRIPTOR_SPEC.md".

3. Canonical 32-Bit Instruction Encoding

All instructions use a fixed 32-bit word with a 10-bit universal header "[31:22]" and a 22-bit payload.

3.1 Format R — Compute

31      28 27      22 21      17 16      12 11       7 6         0
+----------+----------+----------+----------+----------+-----------+
|  Domain  |  Opcode  |   dst    |   src0   |   src1   |   flags   |
|  (4-bit) |  (6-bit) |  (5-bit) |  (5-bit) |  (5-bit) |  (7-bit)  |
+----------+----------+----------+----------+----------+-----------+

3.2 Format M — Memory / DMA

31      28 27      22 21      17 16      12 11                    0
+----------+----------+----------+----------+----------------------+
|  Domain  |  Opcode  |   reg    |   base   |         imm          |
|  (4-bit) |  (6-bit) |  (5-bit) |  (5-bit) |       (12-bit)       |
+----------+----------+----------+----------+----------------------+

3.3 Format S — Control / Synchronization

31      28 27      22 21      17 16      12 11                    0
+----------+----------+----------+----------+----------------------+
|  Domain  |  Opcode  |  scope   |   cond   |      imm / offset    |
|  (4-bit) |  (6-bit) |  (5-bit) |  (5-bit) |       (12-bit)       |
+----------+----------+----------+----------+----------------------+

3.4 Field Definitions

- "Domain [31:28]": architectural execution domain.
- "Opcode [27:22]": operation within the domain.
- "dst / reg / scope [21:17]": destination register, descriptor register, or synchronization scope.
- "src0 / base / cond [16:12]": source operand, base register, or condition register.
- "src1 [11:7]": second source operand in Format R.
- "flags [6:0]": instruction-specific modifiers.
- "imm [11:0]": immediate value or address offset.

3.5 Immediate Semantics

- Format M offsets are unsigned 12-bit byte offsets unless an instruction explicitly defines another interpretation.
- Format S branch offsets are signed 12-bit values scaled by four bytes.
- Unassigned field combinations MUST be rejected unless explicitly permitted by the instruction definition.
- Reserved bits MUST be encoded as zero.
- Format M local-address calculations MUST use 64-bit addition after zero-extending the 32-bit scalar base value. Overflow MUST be detected rather than silently wrapped.

4. Domains and Data Types

4.1 Architectural Domains

Value| Identifier| Execution Unit| Allocated Opcode Range
"0x0"| "DOMAIN_SCALAR"| Scalar Control ALU| "0x00"–"0x0F"
"0x1"| "DOMAIN_VECTOR"| 512-bit Variable-Lane SIMD Unit| "0x10"–"0x1F"
"0x2"| "DOMAIN_TENSOR"| Tensor / Systolic Subsystem| "0x20"–"0x2F"
"0x3"| "DOMAIN_DMA"| DMA Engine| "0x30"–"0x37"
"0x4"| "DOMAIN_SYNC"| Synchronization Controller| "0x38"–"0x3F"
"0x5"–"0xE"| Reserved| Future N300 extensions| None
"0xF"| Reserved| No N200 allocation| None

Unassigned opcodes within allocated domains are illegal.

4.2 Numeric Data Types

Bits "[2:0]"| Enum| Description| Accumulator
"000"| "DTYPE_INT8"| Signed 8-bit integer| INT32
"001"| "DTYPE_INT16"| Signed 16-bit integer| INT32
"010"| "DTYPE_FP8"| FP8, subtype separately selected| FP32
"011"| "DTYPE_FP16"| IEEE 754 half precision| FP32
"100"| "DTYPE_FP32"| IEEE 754 single precision| FP32
"101"–"111"| Reserved| Illegal| None

For Tensor descriptors, the "dtype" byte uses bits "[2:0]" for this DType encoding and bit "[3]" for FP8 subtype:

- "0": E4M3FN.
- "1": E5M2.
- Bits "[7:4]" are reserved and MUST be zero.
- For non-FP8 types, bit "[3]" MUST be zero.

The same FP8 subtype identity applies when an instruction explicitly carries a DType and FP8 subtype in its flags.

4.3 Rounding and Modifier Rules

- "flags[2:0]" encode DType where the instruction uses DType flags.
- "flags[3]" selects FP8 subtype only for instructions that explicitly define FP8 subtype handling.
- "flags[6:4]" are instruction-specific.
- Unsupported or unallocated modifier combinations MUST be rejected.
- No implementation may silently substitute a different numeric format or activation function.

This specification identifies the FP8 encodings and accumulator classes. Bit-exact FP8 arithmetic, NaN handling, saturation, subnormal handling, and rounding behavior remain implementation-closure requirements and MUST NOT be claimed conformant until separately specified and tested.

5. Normative Instruction Set

Instruction definition does not constitute proof of implementation.

5.1 Scalar Domain

Mnemonic| Opcode| Format| Syntax| Semantics
"SC_NOP"| "0x00"| R| "SC_NOP"| Advances PC by 4 bytes without architectural state change.
"SC_ADD"| "0x01"| R| "SC_ADD dst, src0, src1"| "S[dst] = S[src0] + S[src1]", 32-bit modular arithmetic.
"SC_SUB"| "0x02"| R| "SC_SUB dst, src0, src1"| "S[dst] = S[src0] - S[src1]", 32-bit modular arithmetic.
"SC_BRANCH"| "0x03"| S| "SC_BRANCH cond, imm"| If "S[cond] != 0", "PC = PC + sign_ext(imm << 2)".

5.2 Vector Domain

Mnemonic| Opcode| Format| Syntax| Semantics
"V_LOAD"| "0x10"| M| "V_LOAD dst, base, imm"| Loads 512 bits from "S[base] + imm" into "V[dst]".
"V_STORE"| "0x11"| M| "V_STORE src, base, imm"| Stores 512 bits from "V[src]" to "S[base] + imm".
"V_ADD"| "0x12"| R| "V_ADD dst, src0, src1, flags"| Lane-wise addition using selected DType and active vector length.
"V_MUL"| "0x13"| R| "V_MUL dst, src0, src1, flags"| Lane-wise multiplication using selected DType and active vector length.
"V_MAC"| "0x14"| R| "V_MAC dst, src0, src1, flags"| Lane-wise multiply-accumulate using the defined accumulator class.
"V_REDUCE"| "0x15"| R| "V_REDUCE dst, src0, flags"| Horizontal sum across active lanes, writing the result into lane 0 of "V[dst]".

Vector lane capacity is "512 / element_width". Active lanes are limited by both VLEN and the selected element width.

Integer ADD and MUL use modular arithmetic at the element width. Integer MAC uses the defined 32-bit accumulator class. Exact floating-point arithmetic and rounding behavior require bit-exact conformance tests.

Masked-off lanes MUST preserve previous destination values.

5.3 Tensor Domain

Mnemonic| Opcode| Format| Syntax| Semantics
"T_LOAD"| "0x20"| M| "T_LOAD dst, base, imm"| Loads a 64-bit Tensor descriptor pointer from memory at "S[base] + imm" into "T[dst]".
"T_STORE"| "0x21"| M| "T_STORE src, base, imm"| Stores the 64-bit Tensor descriptor pointer in "T[src]" to memory at "S[base] + imm".
"T_MATMUL"| "0x22"| R| "T_MATMUL dst, src0, src1, flags"| Executes descriptor-defined matrix multiplication.
"T_CONV"| "0x23"| R| "T_CONV dst, src0, src1, flags"| Executes descriptor-defined two-dimensional convolution.
"T_ACT"| "0x24"| R| "T_ACT dst, src0, flags"| Applies the activation selected by instruction flags to the source descriptor's tensor data.

5.3.1 Tensor Descriptor Register Semantics

- Each "T" register contains an unsigned 64-bit pointer to a 64-byte Tensor descriptor.
- A descriptor pointer MUST be 64-byte aligned.
- The descriptor is separate from the tensor payload.
- Tensor payload addresses are obtained from the descriptor's "data_addr" field.
- "T_LOAD" and "T_STORE" transfer descriptor references only; they do not load or store tensor payloads.
- Descriptor magic, version, alignment, reserved fields, dimensions, strides, DType, and operation parameters MUST be validated before execution.
- Invalid descriptors MUST NOT be executed.

5.3.2 T_MATMUL

Register interpretation:

- "T[dst]": output matrix C.
- "T[src0]": input matrix A.
- "T[src1]": input matrix B.

The operation is "C = A × B".

All descriptors MUST specify rank 2 and ROW_MAJOR layout.

Dimensions:

- A: "[M, K]"
- B: "[K, N]"
- C: "[M, N]"

Required equalities:

- "A.dim1 = B.dim0"
- "C.dim0 = A.dim0"
- "C.dim1 = B.dim1"

Strides are byte strides. The final element stride MUST equal the element width in bytes. Row strides MUST be sufficient to contain the corresponding row.

"param0" and "param1" MUST be zero for matrix multiplication.

Instruction flags "[2:0]" identify the operation DType. For FP8, flag bit "[3]" identifies the subtype. These values MUST match the participating descriptors. Bits "[6:4]" MUST be zero for "T_MATMUL".

5.3.3 T_CONV

Register interpretation:

- "T[dst]": output tensor.
- "T[src0]": input tensor.
- "T[src1]": filter tensor.

Layouts:

- Input: NHWC "[N, H, W, Cin]".
- Filter: HWIO "[Kh, Kw, Cin, Cout]".
- Output: NHWC "[N, Hout, Wout, Cout]".

Input channels MUST equal filter input channels. Output channels MUST equal filter output channels. Batch dimension MUST be preserved.

Descriptor "param0" packs:

- "[7:0]": "stride_h"
- "[15:8]": "stride_w"
- "[23:16]": "dilation_h"
- "[31:24]": "dilation_w"

Descriptor "param1" packs:

- "[7:0]": "pad_top"
- "[15:8]": "pad_bottom"
- "[23:16]": "pad_left"
- "[31:24]": "pad_right"

Stride and dilation values MUST be in the range 1–255. Padding values MUST be in the range 0–255.

Output dimensions MUST match:

"Hout = floor((H + pad_top + pad_bottom - dilation_h × (Kh - 1) - 1) / stride_h) + 1"

"Wout = floor((W + pad_left + pad_right - dilation_w × (Kw - 1) - 1) / stride_w) + 1"

Non-positive or inconsistent output dimensions MUST be rejected.

Instruction flags "[2:0]" identify the operation DType. For FP8, flag bit "[3]" identifies the subtype. These values MUST match the participating descriptors. Bits "[6:4]" MUST be zero for "T_CONV".

5.3.4 T_ACT

- "T[dst]": output tensor.
- "T[src0]": input tensor.
- "src1" MUST be zero.
- Input and output dimensions MUST match.

Flags:

- "[2:0]": DType.
- "[3]": FP8 subtype.
- "[6:4]": activation.

Bits "[6:4]"| Activation
"000"| Identity
"001"| ReLU
"010"| ReLU6
Other| Reserved and illegal

ReLU is "max(x, 0)". ReLU6 is "min(max(x, 0), 6)".

The DType and FP8 subtype MUST match the input and output descriptor data types.

5.3.5 Tensor Completion

Tensor operations MUST validate all required descriptors before modifying output data.

Tensor operations MUST complete their architectural effects before retiring. A retired Tensor operation has completed its specified output writes or raised an architectural execution fault.

A "SYNC" instruction remains a pipeline ordering fence for covered operations that may still be in flight in an implementation. It does not convert a synchronous Tensor instruction into an asynchronous operation.

5.4 DMA Domain

Mnemonic| Opcode| Format| Syntax| Semantics
"DMA_LOAD"| "0x30"| M| "DMA_LOAD reg, base, imm"| Initiates HOST transfer from remote memory to local memory.
"DMA_STORE"| "0x31"| M| "DMA_STORE reg, base, imm"| Initiates HOST transfer from local memory to remote memory.
"DMA_WAIT"| "0x32"| M| "DMA_WAIT reg, 0, 0"| Waits for the selected DMA descriptor to reach COMPLETE or ERROR.
"DMA_SEND"| "0x33"| M| "DMA_SEND reg, base, imm"| Initiates NoC transfer from local memory to remote memory.
"DMA_RECV"| "0x34"| M| "DMA_RECV reg, base, imm"| Initiates NoC transfer from remote memory to local memory.

5.4.1 DMA Descriptor Register Semantics

- Each "D" register contains an unsigned 64-bit pointer to a 64-byte DMA descriptor.
- A DMA descriptor pointer MUST be 64-byte aligned.
- DMA descriptors use the binary layout defined in "N200_TENSOR_DMA_DESCRIPTOR_SPEC.md".
- Descriptor magic, version, alignment, transport, flags, lengths, strides, endpoint, status, error fields, and reserved fields MUST be validated.
- A descriptor MUST NOT be modified by software while its transfer is active.

5.4.2 DMA Transport

- "DMA_LOAD" and "DMA_STORE" require descriptor transport "HOST" ("0x00").
- "DMA_SEND" and "DMA_RECV" require descriptor transport "NOC" ("0x01").
- A transport/opcode mismatch MUST be rejected.
- For HOST transport, "remote_endpoint" MUST be zero.
- For NOC transport, "remote_endpoint" MUST identify a valid endpoint.

5.4.3 DMA Address and Transfer Semantics

The local address is:

"local_addr = zero_extend_64(S[base]) + imm"

The addition MUST be performed without 32-bit wraparound. Address overflow MUST be rejected.

The remote address is obtained from the descriptor's 64-bit "remote_addr".

- "DMA_LOAD": remote source, local destination.
- "DMA_STORE": local source, remote destination.
- "DMA_SEND": local source, NoC remote destination.
- "DMA_RECV": NoC remote source, local destination.

"byte_count" MUST equal "row_bytes × row_count". Both row fields MUST be greater than zero. For a single-row transfer, both stride fields MUST be zero. For a multi-row transfer, both stride fields MUST be at least "row_bytes".

Address calculations for all rows MUST be checked for overflow.

5.4.4 DMA Completion
Completion status values:
Value| Meaning "0x00000000"| IDLE "0x00000001"| IN_PROGRESS "0x00000002"| COMPLETE "0x00000003"| ERROR
Error codes:
Value| Meaning "0x00000000"| No error "0x00000001"| Invalid descriptor "0x00000002"| Address overflow "0x00000003"| Alignment error "0x00000004"| Invalid endpoint "0x00000005"| Memory or bus error "0x00000006"| Transfer timeout
Software MUST initialize completion status to IDLE and error code to zero before launching a transfer.

Hardware MUST set IN_PROGRESS after accepting a transfer and MUST report COMPLETE or ERROR when the transfer reaches a terminal state. The error code MUST be written before or together with the transition to ERROR.
A transfer MUST NOT be reported COMPLETE before its writes are visible in the destination memory domain defined by the implementation.
5.4.5 DMA_WAIT

"DMA_WAIT" selects its descriptor using "D[reg]".
"base" MUST equal zero.
"imm" MUST equal zero.
It waits until completion status is COMPLETE or ERROR.
It returns only after a terminal status is observed.
ERROR completion MUST be reported as a DMA execution fault.
The encoding restriction applies to the complete Format M payload, not merely to the base field.
5.5 Synchronization Domain
Mnemonic| Opcode| Format| Syntax| Semantics "SYNC"| "0x38"| S| "SYNC"| Pipeline fence for covered active Vector and Tensor operations. "BARRIER"| "0x39"| S| "BARRIER scope"| Synchronization barrier using the encoded tile-group scope. "SYNC_DMA"| "0x3A"| S| "SYNC_DMA"| Architectural visibility fence for covered completed DMA writes.
5.5.1 SYNC

"SYNC" waits until all previously issued Vector and Tensor operations covered by its architectural scope have retired or faulted.
"SYNC" does not replace "DMA_WAIT" and does not by itself establish DMA destination-memory visibility.
5.5.2 SYNC_DMA
"SYNC_DMA" establishes the architectural visibility fence for completed DMA writes within its defined visibility scope.
A transfer acceptance event is not a completion event. Implementations MUST NOT expose a DMA transfer as complete before the required destination visibility is established.
5.5.3 BARRIER
"BARRIER" synchronizes the participating tile group identified by its scope field.

Encoding:
"scope[4:0]" identifies a configured tile-group ID in the range 0–31.
"cond[4:0]" MUST be zero.
"imm[11:0]" MUST be zero.
Any nonzero "cond" or "imm" value MUST raise "illegal_instr".
Tile-group configuration:
The platform MUST define the tile-group configuration before BARRIER execution.
Each configured group ID MUST identify at least one participating tile.
Group IDs range from 0 through 31. This range does not imply that all IDs are configured.
A scope referring to an unconfigured group MUST raise "illegal_instr".
Tile-group membership MUST remain stable while a barrier operation for that group is pending.
The same tile-group configuration MUST be used by compiler target validation, emulator execution, and RTL execution.

Synchronization behavior:
Every participating tile MUST reach the matching BARRIER before the group barrier is released.
A tile MUST NOT pass the barrier until all participating tiles in that configured group have reached the same barrier instance.

- Barrier completion MUST release all participating tiles consistently.
- Implementations MUST prevent mismatched group membership or configuration changes from causing premature barrier release.

Validation:

- The compiler MUST validate the scope against the target platform's configured tile groups.
- The emulator MUST reject scopes that do not identify a configured group.
- The RTL MUST reject scopes that do not identify a configured group.
- Compiler, emulator, and RTL MUST agree on group membership and barrier behavior.
- Invalid scope encodings or unconfigured group IDs MUST be rejected as "illegal_instr".

6. Illegal Instructions and Architectural Faults

7. A reserved domain MUST raise "illegal_instr".

8. An unassigned opcode MUST raise "illegal_instr".

9. A reserved DType MUST raise "illegal_instr".

10. Unsupported instruction modifiers MUST raise "illegal_instr".

11. Invalid register specifiers MUST raise "illegal_instr".

12. Invalid VLEN or lane configurations MUST raise an illegal-operation exception.

13. Invalid Tensor or DMA descriptors MUST NOT be executed.

14. A descriptor validation failure MUST NOT silently start a partial Tensor operation or DMA transfer.

15. A DMA execution error MUST be reported through the descriptor status/error contract and the architectural fault mechanism.

16. Hardware, emulator, and compiler legality checks MUST agree.

17. A BARRIER instruction with nonzero "cond" or "imm" fields MUST raise "illegal_instr".

18. A BARRIER instruction referencing an unconfigured tile-group ID MUST raise "illegal_instr".

19. A BARRIER instruction MUST NOT execute using an undefined or changing tile-group configuration.

The exact exception delivery mechanism is implementation-specific. Architectural fault classification MUST remain consistent.

Domain "0xF" remains reserved; this specification does not define Trap or Debug opcodes.

7. Reset and Architectural State

- Scalar, vector, Tensor, DMA, mask, and VLEN reset values MUST be explicitly documented by the implementation.
- Unless an instruction or implementation contract defines a reset value, software MUST treat register contents after reset as undefined.
- Implementations MUST NOT assume zero-initialized vector registers.
- Architectural reset behavior MUST be consistent across hardware and emulator tests.
- DMA descriptor status initialization is a software responsibility before transfer launch.

8. Conformance Requirements

A conformant N200 ISA implementation MUST demonstrate:

1. Correct decoding of the fixed 32-bit instruction format.
2. Correct domain and opcode legality.
3. Correct scalar register behavior.
4. Exactly 32 architectural vector registers of 512 bits each.
5. Correct variable-lane vector interpretation.
6. Correct mask and tail preservation.
7. Correct VLEN limits.
8. Correct little-endian lane packing.
9. Correct source-before-destination writeback.
10. Correct arithmetic and fault behavior for each claimed instruction.
11. Compiler, emulator, and RTL agreement.
12. Exact Tensor and DMA descriptor layout and validation.
13. Correct Tensor pointer loading and storing.
14. Correct Tensor dimension, layout, stride, and parameter validation.
15. Correct matrix multiplication and convolution behavior for claimed supported formats.
16. Correct DMA transport selection, addressing, row handling, completion, and error reporting.
17. Correct DMA_WAIT and SYNC_DMA visibility behavior.
18. Applicable architectural tests for every instruction claimed as implemented.
19. Correct BARRIER scope validation against configured tile groups.
20. Correct tile-group membership enforcement and barrier release behavior.
21. Consistent BARRIER configuration and execution semantics across compiler, emulator, and RTL.

A decoder-only test does not establish Tensor or DMA execution conformance.

A simulation-only DMA state machine does not establish real memory-transfer conformance.

A runtime implementing a narrower vector width MUST NOT be declared 512-bit ISA conformant.

9. Versioning and Compatibility

- This document remains N200 ISA "v2.0.0".
- This update does not create an ISA v2.1 release.
- No domain, opcode assignment, instruction width, or instruction format is added or changed by this document.
- The Tensor and DMA descriptor structures are version 1 and exactly 64 bytes.
- Incompatible descriptor structure changes require a new descriptor version and an explicit compatibility decision within the N200 v2.0.0 closure process.
- N300 extensions remain outside the N200 domain allocation.
- Any future incompatible ISA encoding or architectural register change requires a separately approved architecture revision.

10. Implementation Status and Required Validation

This document defines the architectural contract. It does not certify that all specified behavior is implemented.

The following areas require independent implementation evidence:

- 512-bit vector storage and register access.
- Variable-lane SIMD execution.
- Vector mask and tail behavior.
- Full-width vector load/store.
- Bit-exact numeric conversion and arithmetic.
- FP8 E4M3FN and E5M2 arithmetic behavior.
- Tensor descriptor pointer handling and validation.
- Tensor matrix multiplication and convolution execution.
- Tensor activation behavior.
- DMA descriptor pointer handling and validation.
- DMA HOST and NoC transfers.
- DMA completion, error reporting, and memory visibility.
- VLEN and mask control mechanisms.
- Synchronization behavior.
- Compiler, emulator, RTL, and runtime agreement.
- BARRIER tile-group configuration and membership validation.
- BARRIER synchronization, release, and invalid-scope fault behavior.
- Compiler, emulator, and RTL agreement for configured tile groups.

Implementation status MUST be reported separately from specification status. No instruction or subsystem may be labeled conformant solely because its opcode or architectural behavior appears in this document.

11. Normative Change Record

Version 2.0.0 — Architectural Closure Update

- Preserved N200 ISA v2.0.0.
- Preserved all existing domain and opcode assignments.
- Clarified Tensor registers as 64-bit descriptor pointers.
- Clarified DMA registers as 64-bit descriptor pointers.
- Incorporated the 64-byte Tensor and DMA descriptor contract.
- Defined "T_LOAD" and "T_STORE" as descriptor-reference operations.
- Defined Tensor descriptor relationships for MATMUL, CONV, and ACT.
- Defined Tensor layouts, dimensions, strides, and operation parameters.
- Defined FP8 subtype selection in descriptor encoding.
- Defined DMA HOST and NOC transport relationships.
- Defined DMA address calculation, transfer dimensions, completion, and error reporting.
- Defined the complete "DMA_WAIT" Format M encoding restriction.
- Distinguished Tensor retirement from DMA completion and visibility.
- Clarified "SYNC" and "SYNC_DMA".
- Reserved domain "0xF"; no Trap or Debug opcode is allocated.
- Separated normative architecture from implementation conformance.
- Identified remaining bit-exact numeric and implementation validation requirements.
- Defined BARRIER scope as a configured tile-group identifier (0–31).
- Defined BARRIER reserved-field restrictions for cond and imm.
- Defined tile-group configuration, membership stability, and synchronization behavior.
- Required consistent BARRIER validation across compiler, emulator, and RTL.

End of N200 ISA Specification


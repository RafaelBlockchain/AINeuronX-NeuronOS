AINeuronX N200 Tensor and DMA Descriptor Specification

- Document ID: "N200-TD-DMA-001"
- Architecture: N200 ISA v2.0.0 (HISTORICAL)
- Specification Status: HISTORICAL ARCHITECTURAL CONTRACT — NOT CURRENT NORMATIVE AUTHORITY
- Document Authority: Historical descriptor contract associated exclusively with N200 ISA v2.0.0
- Implementation Status: PENDING
- Tensor Descriptor Size: 64 bytes
- DMA Descriptor Size: 64 bytes
- Descriptor Alignment: 64 bytes
- Descriptor Pointer Width: 64 bits
- Byte Ordering: Little-endian
- Instruction Policy: Existing N200 opcodes only

---

HISTORICAL ARCHIVE NOTICE — N200 ISA v2.0.0

Document status: HISTORICAL — PRESERVED FOR TRACEABILITY; NOT CURRENT NORMATIVE AUTHORITY.

This document defines the Tensor and DMA descriptor contract associated with N200 ISA v2.0.0. It is retained as an architectural record of that ISA generation and its descriptor layouts, field offsets, encodings, validation rules, lifecycle requirements, and instruction relationships.

The N200 architecture is undergoing an authorized architectural and ISA redesign. The current N200 architectural authority is the document hierarchy established by "N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md", with technical requirements governed by "N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md" and detailed architecture governed by "N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md".

This v2.0.0 descriptor specification does not define or constrain the descriptor architecture for the proposed N200 ISA v3.0.0. Tensor, DMA, descriptor formats, memory movement, execution semantics, and their software contracts may be reviewed, redesigned, and replaced to satisfy the current 512-bit AI-NATIVE architecture requirements. Any future descriptor contract must be specified and approved through the active N200 document hierarchy before being treated as normative.

All layouts, offsets, field encodings, opcode associations, and conformance statements below are preserved as historical v2.0.0 content. They must not be interpreted as proof of current N200 v3.0.0 compatibility or implementation conformance.

No historical content is deleted or silently migrated by this notice.

---

1. Purpose

This document defines the binary descriptor structures used by the AINeuronX N200 Tensor and DMA architectural subsystems.

The specification establishes:

- 64-bit descriptor references.
- 64-byte Tensor descriptors.
- 64-byte DMA descriptors.
- Exact field offsets and widths.
- Descriptor alignment.
- Data type representation.
- Tensor layouts and dimensions.
- Matrix multiplication parameters.
- Convolution parameters.
- DMA transfer parameters.
- Completion and error reporting.
- Descriptor validation requirements.
- Instruction-to-descriptor relationships.

This document does not introduce new instructions or change existing opcode assignments.

2. Global Descriptor Rules

2.1 Descriptor size

Every Tensor and DMA descriptor is exactly 64 bytes.

2.2 Descriptor alignment

Every descriptor MUST begin at a 64-byte-aligned memory address.

A descriptor pointer that is not 64-byte aligned MUST be rejected.

2.3 Byte ordering

All multi-byte descriptor fields use little-endian byte ordering.

2.4 Descriptor pointer

Tensor and DMA descriptor references are unsigned 64-bit memory addresses.

- "T0"–"T31" contain Tensor descriptor addresses.
- "D0"–"D31" contain DMA descriptor addresses.

The descriptor pointer is not the tensor payload address or the DMA transfer address.

2.5 Memory validation

Before executing an operation, the implementation MUST validate:

- Descriptor pointer alignment.
- Descriptor memory accessibility.
- Descriptor magic.
- Descriptor version.
- Reserved fields.
- Dimensions and lengths.
- Address arithmetic overflow.
- Operation-specific parameters.

Invalid descriptors MUST NOT be executed.

---

3. Tensor Descriptor

3.1 Tensor descriptor identity

The Tensor descriptor magic is the four-byte ASCII sequence:

"N2TD"

Its little-endian 32-bit value is:

"0x4454324E"

Descriptor version:

"0x01"

3.2 Tensor descriptor binary layout

Total size: 64 bytes.

Offset| Size| Field| Description
"0x00"| 4| magic| "0x4454324E"
"0x04"| 1| version| Descriptor version "1"
"0x05"| 1| dtype| Numeric type and FP8 subtype
"0x06"| 1| rank| Number of dimensions
"0x07"| 1| layout| Tensor memory layout
"0x08"| 8| data_addr| 64-bit tensor payload address
"0x10"| 4| dim0| Dimension 0
"0x14"| 4| dim1| Dimension 1
"0x18"| 4| dim2| Dimension 2
"0x1C"| 4| dim3| Dimension 3
"0x20"| 4| stride0| Byte stride 0
"0x24"| 4| stride1| Byte stride 1
"0x28"| 4| stride2| Byte stride 2
"0x2C"| 4| stride3| Byte stride 3
"0x30"| 1| accum_dtype| Accumulator type
"0x31"| 1| flags| Reserved
"0x32"| 2| reserved0| Must be zero
"0x34"| 4| param0| Operation-specific parameters
"0x38"| 4| param1| Operation-specific parameters
"0x3C"| 4| reserved1| Must be zero

3.3 Tensor data type encoding

The "dtype" field is eight bits.

Bits| Meaning
"[2:0]"| N200 DType
"[3]"| FP8 subtype
"[7:4]"| Reserved, zero

DType values:

Value| Type
"000"| INT8
"001"| INT16
"010"| FP8
"011"| FP16
"100"| FP32
"101"–"111"| Reserved

FP8 subtype:

- "0": E4M3FN.
- "1": E5M2.

For non-FP8 types, bit 3 MUST be zero.

3.4 Accumulator type

The "accum_dtype" field uses:

Value| Accumulator
"0x00"| Not applicable
"0x01"| Signed INT32
"0x02"| FP32
Other| Reserved

For integer INT8 and INT16 tensor arithmetic, accumulation uses INT32.

For FP8, FP16, and FP32 tensor arithmetic, accumulation uses FP32.

The accumulator type MUST be compatible with the operation and input data type.

3.5 Tensor layouts

Value| Layout| Usage
"0x00"| ROW_MAJOR| Two-dimensional matrices
"0x01"| NHWC| Convolution input and output
"0x02"| HWIO| Convolution filters
Other| Reserved| Illegal

3.6 Dimension and stride rules

Dimensions are unsigned 32-bit element counts.

Strides are unsigned 32-bit byte counts.

For every active dimension:

- Dimension MUST be greater than zero.
- Stride MUST be greater than zero.
- Stride MUST be compatible with the element width.
- Address calculations MUST NOT overflow 64 bits.

Unused dimensions and strides MUST be zero.

Tensor payload addresses MUST be aligned to their element width.

3.7 Tensor descriptor flags

The "flags" byte is reserved in version 1.

It MUST be zero.

"reserved0" and "reserved1" MUST also be zero.

3.8 Tensor operation parameters

For matrix multiplication, "param0" and "param1" MUST be zero.

For convolution, these fields have the meanings defined in Section 5.

For other operations, they MUST be zero unless explicitly specified.

---

4. Tensor Register and Instruction Contract

4.1 Tensor register model

Each T register contains a 64-bit pointer to a Tensor descriptor.

The Tensor payload is stored separately in memory at the descriptor's "data_addr".

The T register does not contain the matrix payload itself.

4.2 T_LOAD

Opcode: "0x20"

Format: M

Syntax:

"T_LOAD reg, base, imm"

Semantics:

1. Calculate the memory address "S[base] + imm".
2. Read an unsigned 64-bit little-endian pointer from that address.
3. Validate the pointer's 64-byte alignment.
4. Store the pointer in "T[reg]".

The descriptor contents are validated before any operation uses them.

The pointer load MUST NOT be interpreted as a tensor payload load.

4.3 T_STORE

Opcode: "0x21"

Format: M

Syntax:

"T_STORE reg, base, imm"

Semantics:

1. Calculate the memory address "S[base] + imm".
2. Write the 64-bit descriptor pointer from "T[reg]" to that address.
3. Use little-endian ordering.

T_STORE is a descriptor-reference store. It is not a tensor payload store.

4.4 T_MATMUL

Opcode: "0x22"

Format: R

Syntax:

"T_MATMUL dst, src0, src1, flags"

Register interpretation:

- "T[dst]": output matrix C.
- "T[src0]": input matrix A.
- "T[src1]": input matrix B.

The operation is:

"C = A × B"

The output is written to the memory region referenced by the output descriptor.

The operation MUST validate all three descriptors before execution.

4.5 T_CONV

Opcode: "0x23"

Format: R

Syntax:

"T_CONV dst, src0, src1, flags"

Register interpretation:

- "T[dst]": output tensor.
- "T[src0]": input tensor.
- "T[src1]": filter tensor.

The operation performs the descriptor-defined two-dimensional convolution.

The operation MUST validate all descriptors and convolution parameters before execution.

4.6 T_ACT

Opcode: "0x24"

Format: R

Syntax:

"T_ACT dst, src0, flags"

Register interpretation:

- "T[dst]": output tensor.
- "T[src0]": input tensor.
- "src1" MUST be zero.

The operation applies the activation selected by the instruction flags.

Input and output dimensions MUST match.

4.7 Tensor execution behavior

Tensor operations use descriptor-referenced memory.

The implementation MUST NOT infer dimensions, layouts, strides, or data types from physical array dimensions.

The 8×8 systolic organization is the execution structure, not an implicit tensor shape restriction.

Tensor operations MUST complete their architectural effects before retiring unless an explicitly documented execution mechanism defines otherwise.

---

5. Matrix Multiplication and Convolution Contracts

5.1 Matrix multiplication

All three descriptors MUST have:

- "rank = 2".
- "layout = ROW_MAJOR".
- Compatible data types.
- Valid accumulator types.

The matrix dimensions are:

- A: "[M, K]"
- B: "[K, N]"
- C: "[M, N]"

The following equality MUST hold:

"A.dim1 = B.dim0"

"C.dim0 = A.dim0"

"C.dim1 = B.dim1"

Strides are byte strides.

The final element stride MUST equal the element width in bytes.

Row strides MUST be large enough to contain the corresponding row.

The operation MUST reject dimension or stride mismatches.

5.2 Convolution layouts

Convolution uses:

- Input: NHWC.
- Filter: HWIO.
- Output: NHWC.

The dimensions are:

Input:

"[N, H, W, Cin]"

Filter:

"[Kh, Kw, Cin, Cout]"

Output:

"[N, Hout, Wout, Cout]"

The following MUST hold:

- Input channels equal filter input channels.
- Output channels equal filter output channels.
- Batch dimension is preserved.
- Output dimensions match the convolution formula.

5.3 Convolution parameter packing

"param0":

Bits| Field
"[7:0]"| stride_h
"[15:8]"| stride_w
"[23:16]"| dilation_h
"[31:24]"| dilation_w

"param1":

Bits| Field
"[7:0]"| pad_top
"[15:8]"| pad_bottom
"[23:16]"| pad_left
"[31:24]"| pad_right

Stride and dilation values MUST be in the range 1–255.

Padding values MUST be in the range 0–255.

Output height:

"Hout = floor((H + pad_top + pad_bottom - dilation_h × (Kh - 1) - 1) / stride_h) + 1"

Output width:

"Wout = floor((W + pad_left + pad_right - dilation_w × (Kw - 1) - 1) / stride_w) + 1"

Invalid or non-positive output dimensions MUST be rejected.

5.4 Tensor activation encoding

For "T_ACT":

- "flags[2:0]": DType.
- "flags[3]": FP8 subtype selector.
- "flags[6:4]": activation.

Bits "[6:4]"| Activation
"000"| Identity
"001"| ReLU
"010"| ReLU6
Other| Reserved

The instruction's DType and FP8 subtype MUST match the descriptor data types.

ReLU:

"max(x, 0)"

ReLU6:

"min(max(x, 0), 6)"

Unsupported activation encodings MUST be rejected.


---

"0x20"| 4| local_stride| Local row stride
"0x24"| 4| remote_endpoint| Remote NoC endpoint
"0x28"| 4| completion_status| Hardware completion status
"0x2C"| 4| error_code| Hardware error code
"0x30"| 4| transaction_id| Transaction identifier
"0x34"| 4| reserved0| Must be zero
"0x38"| 8| reserved1| Must be zero

6.3 DMA transport encoding

Value| Transport
"0x00"| HOST
"0x01"| NOC
Other| Reserved

HOST is used by DMA_LOAD and DMA_STORE.

NOC is used by DMA_SEND and DMA_RECV.

An opcode and descriptor transport mismatch MUST be rejected.

6.4 DMA flags

Only bit 0 is allocated:

- Bit 0: interrupt on completion.
- Bits 1–15: reserved and MUST be zero.

6.5 DMA transfer dimensions

"byte_count" MUST equal:

"row_bytes × row_count"

Both "row_bytes" and "row_count" MUST be greater than zero.

For a single-row transfer:

- "row_count = 1".
- Both stride fields MUST be zero.

For a multi-row transfer:

- Both stride fields MUST be at least "row_bytes".
- Address calculations MUST NOT overflow.

"byte_count" represents payload bytes, not the address span including row gaps.

6.6 DMA remote address

"remote_addr" identifies the remote transfer address.

For HOST transport, it identifies the external memory address.

For NOC transport, it identifies the remote memory address within the endpoint's address space.

"remote_endpoint" MUST identify a valid endpoint for NOC transport.

For HOST transport, "remote_endpoint" MUST be zero.

6.7 DMA local address

The local transfer address is supplied by the Format M instruction:

"local_addr = zero_extend_64(S[base]) + imm"

The addition MUST be performed without 32-bit wraparound.

Address overflow MUST be rejected.

For each row, local and remote addresses advance according to their respective stride fields.

6.8 Completion status

The "completion_status" field uses:

Value| Meaning
"0x00000000"| IDLE
"0x00000001"| IN_PROGRESS
"0x00000002"| COMPLETE
"0x00000003"| ERROR
Other| Reserved

Software MUST initialize the status to IDLE before launching a transfer.

Hardware updates the status.

The descriptor MUST NOT be modified by software while a transfer is active.

6.9 Error codes

Value| Meaning
"0x00000000"| No error
"0x00000001"| Invalid descriptor
"0x00000002"| Address overflow
"0x00000003"| Alignment error
"0x00000004"| Invalid endpoint
"0x00000005"| Memory or bus error
"0x00000006"| Transfer timeout
Other| Implementation-reserved

The error code MUST be written before or together with the transition to ERROR status.

6.10 Transaction identifier

"transaction_id" is software-provided metadata associated with the transfer.

Hardware MUST preserve it during completion reporting.

It MUST NOT be used as a substitute for descriptor identity or memory address validation.

---

7. DMA Register and Instruction Contract

7.1 DMA registers

Each "D0"–"D31" register contains a 64-bit pointer to a DMA descriptor.

7.2 DMA_LOAD

Opcode: "0x30"

Format: M

Semantics:

- Transport MUST be HOST.
- Remote memory is the source.
- Local memory is the destination.
- Local address comes from "S[base] + imm".
- Transfer size and row behavior come from the DMA descriptor.

7.3 DMA_STORE

Opcode: "0x31"

Format: M

Semantics:

- Transport MUST be HOST.
- Local memory is the source.
- Remote memory is the destination.
- Local address comes from "S[base] + imm".

7.4 DMA_WAIT

Opcode: "0x32"

Format: M

Semantics:

- Selects the descriptor using "D[reg]".
- Waits until completion_status becomes COMPLETE or ERROR.
- Returns only after terminal status is observed.
- Reports an ERROR completion as a DMA execution fault.

The base and immediate fields MUST be zero.

7.5 DMA_SEND

Opcode: "0x33"

Format: M

Semantics:

- Transport MUST be NOC.
- Local memory is the source.
- Remote endpoint and address identify the destination.
- The transfer parameters come from the descriptor.

7.6 DMA_RECV

Opcode: "0x34"

Format: M

Semantics:

- Transport MUST be NOC.
- Remote endpoint and address identify the source.
- Local memory is the destination.
- The transfer parameters come from the descriptor.

7.7 DMA completion visibility

A DMA transfer MUST NOT be reported complete before its writes are visible in the destination memory domain defined by the implementation.

"SYNC_DMA" MUST establish the architectural visibility fence for covered completed DMA writes.

A transfer acceptance event is not a completion event.

---

8. Descriptor Validation

8.1 Tensor validation

The implementation MUST validate:

1. 64-byte descriptor alignment.
2. Descriptor memory accessibility.
3. Tensor magic.
4. Descriptor version.
5. DType and FP8 subtype.
6. Rank and layout.
7. Data address alignment.
8. Dimension values.
9. Byte strides.
10. Accumulator type.
11. Reserved fields.
12. Operation-specific parameters.
13. Address arithmetic overflow.
14. Input/output compatibility.

8.2 DMA validation

The implementation MUST validate:

1. 64-byte descriptor alignment.
2. Descriptor memory accessibility.
3. DMA magic.
4. Descriptor version.
5. Transport and opcode compatibility.
6. Flags.
7. Remote address.
8. Transfer dimensions.
9. Strides.
10. NoC endpoint when applicable.
11. Completion initialization.
12. Error initialization.
13. Reserved fields.
14. Local and remote address overflow.

8.3 Invalid descriptor behavior

An invalid descriptor MUST NOT be executed.

The implementation MUST report an architectural execution fault.

A descriptor validation failure MUST NOT silently start a partial transfer or tensor operation.

---

9. Descriptor Lifecycle and Ownership

9.1 Tensor lifecycle

1. Software allocates a 64-byte-aligned descriptor.
2. Software initializes all fields.
3. Software stores the descriptor pointer in a T register using T_LOAD.
4. Software issues the tensor operation.
5. The implementation validates and reads the descriptor.
6. The operation executes using the referenced payload memory.
7. The operation completes before architectural retirement.
8. Software may reuse or modify the descriptor after completion.

Software MUST NOT modify a descriptor while it is being consumed by an active operation.

9.2 DMA lifecycle

1. Software allocates a 64-byte-aligned descriptor.
2. Software initializes transfer fields.
3. Software sets completion_status to IDLE.
4. Software sets error_code to zero.
5. Software loads the descriptor pointer into a D register.
6. Software issues the DMA instruction.
7. Hardware validates and accepts the transfer.
8. Hardware sets completion_status to IN_PROGRESS.
9. Hardware performs the transfer.
10. Hardware writes the final status and error code.
11. DMA_WAIT or another documented synchronization mechanism observes completion.
12. Software may reuse the descriptor after completion.

Software MUST NOT modify a DMA descriptor while its transfer is active.

---

10. Conformance Requirements

A conformant Tensor implementation MUST demonstrate:

- Exact 64-byte descriptor layout.
- 64-byte alignment enforcement.
- Correct magic and version validation.
- Correct descriptor pointer handling.
- Correct dimension and stride validation.
- Correct matrix multiplication shape validation.
- Correct convolution shape and parameter validation.
- Correct DType and accumulator handling.
- Correct activation selection.
- Correct output memory behavior.

A conformant DMA implementation MUST demonstrate:

- Exact 64-byte descriptor layout.
- 64-byte alignment enforcement.
- Correct HOST and NOC transport selection.
- Correct local and remote address calculation.
- Correct row and stride handling.
- Correct completion status.
- Correct error reporting.
- Correct DMA_WAIT behavior.
- Correct memory visibility.

A decoder-only test does not establish Tensor or DMA execution conformance.

A simulation-only DMA state machine does not establish real memory-transfer conformance.

---

11. Compatibility and Version Policy

This document is part of N200 ISA v2.0.0.

It does not introduce new domains, opcodes, or instruction formats.

Existing opcodes remain unchanged:

- "T_LOAD = 0x20"
- "T_STORE = 0x21"
- "T_MATMUL = 0x22"
- "T_CONV = 0x23"
- "T_ACT = 0x24"
- "DMA_LOAD = 0x30"
- "DMA_STORE = 0x31"
- "DMA_WAIT = 0x32"
- "DMA_SEND = 0x33"
- "DMA_RECV = 0x34"

The 64-byte descriptor version defined here is version 1.

Any incompatible descriptor structure change requires a new descriptor version and an explicit compatibility decision within the approved N200 v2.0.0 closure process.

End of N200 Tensor and DMA Descriptor Specification

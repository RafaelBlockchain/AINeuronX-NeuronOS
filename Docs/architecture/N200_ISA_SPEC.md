
# AINeuronX N200 Instruction Set Architecture (ISA) Specification

- **Document ID:** `N200-ISA-SPEC-001`
- **Architecture Version:** `v2.0.0`
- **Status:** `FROZEN` (Normative Architectural Baseline)
- **Target Silicon Node:** `55 nm CMOS (ICS55)` @ `75 MHz` nominal (`13.333 ns` clock period)
- **Instruction Width:** Fixed `32-bit` word (Little-Endian)
- **Vector Register Width:** `512-bit`
- **Vector Register Count:** `32` (`V0`–`V31`)
- **Supersedes:** `v1.0.0` and `N200-ISA-MATRIX-001` (Reconciliation Draft)

---

## 1. Architectural Overview & Governing Rules

1. **Proprietary Clean-Sheet ISA:** The AINeuronX N200 ISA is an independent, clean-sheet 32-bit instruction set designed for systolic tensor acceleration, SIMD vector processing, and deterministic DMA orchestration. It is not a derivative of RISC-V, ARM, or CUDA.

2. **Normative Authority:** This document is the canonical architectural specification. Any discrepancy between `compiler/isa_n200.py`, `emulator/core/isa.py`, `RTL/decoder/isa_decoder.sv`, the virtual runtime, and the instruction matrix shall be resolved in favor of this specification.

3. **Forward Compatibility:** Bits `[31:28]` values `0x5` through `0xE` are reserved for future N300 extensions. Decoding any reserved domain or unassigned opcode MUST raise an `illegal_instr` exception in hardware and a `DecodeError` in the emulator.

4. **Fixed Instruction Width:** Every N200 instruction is exactly 32 bits. Instruction addresses advance in four-byte units unless modified by a control-flow instruction.

5. **Register Model:** Register specifiers are five bits wide and address 32 entries per architectural register file.

6. **Vector Architecture:** The N200 vector register file consists of 32 registers, each exactly 512 bits (64 bytes). The 512-bit width is an architectural requirement, independent of the current implementation width of any runtime or emulator.

7. **Implementation Separation:** An instruction being specified by this document does not imply that it is already implemented in RTL, the emulator, or N200 Virtual Runtime. Implementation conformance MUST be verified independently.

8. **No Implicit Numeric Formats:** A 64-bit vector element capacity does not introduce FP64 or INT64 arithmetic. Only explicitly defined data types are valid for arithmetic instructions.

---

## 2. Architectural Register Model

Each processing tile (`AINeuronX_TILE_XY`) and global controller exposes partitioned, domain-specific register files indexed via five-bit register specifiers.

| Register File | Count | Width | Addressing | Architectural Role |
| :--- | :---: | :---: | :---: | :--- |
| Scalar (`S0`–`S31`) | 32 | 32-bit | 5-bit | Loop counters, base addresses, branch predicates |
| Vector (`V0`–`V31`) | 32 | 512-bit | 5-bit | Variable-lane SIMD operations and activations |
| Tensor (`T0`–`T31`) | 32 | Descriptor | 5-bit | Matrix tile descriptors and systolic buffers |
| DMA (`D0`–`D31`) | 32 | 64-bit | 5-bit | Transfer descriptors |
| Vector Mask (`M0`–`M7`) | 8 | 64-bit | 3-bit | Per-lane predication and masked vector operations |

### 2.1 Scalar Register File

- `S0` through `S31` are general-purpose 32-bit registers.
- No scalar register is architecturally reserved as a hardwired zero register.
- Scalar arithmetic uses 32-bit modular wrap-around unless an instruction explicitly defines another behavior.
- Register aliasing is permitted.
- Source operands MUST be read before the destination register is committed.

### 2.2 Vector Register File

The vector register file contains:

- 32 architectural registers: `V0`–`V31`.
- 512 bits per register.
- 64 bytes per register.
- A common physical register width for all supported vector element types.
- Variable lane interpretation based on the instruction's `DType`.

The number of lanes is determined by the element width:

| Element Width | Lane Capacity | Total Register Width |
| :---: | :---: | :---: |
| 64-bit | 8 | 512-bit |
| 32-bit | 16 | 512-bit |
| 16-bit | 32 | 512-bit |
| 8-bit | 64 | 512-bit |

The 64-bit row defines register packing capacity only. It does not authorize 64-bit integer or floating-point arithmetic unless a future ISA extension explicitly defines such a data type.

### 2.3 Vector Element Ordering

- Vector registers use little-endian element packing.
- Lane 0 occupies the least significant element bits.
- Subsequent lanes occupy progressively higher-order bit positions.
- Element interpretation is determined by the instruction's data type.
- Register storage remains 512 bits regardless of the active lane count.

### 2.4 Vector Length

The architectural vector length is represented by `VLEN`.

- `VLEN` is a seven-bit architectural value.
- Valid range: `0` through `64`.
- The active lane count MUST NOT exceed the capacity of the selected element type.
- An instruction attempting to operate beyond the valid lane capacity MUST raise an illegal-operation exception.
- The active vector length determines the number of lanes processed by vector operations.
- The reset value of `VLEN` is architecturally undefined.
- A scalar-control operation may modify `VLEN`; the precise encoding of a dedicated VLEN instruction must be defined by the corresponding ISA extension before use.

### 2.5 Vector Mask Registers

- Eight mask registers are defined: `M0`–`M7`.
- Each mask register contains 64 bits.
- Each mask bit corresponds to a vector lane.
- A mask bit set to `1` enables the corresponding lane.
- A mask bit set to `0` disables the corresponding lane.
- Masked-off destination lanes MUST preserve their previous values.
- Masked vector operations MUST NOT modify inactive lanes.

### 2.6 Vector Aliasing and Writeback

- Source and destination register aliasing is permitted.
- An instruction MUST obtain all source operands from the architectural pre-instruction state.
- Destination writeback MUST occur only after the required source values have been captured.
- The result MUST NOT depend on the order in which source operands are physically read.
- Masked-off destination elements MUST retain their previous values.

### 2.7 Tail Handling

- Operations MUST process only active lanes.
- Lanes beyond the active vector length MUST NOT be accessed as active elements.
- Tail processing MUST preserve inactive destination elements.
- Implementations MUST NOT perform architecturally visible out-of-range memory accesses for inactive lanes.

### 2.8 Vector Memory Transfers

- A full vector register transfer is exactly 512 bits (64 bytes).
- `V_LOAD` transfers one complete 512-bit vector register.
- `V_STORE` transfers one complete 512-bit vector register.
- Masked or partial transfers MUST preserve the defined inactive-lane semantics.
- Memory addresses are byte-addressed.
- Address alignment and fault behavior MUST be implemented consistently across hardware and emulator; unsupported alignment behavior MUST NOT be silently treated as a different vector width.

### 2.9 Tensor and DMA Register Files

Tensor registers contain architectural descriptors for matrix tiles and associated execution state. DMA registers contain 64-bit transfer descriptors.

The exact descriptor layouts and memory visibility rules MUST be consistent across the ISA, RTL, emulator, and implementation documentation.

---

## 3. Canonical 32-Bit Instruction Encoding

All instructions share a fixed 10-bit universal header `[31:22]` and decode into three deterministic payload formats `[21:0]`.

### 3.1 Format R — Compute

```text
 31      28 27      22 21      17 16      12 11       7 6         0
+----------+----------+----------+----------+----------+-----------+
|  Domain  |  Opcode  |   dst    |   src0   |   src1   |   flags   |
|  (4-bit) |  (6-bit) |  (5-bit) |  (5-bit) |  (5-bit) |  (7-bit)  |
+----------+----------+----------+----------+----------+-----------+
```

### 3.2 Format M — Memory / DMA

```text
 31      28 27      22 21      17 16      12 11                    0
+----------+----------+----------+----------+----------------------+
|  Domain  |  Opcode  |   reg    |   base   |         imm          |
|  (4-bit) |  (6-bit) |  (5-bit) |  (5-bit) |       (12-bit)       |
+----------+----------+----------+----------+----------------------+
```

### 3.3 Format S — Control / Synchronization

```text
 31      28 27      22 21      17 16      12 11                    0
+----------+----------+----------+----------+----------------------+
|  Domain  |  Opcode  |  scope   |   cond   |      imm / offset    |
|  (4-bit) |  (6-bit) |  (5-bit) |  (5-bit) |       (12-bit)       |
+----------+----------+----------+----------+----------------------+
```

### 3.4 Field Definitions

- `Domain [31:28]`: Selects the architectural execution domain.
- `Opcode [27:22]`: Selects the operation within the domain.
- `dst / reg / scope [21:17]`: Destination register, DMA register, or synchronization scope.
- `src0 / base / cond [16:12]`: First source operand, base address register, or branch condition register.
- `src1 [11:7]`: Second source operand in Format R.
- `flags [6:0]`: Arithmetic modifiers in Format R.
- `imm [11:0]`: Immediate value or address offset.

Opcode values are allocated by execution family. The upper two opcode bits `[27:26]` identify the opcode family used for hardware legality checks.

### 3.5 Immediate Semantics

- Format M memory offsets are unsigned 12-bit byte offsets unless an instruction explicitly defines another interpretation.
- Format S branch offsets use signed 12-bit values.
- Branch offsets are scaled by four bytes.
- Unassigned field combinations MUST be rejected unless explicitly permitted by the relevant instruction definition.
- Reserved bits MUST be encoded as zero.

---

## 4. Domain & Data Type Encodings

### 4.1 Architectural Domains `[31:28]`

| Value | Identifier | Execution Unit | Legal Opcode Range |
| :---: | :--- | :--- | :---: |
| `0x0` | `DOMAIN_SCALAR` | Scalar Control ALU | `0x00`–`0x0F` |
| `0x1` | `DOMAIN_VECTOR` | 512-bit Variable-Lane SIMD Unit | `0x10`–`0x1F` |
| `0x2` | `DOMAIN_TENSOR` | 8×8 Systolic Array | `0x20`–`0x2F` |
| `0x3` | `DOMAIN_DMA` | DMA Engine | `0x30`–`0x37` |
| `0x4` | `DOMAIN_SYNC` | Barrier & Flow Synchronization Controller | `0x38`–`0x3F` |
| `0x5`–`0xE` | Reserved | Reserved for N300 architecture | — |
| `0xF` | `DOMAIN_RSVD` | System Trap / Debug Control | Reserved |

### 4.2 Numeric Data Types (`flags[2:0]`)

| Bits `[2:0]` | Enum | Description | Accumulator Width |
| :---: | :--- | :--- | :---: |
| `3'b000` | `DTYPE_INT8` | Signed 8-bit integer | 32-bit integer |
| `3'b001` | `DTYPE_INT16` | Signed 16-bit integer | 32-bit integer |
| `3'b010` | `DTYPE_FP8` | 8-bit floating point (E4M3 / E5M2) | FP32 |
| `3'b011` | `DTYPE_FP16` | IEEE 754 half-precision | FP32 |
| `3'b100` | `DTYPE_FP32` | IEEE 754 single-precision | FP32 |
| `3'b101`–`3'b111` | Reserved | Raises `illegal_instr` | — |

No arithmetic operation may infer FP64 or INT64 from the 512-bit register width.

### 4.3 Rounding and Activation Flags

- `flags[2:0]` encode the numeric data type.
- `flags[6:3]` encode instruction-specific rounding or activation modifiers.
- A modifier is valid only where explicitly defined for the instruction.
- Unsupported modifier combinations MUST raise `illegal_instr`.
- Implementations MUST NOT silently substitute a different numeric format or activation function.

---

## 5. Normative Instruction Set Table

Instruction status describes architectural definition, not proof of implementation.

- `SPECIFIED`: Architectural behavior is defined.
- `CONFORMANT`: Implementation conformance has been independently demonstrated by applicable tests.
- `RESERVED`: Not available for execution.

### 5.1 Scalar Domain (`DOMAIN_SCALAR = 0x0`)

| Mnemonic | Opcode | Format | Syntax | Semantics |
| :--- | :---: | :---: | :--- | :--- |
| `SC_NOP` | `0x00` | R | `SC_NOP` | Advances PC by 4 bytes without architectural state change. |
| `SC_ADD` | `0x01` | R | `SC_ADD dst, src0, src1` | `S[dst] = S[src0] + S[src1]`, 32-bit modular arithmetic. |
| `SC_SUB` | `0x02` | R | `SC_SUB dst, src0, src1` | `S[dst] = S[src0] - S[src1]`, 32-bit modular arithmetic. |
| `SC_BRANCH` | `0x03` | S | `SC_BRANCH cond, imm` | If `S[cond] != 0`, `PC = PC + sign_ext(imm << 2)`. |

### 5.2 Vector Domain (`DOMAIN_VECTOR = 0x1`)

All vector operations use the 512-bit vector register model defined in Section 2.

| Mnemonic | Opcode | Format | Syntax | Semantics |
| :--- | :---: | :---: | :--- | :--- |
| `V_LOAD` | `0x10` | M | `V_LOAD dst, base, imm` | Loads 512 bits (64 bytes) from SRAM address `S[base] + imm` into `V[dst]`. |
| `V_STORE` | `0x11` | M | `V_STORE src, base, imm` | Stores 512 bits (64 bytes) from `V[src]` to SRAM address `S[base] + imm`. |
| `V_ADD` | `0x12` | R | `V_ADD dst, src0, src1, flags` | Lane-wise addition using the selected `DType` and active vector length. |
| `V_MUL` | `0x13` | R | `V_MUL dst, src0, src1, flags` | Lane-wise multiplication using the selected `DType` and active vector length. |
| `V_MAC` | `0x14` | R | `V_MAC dst, src0, src1, flags` | Lane-wise multiply-accumulate using the selected `DType` and accumulator rules. |
| `V_REDUCE` | `0x15` | R | `V_REDUCE dst, src0, flags` | Horizontal sum across active lanes, writing the result into lane 0 of `V[dst]`. |

#### 5.2.1 Vector Lane Semantics

For an element width `W`, the maximum lane capacity is:

`LANE_CAPACITY = 512 / W`

The active lane count is limited by both `VLEN` and the selected element width.

| Data Type | Element Width | Maximum Lanes |
| :--- | :---: | :---: |
| `DTYPE_INT8` | 8-bit | 64 |
| `DTYPE_INT16` | 16-bit | 32 |
| `DTYPE_FP8` | 8-bit | 64 |
| `DTYPE_FP16` | 16-bit | 32 |
| `DTYPE_FP32` | 32-bit | 16 |

For integer vector ADD and MUL, results use modular arithmetic at the element width unless a specific instruction defines a wider result.

For integer vector MAC, accumulator behavior MUST follow the explicitly defined accumulator width and overflow rules. The architectural accumulator width for the listed integer formats is 32 bits.

Masked-off lanes MUST preserve their previous destination values.

### 5.3 Tensor Domain (`DOMAIN_TENSOR = 0x2`)

| Mnemonic | Opcode | Format | Syntax | Semantics |
| :--- | :---: | :---: | :--- | :--- |
| `T_LOAD` | `0x20` | M | `T_LOAD dst, base, imm` | Preloads an 8×8 matrix tile from SRAM `S[base] + imm` into `T[dst]`. |
| `T_STORE` | `0x21` | M | `T_STORE src, base, imm` | Stores an accumulated 8×8 matrix tile from `T[src]` to SRAM `S[base] + imm`. |
| `T_MATMUL` | `0x22` | R | `T_MATMUL dst, src0, src1, flags` | Executes `T[dst] += T[src0] × T[src1]` using the 8×8 systolic array. |
| `T_CONV` | `0x23` | R | `T_CONV dst, src0, src1, flags` | Executes a lowered 2D convolution using the defined tensor mapping. |
| `T_ACT` | `0x24` | R | `T_ACT dst, src0, flags` | Applies an activation function to the source tile according to valid activation flags. |

The exact tensor descriptor layout, matrix element mapping, padding, stride, and accumulation behavior MUST be specified consistently in the tensor architecture documentation before implementation conformance is claimed.

### 5.4 DMA Domain (`DOMAIN_DMA = 0x3`)

| Mnemonic | Opcode | Format | Syntax | Semantics |
| :--- | :---: | :---: | :--- | :--- |
| `DMA_LOAD` | `0x30` | M | `DMA_LOAD reg, base, imm` | Initiates a transfer from host/DRAM using `D[reg]` into local SRAM at `S[base] + imm`. |
| `DMA_STORE` | `0x31` | M | `DMA_STORE reg, base, imm` | Initiates a transfer from local SRAM at `S[base] + imm` to host/DRAM using `D[reg]`. |
| `DMA_WAIT` | `0x32` | M | `DMA_WAIT reg, imm` | Waits for pending transactions associated with the selected DMA channel. |
| `DMA_SEND` | `0x33` | M | `DMA_SEND reg, base, imm` | Sends tile data through the NoC to a designated destination. |
| `DMA_RECV` | `0x34` | M | `DMA_RECV reg, base, imm` | Receives tile data through the NoC from a designated source. |

DMA descriptor layout, transfer completion, ordering, error reporting, and memory visibility MUST be defined consistently by the DMA architecture specification.

### 5.5 Synchronization Domain (`DOMAIN_SYNC = 0x4`)

| Mnemonic | Opcode | Format | Syntax | Semantics |
| :--- | :---: | :---: | :--- | :--- |
| `SYNC` | `0x38` | S | `SYNC` | Pipeline fence: waits for all architecturally covered active Tensor and Vector operations to retire. |
| `BARRIER` | `0x39` | S | `BARRIER scope` | Synchronization barrier using the encoded tile-group scope. |
| `SYNC_DMA` | `0x3A` | S | `SYNC_DMA` | Memory fence for completed DMA writes within its defined visibility scope. |

---

## 6. Illegal Instructions and Exception Behavior

1. An instruction with a reserved domain MUST raise `illegal_instr`.
2. An unassigned opcode MUST raise `illegal_instr`.
3. A reserved `DType` MUST raise `illegal_instr`.
4. Invalid register specifiers MUST raise `illegal_instr`.
5. Invalid vector lengths or lane configurations MUST raise an illegal-operation exception.
6. Unsupported instruction modifiers MUST raise `illegal_instr`.
7. An implementation MUST NOT silently reinterpret an illegal instruction as a valid instruction.
8. Hardware, emulator, and compiler decoding MUST agree on legality.

The exact exception delivery mechanism is implementation-specific, but the architectural fault classification MUST remain consistent.

---

## 7. Reset and Architectural State

- Scalar, vector, tensor, DMA, mask, and vector-length reset values MUST be explicitly documented by the implementation.
- Unless an instruction or implementation contract explicitly defines a reset value, software MUST treat register contents after reset as undefined.
- Implementations MUST NOT assume zero-initialized vector registers.
- Architectural reset behavior MUST be consistent across hardware and emulator tests.

---

## 8. Conformance Requirements

A conformant N200 ISA implementation MUST satisfy the following requirements:

1. Decode the fixed 32-bit instruction format.
2. Enforce domain and opcode legality.
3. Implement the 32-entry scalar register file.
4. Implement 32 vector registers of exactly 512 bits each.
5. Support the defined variable-lane vector interpretation.
6. Preserve inactive lanes during masked operations.
7. Enforce vector length limits.
8. Implement the specified little-endian lane packing.
9. Enforce source-before-destination writeback semantics.
10. Implement the defined instruction arithmetic and exception behavior.
11. Maintain consistent decoding across compiler, emulator, and RTL.
12. Pass architectural conformance tests for every instruction claimed as implemented.

A runtime that currently implements a narrower vector width MUST NOT be declared 512-bit ISA conformant until the register model, operations, memory transfers, and tests satisfy this specification.

---

## 9. Versioning and Compatibility

- `v2.0.0` establishes the 512-bit vector register architecture.
- The change from 128-bit to 512-bit vector registers is architecturally incompatible with the previous vector register model.
- Implementations claiming `v2.0.0` compatibility MUST use the 512-bit architectural width.
- N300 extensions remain outside the N200 domain allocation.
- Any future change to instruction encoding, register count, register width, or instruction semantics requires a new specification revision.

---

## 10. Implementation Status and Required Validation

This specification defines the N200 architectural contract. It does not certify that all instructions are implemented.

The following areas require independent implementation evidence:

- 512-bit vector storage and register access.
- Variable-lane SIMD execution.
- Vector mask and tail behavior.
- Full-width vector load/store.
- Numeric format conversion and arithmetic.
- Tensor descriptor and systolic execution semantics.
- DMA descriptor and asynchronous transfer behavior.
- Synchronization and memory visibility.
- Compiler, emulator, RTL, and runtime agreement.

The implementation status MUST be reported separately from the architectural specification status.

---

## 11. Normative Change Record

### Version 2.0.0

- Established 512-bit vector registers.
- Standardized 32 vector registers (`V0`–`V31`).
- Defined 64-byte full-register transfers.
- Defined variable lane capacities for 8-, 16-, 32-, and 64-bit elements.
- Defined little-endian lane packing.
- Defined vector length constraints.
- Defined eight 64-bit vector mask registers.
- Defined inactive-lane preservation.
- Defined tail handling requirements.
- Defined source-before-destination writeback semantics.
- Clarified that 64-bit storage capacity does not imply FP64 or INT64 arithmetic.
- Clarified the distinction between normative architectural specification and implementation conformance.

**End of N200 ISA Specification**

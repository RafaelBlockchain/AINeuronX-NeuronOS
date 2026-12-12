
# AINeuronX N200 — ISA Instruction Matrix

- **Document ID:** `N200-ISA-MATRIX-001`
- **Architecture Version:** `v2.0.0`
- **Status:** `NORMATIVE-MATRIX / IMPLEMENTATION-STATUS-PENDING`
- **Canonical Specification:** `Docs/architecture/N200_ISA_SPEC.md`
- **Instruction Width:** Fixed 32-bit, Little-Endian
- **Vector Register Width:** 512-bit (64 bytes)
- **Vector Register Count:** 32 (`V0`–`V31`)
- **Copyright:** Copyright (c) 2026 AINeuronX. All rights reserved.

---

## 1. Purpose and Normative Authority

This document provides the instruction matrix and implementation tracking reference for the AINeuronX N200 Instruction Set Architecture.

The canonical normative specification is:

`Docs/architecture/N200_ISA_SPEC.md`

If any discrepancy exists between this matrix and the canonical specification, the canonical specification takes precedence.

This matrix MUST NOT independently introduce instruction encodings, register widths, data types, or architectural semantics that contradict the canonical specification.

Instruction definition and implementation status are separate concepts.

- `SPECIFIED`: Architectural behavior is defined.
- `IMPLEMENTED`: Implementation exists but has not completed conformance validation.
- `CONFORMANT`: Implementation has passed the applicable architectural conformance tests.
- `RESERVED`: Not available for execution.

No instruction is considered `CONFORMANT` solely because it appears in this matrix.

---

## 2. Architectural Register Matrix

All architectural register specifiers use five bits unless explicitly stated otherwise.

| Register File | Registers | Count | Width | Architectural Purpose |
| :--- | :--- | :---: | :---: | :--- |
| Scalar | `S0`–`S31` | 32 | 32-bit | Scalar arithmetic, counters, addresses and predicates |
| Vector | `V0`–`V31` | 32 | 512-bit | Variable-lane SIMD processing |
| Tensor | `T0`–`T31` | 32 | Descriptor | Tensor tile descriptors and execution state |
| DMA | `D0`–`D31` | 32 | 64-bit | DMA transfer descriptors |
| Vector Mask | `M0`–`M7` | 8 | 64-bit | Per-lane predication |

### 2.1 Scalar Registers

- All 32 scalar registers are general-purpose.
- `S0` is not hardwired to zero.
- Scalar arithmetic uses 32-bit modular arithmetic unless otherwise specified.
- Source operands are read before destination writeback.
- Source/destination aliasing is permitted.

### 2.2 Vector Registers

The N200 vector register architecture is fixed at 512 bits per register.

| Property | Architectural Requirement |
| :--- | :--- |
| Register count | 32 |
| Register identifiers | `V0`–`V31` |
| Register width | 512 bits |
| Register size | 64 bytes |
| Element ordering | Little-endian |
| Lane 0 | Least significant element |
| Aliasing | Permitted |
| Source read behavior | Read before destination writeback |

### 2.3 Variable Lane Capacity

| Element Width | Maximum Lanes | Register Width |
| :---: | :---: | :---: |
| 8-bit | 64 | 512-bit |
| 16-bit | 32 | 512-bit |
| 32-bit | 16 | 512-bit |
| 64-bit | 8 | 512-bit |

The 64-bit row defines storage capacity only. It does not establish FP64 or INT64 arithmetic support.

### 2.4 Vector Length and Masks

- `VLEN` is a seven-bit architectural value.
- Valid range is 0–64.
- Active lanes MUST NOT exceed the capacity of the selected element type.
- Eight mask registers are defined: `M0`–`M7`.
- Each mask register contains 64 bits.
- A mask bit of `1` enables its corresponding lane.
- A mask bit of `0` disables its corresponding lane.
- Masked-off destination lanes MUST preserve their previous values.
- Inactive tail lanes MUST NOT cause architecturally visible out-of-range memory accesses.

The exact instruction encoding for dedicated VLEN and mask-control operations is not allocated in this ISA version.

---

## 3. Instruction Encoding

All instructions use a fixed 32-bit encoding.

### 3.1 Format R — Compute

```text
 31      28 27      22 21      17 16      12 11       7 6         0
+----------+----------+----------+----------+----------+-----------+
|  Domain  |  Opcode  |   dst    |   src0   |   src1   |   flags   |
|  4 bits  |  6 bits  |  5 bits  |  5 bits  |  5 bits  |  7 bits   |
+----------+----------+----------+----------+----------+-----------+
```

### 3.2 Format M — Memory / DMA

```text
 31      28 27      22 21      17 16      12 11                    0
+----------+----------+----------+----------+----------------------+
|  Domain  |  Opcode  |   reg    |   base   |         imm          |
|  4 bits  |  6 bits  |  5 bits  |  5 bits  |       12 bits        |
+----------+----------+----------+----------+----------------------+
```

### 3.3 Format S — Control / Synchronization

```text
 31      28 27      22 21      17 16      12 11                    0
+----------+----------+----------+----------+----------------------+
|  Domain  |  Opcode  |  scope   |   cond   |      imm / offset    |
|  4 bits  |  6 bits  |  5 bits  |  5 bits  |       12 bits        |
+----------+----------+----------+----------+----------------------+
```

### 3.4 Field Interpretation

| Field | Bits | Width | Meaning |
| :--- | :---: | :---: | :--- |
| Domain | `[31:28]` | 4 | Architectural execution domain |
| Opcode | `[27:22]` | 6 | Operation identifier |
| Destination / Register / Scope | `[21:17]` | 5 | Destination, descriptor register or scope |
| Source 0 / Base / Condition | `[16:12]` | 5 | Source, base register or condition |
| Source 1 | `[11:7]` | 5 | Second source register |
| Flags | `[6:0]` | 7 | Data type and instruction modifiers |
| Immediate | `[11:0]` | 12 | Immediate or offset in Formats M and S |

Format-specific field interpretation MUST follow the canonical specification.

---

## 4. Domain Allocation

| Domain | Hex | Execution Unit | Legal Opcode Allocation |
| :--- | :---: | :--- | :--- |
| `DOMAIN_SCALAR` | `0x0` | Scalar Control ALU | `0x00`–`0x0F` |
| `DOMAIN_VECTOR` | `0x1` | 512-bit Variable-Lane SIMD | `0x10`–`0x1F` |
| `DOMAIN_TENSOR` | `0x2` | 8×8 Systolic Array | `0x20`–`0x2F` |
| `DOMAIN_DMA` | `0x3` | DMA Engine | `0x30`–`0x37` |
| `DOMAIN_SYNC` | `0x4` | Synchronization Controller | `0x38`–`0x3F` |
| Reserved | `0x5`–`0xE` | N300 and future architectures | Reserved |
| `DOMAIN_RSVD` | `0xF` | System Trap / Debug | Reserved |

Reserved domains and unassigned opcodes MUST raise `illegal_instr`.

---

## 5. Numeric Data Types

The following data types are defined by the canonical N200 ISA.

| Encoding | Identifier | Element Width | Arithmetic Accumulator |
| :---: | :--- | :---: | :--- |
| `000` | `DTYPE_INT8` | 8-bit | 32-bit integer |
| `001` | `DTYPE_INT16` | 16-bit | 32-bit integer |
| `010` | `DTYPE_FP8` | 8-bit | FP32 |
| `011` | `DTYPE_FP16` | 16-bit | FP32 |
| `100` | `DTYPE_FP32` | 32-bit | FP32 |
| `101`–`111` | Reserved | — | — |

FP8 supports the explicitly defined E4M3 and E5M2 representations.

The 512-bit register width does not introduce additional arithmetic data types.

### 5.1 Flags

| Bits | Meaning |
| :--- | :--- |
| `[2:0]` | Numeric data type (`DType`) |
| `[6:3]` | Instruction-specific rounding or activation modifiers |

Unsupported flag combinations MUST raise `illegal_instr`.

---

## 6. Instruction Matrix — Scalar Domain

`DOMAIN_SCALAR = 0x0`

| Mnemonic | Opcode | Format | Syntax | Architectural Semantics | Definition Status |
| :--- | :---: | :---: | :--- | :--- | :--- |
| `SC_NOP` | `0x00` | R | `SC_NOP` | Advances PC by four bytes without architectural state change. | SPECIFIED |
| `SC_ADD` | `0x01` | R | `SC_ADD dst, src0, src1` | `S[dst] = S[src0] + S[src1]`, 32-bit modular arithmetic. | SPECIFIED |
| `SC_SUB` | `0x02` | R | `SC_SUB dst, src0, src1` | `S[dst] = S[src0] - S[src1]`, 32-bit modular arithmetic. | SPECIFIED |
| `SC_BRANCH` | `0x03` | S | `SC_BRANCH cond, imm` | If `S[cond] != 0`, `PC = PC + sign_ext(imm << 2)`. | SPECIFIED |

Only the instructions listed in this table are allocated in the canonical scalar domain for this specification version.

---

## 7. Instruction Matrix — Vector Domain

`DOMAIN_VECTOR = 0x1`

All vector instructions operate on the 512-bit vector register architecture.

| Mnemonic | Opcode | Format | Syntax | Architectural Semantics | Definition Status |
| :--- | :---: | :---: | :--- | :--- | :--- |
| `V_LOAD` | `0x10` | M | `V_LOAD dst, base, imm` | Loads 512 bits (64 bytes) from SRAM address `S[base] + imm` into `V[dst]`. | SPECIFIED |
| `V_STORE` | `0x11` | M | `V_STORE src, base, imm` | Stores 512 bits (64 bytes) from `V[src]` to SRAM address `S[base] + imm`. | SPECIFIED |
| `V_ADD` | `0x12` | R | `V_ADD dst, src0, src1, flags` | Lane-wise addition using the selected DType and active vector length. | SPECIFIED |
| `V_MUL` | `0x13` | R | `V_MUL dst, src0, src1, flags` | Lane-wise multiplication using the selected DType and active vector length. | SPECIFIED |
| `V_MAC` | `0x14` | R | `V_MAC dst, src0, src1, flags` | Lane-wise multiply-accumulate using the defined accumulator rules. | SPECIFIED |
| `V_REDUCE` | `0x15` | R | `V_REDUCE dst, src0, flags` | Horizontal sum across active lanes, writing the result into lane 0 of `V[dst]`. | SPECIFIED |

### 7.1 Vector Lane Mapping

| Data Type | Element Width | Maximum Lanes |
| :--- | :---: | :---: |
| `DTYPE_INT8` | 8-bit | 64 |
| `DTYPE_INT16` | 16-bit | 32 |
| `DTYPE_FP8` | 8-bit | 64 |
| `DTYPE_FP16` | 16-bit | 32 |
| `DTYPE_FP32` | 32-bit | 16 |

### 7.2 Vector Execution Requirements

1. Active lane count MUST NOT exceed the selected type's lane capacity.
2. Lane 0 MUST occupy the least significant element position.
3. Element packing MUST be little-endian.
4. Source values MUST be captured before destination writeback.
5. Source/destination aliasing MUST be supported.
6. Masked-off destination lanes MUST preserve their previous values.
7. Tail lanes MUST remain inactive.
8. Full-register loads and stores MUST transfer 64 bytes.
9. No arithmetic operation may infer FP64 or INT64 from register width.
10. Integer arithmetic MUST follow the overflow rules defined by the canonical specification.

### 7.3 Vector Features Not Yet Allocated

The following capabilities do not have dedicated instruction encodings in this version:

- Explicit VLEN configuration instruction.
- Explicit mask-register load/store instruction.
- Dedicated vector compare instruction.
- Dedicated vector select instruction.
- Dedicated vector conversion instruction.
- Dedicated vector activation instructions.
- Dedicated vector exponential or reciprocal-square-root instructions.

These features MUST NOT be assigned undocumented opcodes.

---

## 8. Instruction Matrix — Tensor Domain

`DOMAIN_TENSOR = 0x2`

| Mnemonic | Opcode | Format | Syntax | Architectural Semantics | Definition Status |
| :--- | :---: | :---: | :--- | :--- | :--- |
| `T_LOAD` | `0x20` | M | `T_LOAD dst, base, imm` | Preloads an 8×8 matrix tile from SRAM into `T[dst]`. | SPECIFIED |
| `T_STORE` | `0x21` | M | `T_STORE src, base, imm` | Stores an accumulated 8×8 matrix tile to SRAM. | SPECIFIED |
| `T_MATMUL` | `0x22` | R | `T_MATMUL dst, src0, src1, flags` | Executes `T[dst] += T[src0] × T[src1]` using the 8×8 systolic array. | SPECIFIED |
| `T_CONV` | `0x23` | R | `T_CONV dst, src0, src1, flags` | Executes a lowered 2D convolution using the defined tensor mapping. | SPECIFIED |
| `T_ACT` | `0x24` | R | `T_ACT dst, src0, flags` | Applies an activation function according to valid activation flags. | SPECIFIED |

### 8.1 Tensor Clarifications

- The architectural systolic tile is 8×8.
- Tensor registers are descriptors, not 512-bit vector registers.
- The exact descriptor layout requires a dedicated tensor architecture definition.
- Matrix element layout, stride, padding, precision conversion, and accumulation behavior require bit-exact definitions.
- `T_CONV` requires a defined convolution mapping.
- `T_ACT` requires exact activation and rounding definitions.

No tensor instruction is declared implementation-conformant by this matrix alone.

---

## 9. Instruction Matrix — DMA Domain

`DOMAIN_DMA = 0x3`

| Mnemonic | Opcode | Format | Syntax | Architectural Semantics | Definition Status |
| :--- | :---: | :---: | :--- | :--- | :--- |
| `DMA_LOAD` | `0x30` | M | `DMA_LOAD reg, base, imm` | Initiates a transfer from host/DRAM using `D[reg]` into local SRAM at `S[base] + imm`. | SPECIFIED |
| `DMA_STORE` | `0x31` | M | `DMA_STORE reg, base, imm` | Initiates a transfer from local SRAM at `S[base] + imm` to host/DRAM using `D[reg]`. | SPECIFIED |
| `DMA_WAIT` | `0x32` | M | `DMA_WAIT reg, imm` | Waits for pending transactions associated with the selected DMA channel. | SPECIFIED |
| `DMA_SEND` | `0x33` | M | `DMA_SEND reg, base, imm` | Sends tile data through the NoC to a designated destination. | SPECIFIED |
| `DMA_RECV` | `0x34` | M | `DMA_RECV reg, base, imm` | Receives tile data through the NoC from a designated source. | SPECIFIED |

### 9.1 DMA Clarifications

The following details require a dedicated DMA architecture definition:

- Descriptor field layout.
- Transfer length interpretation.
- Host and local memory address spaces.
- Transaction ordering.
- Completion and error reporting.
- NoC endpoint addressing.
- Memory visibility and synchronization.
- Alignment and boundary behavior.

DMA instructions MUST NOT be declared implementation-conformant without corresponding tests.

---

## 10. Instruction Matrix — Synchronization Domain

`DOMAIN_SYNC = 0x4`

| Mnemonic | Opcode | Format | Syntax | Architectural Semantics | Definition Status |
| :--- | :---: | :---: | :--- | :--- | :--- |
| `SYNC` | `0x38` | S | `SYNC` | Waits for covered active Tensor and Vector operations to retire. | SPECIFIED |
| `BARRIER` | `0x39` | S | `BARRIER scope` | Synchronization barrier using the encoded tile-group scope. | SPECIFIED |
| `SYNC_DMA` | `0x3A` | S | `SYNC_DMA` | Establishes the defined memory visibility ordering for completed DMA writes. | SPECIFIED |

---

## 11. Reserved and Unallocated Instructions

The following opcode ranges remain unallocated:

| Domain | Allocated Instructions | Unallocated Range |
| :--- | :--- | :--- |
| Scalar | `0x00`–`0x03` | `0x04`–`0x0F` |
| Vector | `0x10`–`0x15` | `0x16`–`0x1F` |
| Tensor | `0x20`–`0x24` | `0x25`–`0x2F` |
| DMA | `0x30`–`0x34` | `0x35`–`0x37` |
| Synchronization | `0x38`–`0x3A` | `0x3B`–`0x3F` |

Unallocated opcodes MUST raise `illegal_instr`.

Domains `0x5`–`0xE` are reserved for future architectural generations.

Domain `0xF` is reserved and is not available for ordinary N200 instruction execution.

---

## 12. Implementation Conformance Tracking

This section separates architectural definition from implementation evidence.

| Component | Required Evidence | Status |
| :--- | :--- | :--- |
| Instruction decoder | Exact domain, opcode, format, and illegal-instruction tests | PENDING |
| Scalar register file | 32 usable registers and scalar operation tests | PENDING |
| 512-bit vector register storage | 32 registers × 512 bits | PENDING |
| Variable-lane SIMD | 8/16/32/64 lane capacity tests | PENDING |
| Vector masks | Masked-off lane preservation tests | PENDING |
| Vector tail handling | Active-lane boundary tests | PENDING |
| Vector memory | Full 64-byte load/store tests | PENDING |
| Vector arithmetic | Bit-exact integer and floating-point tests | PENDING |
| Tensor engine | 8×8 tile execution and descriptor tests | PENDING |
| DMA engine | Descriptor, transfer, completion, and error tests | PENDING |
| Synchronization | Fence, barrier, and visibility tests | PENDING |
| Compiler | Encoding and decoding agreement | PENDING |
| Emulator | Architectural execution agreement | PENDING |
| RTL | Decoder and execution conformance | PENDING |

A component may be marked `CONFORMANT` only after the applicable tests pass and the evidence is recorded.

---

## 13. Required Architectural Validation Suite

The N200 ISA validation suite MUST include:

### 13.1 Encoding Tests

- Fixed 32-bit instruction width.
- Correct domain extraction.
- Correct opcode extraction.
- Correct Format R, M, and S field extraction.
- Reserved domain rejection.
- Unallocated opcode rejection.
- Reserved data type rejection.
- Unsupported modifier rejection.

### 13.2 Scalar Tests

- All 32 scalar registers are writable and readable.
- No hardwired-zero register behavior.
- 32-bit modular ADD and SUB.
- Branch condition behavior.
- Signed branch offset calculation.
- Source/destination aliasing.
- Read-before-write semantics.

### 13.3 Vector Tests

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
- Invalid lane capacity rejection.

### 13.4 Tensor Tests

- 8×8 tile descriptor correctness.
- Matrix tile load/store.
- Matrix multiplication.
- Accumulator behavior.
- Convolution mapping.
- Activation semantics.
- Boundary and invalid descriptor handling.

### 13.5 DMA and Synchronization Tests

- DMA descriptor decoding.
- Transfer length and address behavior.
- Completion and error reporting.
- DMA ordering.
- Memory visibility.
- Synchronization fences.
- Barrier scope behavior.
- Concurrent operation retirement.

---

## 14. Version Compatibility

- This matrix corresponds to N200 ISA `v2.0.0`.
- The 512-bit vector register architecture supersedes the previous 128-bit specification and 256-bit matrix draft.
- Implementations claiming N200 ISA `v2.0.0` conformance MUST implement the 512-bit vector register architecture.
- A narrower runtime implementation MUST be identified as a partial implementation, not as a conformant 512-bit ISA implementation.
- N300 extensions are outside the N200 instruction allocation.
- Any change to register width, instruction encoding, register count, or normative instruction semantics requires a specification revision.

---

## 15. Change Record

### Version 2.0.0

- Synchronized the matrix with `N200-ISA-SPEC-001 v2.0.0`.
- Standardized 512-bit vector registers.
- Standardized 32 vector registers (`V0`–`V31`).
- Standardized 64-byte full-register transfers.
- Defined variable lane capacities for 8-, 16-, 32-, and 64-bit elements.
- Defined little-endian lane ordering.
- Added vector length constraints.
- Added eight 64-bit vector mask registers.
- Defined masked-off lane preservation.
- Defined tail handling requirements.
- Defined source-before-destination writeback semantics.
- Removed the hardwired-zero `S0` assumption.
- Removed conflicting legacy instruction encodings.
- Removed unsupported instruction allocations from the normative matrix.
- Separated architectural definition from implementation conformance.
- Added an implementation validation tracking matrix.

**End of N200 ISA Instruction Matrix**

# AINeuronX N200 Instruction Set Architecture (ISA) Specification

- **Document ID:** `N200-ISA-SPEC-001`
- **Architecture Version:** `v1.0.0`
- **Status:** `FROZEN` (Normative Specification)
- **Target Silicon Node:** `55 nm CMOS (ICS55)` @ `75 MHz` nominal (`13.333 ns` clock period)
- **Instruction Width:** Fixed `32-bit` word (Little-Endian)
- **Supersedes:** `N200-ISA-MATRIX-001` (Reconciliation Draft)

---

## 1. Architectural Overview & Governing Rules

1. **Proprietary Clean-Sheet ISA:** The AINeuronX N200 ISA is an independent, clean-sheet 32-bit instruction set designed specifically for systolic tensor acceleration, SIMD vector processing, and deterministic DMA orchestration. It is not a derivative of RISC-V, ARM, or CUDA.
2. **Normative Authority:** This document is the canonical source of truth. Any discrepancy between `compiler/isa_n200.py`, `emulator/core/isa.py`, and `RTL/decoder/isa_decoder.sv` shall be resolved in favor of this specification.
3. **Forward Compatibility:** Bits `[31:28]` values `0x5` through `0xE` are strictly reserved for future **N300** extensions. Decoding any reserved domain or unassigned opcode MUST raise an `illegal_instr` exception in hardware and a `DecodeError` in the emulator.

---

## 2. Architectural Register Model

Each processing tile (`AINeuronX_TILE_XY`) and global controller exposes partitioned, domain-specific register files indexed via **5-bit** register specifiers (`R0`–`R31`):

| Register File | Count | Width | Addressing | Architectural Role |
| :--- | :---: | :---: | :---: | :--- |
| **Scalar (`S0`–`S31`)** | 32 | 32-bit | `5-bit` (`0..31`) | Loop counters, base addresses, branch predicates (`S0` is hardwired zero). |
| **Vector (`V0`–`V31`)** | 32 | 128-bit | `5-bit` (`0..31`) | 8-lane SIMD registers (`8 × 16-bit` or `16 × 8-bit`) for elementwise ops & activations. |
| **Tensor (`T0`–`T31`)** | 32 | Descriptor | `5-bit` (`0..31`) | Matrix tile descriptors pointing to local SRAM scratchpad banks (`8×8` systolic tiles). |
| **DMA (`D0`–`D31`)** | 32 | 64-bit | `5-bit` (`0..31`) | Transfer descriptors (external/host base address, local SRAM offset, transfer length). |

---

## 3. Canonical 32-Bit Instruction Encoding

All instructions share a fixed **10-bit universal header** (`[31:22]`) and decode into three deterministic payload formats (`[21:0]`):

```text
 31      28 27      22 21      17 16      12 11       7 6         0
+----------+----------+----------+----------+----------+-----------+

|  Domain  |  Opcode  |   dst    |   src0   |   src1   |   flags   |  Format R (Compute)
|  (4-bit) |  (6-bit) |  (5-bit) |  (5-bit) |  (5-bit) |  (7-bit)  |
+----------+----------+----------+----------+----------+-----------+

 31      28 27      22 21      17 16      12 11                    0
+----------+----------+----------+----------+----------------------+

|  Domain  |  Opcode  |   reg    |   base   |         imm          |  Format M (Memory / DMA)
|  (4-bit) |  (6-bit) |  (5-bit) |  (5-bit) |       (12-bit)       |
+----------+----------+----------+----------+----------------------+

 31      28 27      22 21      17 16      12 11                    0
+----------+----------+----------+----------+----------------------+

|  Domain  |  Opcode  |  scope   |   cond   |      imm / offset    |  Format S (Control / Sync)
|  (4-bit) |  (6-bit) |  (5-bit) |  (5-bit) |       (12-bit)       |
+----------+----------+----------+----------+----------------------+
```

### 3.1 Field Definitions
* **`Domain [31:28]` (4 bits):** Selects the target execution unit.
* **`Opcode [27:22]` (6 bits):** Selects the operation within the domain. Upper bits `[27:26]` mirror the domain family for single-gate hardware legality verification.
* **`dst / reg / scope [21:17]` (5 bits):** Destination register (`0..31`) or synchronization barrier mask.
* **`src0 / base / cond [16:12]` (5 bits):** First source operand, base address register, or branch condition code.
* **`src1 [11:7]` (5 bits):** Second source operand (Format R only).
* **`flags [6:0]` (7 bits):** Arithmetic modifiers (Format R only). Bits `[2:0]` encode data precision (`DType`); bits `[6:3]` encode rounding/activation modes.
* **`imm [11:0]` (12 bits):** Signed/unsigned immediate offset (`0..4095` bytes or PC-relative branch offset).

---

## 4. Domain & Data Type Encodings

### 4.1 Architectural Domains (`[31:28]`)

| Value | Identifier | Execution Unit | Legal Opcode Range |
| :---: | :--- | :--- | :---: |
| `0x0` | `DOMAIN_SCALAR` | Scalar Control ALU | `0x00` – `0x0F` |
| `0x1` | `DOMAIN_VECTOR` | 8-Lane SIMD Vector Unit | `0x10` – `0x1F` |
| `0x2` | `DOMAIN_TENSOR` | `8×8` Systolic Array (`AINeuronX_N200_SYSTOLIC_NXN`) | `0x20` – `0x2F` |
| `0x3` | `DOMAIN_DMA` | Asynchronous DMA Engine (`dma_engine.sv`) | `0x30` – `0x37` |
| `0x4` | `DOMAIN_SYNC` | Barrier & Flow Synchronization Controller | `0x38` – `0x3F` |
| `0x5`–`0xE` | *Reserved* | Reserved for N300 Architecture (`illegal_instr = 1`) | — |
| `0xF` | `DOMAIN_RSVD` | System Trap / Debug Control | — |

### 4.2 Numeric Data Types (`flags[2:0]`)

| Bits `[2:0]` | Enum | Description | Accumulator Width |
| :---: | :--- | :--- | :---: |
| `3'b000` | `DTYPE_INT8` | Signed 8-bit integer | 32-bit Integer |
| `3'b001` | `DTYPE_INT16` | Signed 16-bit integer (`int16_mac.sv`) | 32-bit Integer |
| `3'b010` | `DTYPE_FP8` | 8-bit floating point (`E4M3` / `fp8_to_fp32.sv`) | FP32 |
| `3'b011` | `DTYPE_FP16` | IEEE 754 half-precision (`fp16_to_fp32.sv`) | FP32 |
| `3'b100` | `DTYPE_FP32` | IEEE 754 single-precision | FP32 |
| `3'b101`–`3'b111` | *Reserved* | Raises `illegal_instr` | — |

---

## 5. Normative Instruction Set Table

### 5.1 Scalar Domain (`DOMAIN_SCALAR = 0x0`)

| Mnemonic | Opcode | Format | Syntax | Semantics & Behavior | Status |
| :--- | :---: | :---: | :--- | :--- | :---: |
| `SC_NOP` | `0x00` | `R` | `SC_NOP` | Advances PC by 4 bytes with no architectural state change. | `SPECIFIED` |
| `SC_ADD` | `0x01` | `R` | `SC_ADD dst, src0, src1` | `S[dst] = S[src0] + S[src1]` (32-bit wrap-around arithmetic). | `SPECIFIED` |
| `SC_SUB` | `0x02` | `R` | `SC_SUB dst, src0, src1` | `S[dst] = S[src0] - S[src1]` (32-bit wrap-around arithmetic). | `SPECIFIED` |
| `SC_BRANCH` | `0x03` | `S` | `SC_BRANCH cond, imm` | If `S[cond] != 0`, `PC = PC + sign_ext(imm << 2)`. | `SPECIFIED` |

### 5.2 Vector Domain (`DOMAIN_VECTOR = 0x1`)

| Mnemonic | Opcode | Format | Syntax | Semantics & Behavior | Status |
| :--- | :---: | :---: | :--- | :--- | :---: |
| `V_LOAD` | `0x10` | `M` | `V_LOAD dst, base, imm` | Loads 128-bit vector from SRAM address `S[base] + imm` into `V[dst]`. | `SPECIFIED` |
| `V_STORE` | `0x11` | `M` | `V_STORE src, base, imm` | Stores 128-bit vector `V[src]` to SRAM address `S[base] + imm`. | `SPECIFIED` |
| `V_ADD` | `0x12` | `R` | `V_ADD dst, src0, src1, flags` | Lane-wise addition `V[dst][i] = V[src0][i] + V[src1][i]` using `DType`. | `SPECIFIED` |
| `V_MUL` | `0x13` | `R` | `V_MUL dst, src0, src1, flags` | Lane-wise multiplication `V[dst][i] = V[src0][i] * V[src1][i]`. | `SPECIFIED` |
| `V_MAC` | `0x14` | `R` | `V_MAC dst, src0, src1, flags` | Lane-wise multiply-accumulate `V[dst][i] += V[src0][i] * V[src1][i]`. | `SPECIFIED` |
| `V_REDUCE` | `0x15` | `R` | `V_REDUCE dst, src0, flags` | Horizontal sum across all lanes of `V[src0]` into lane 0 of `V[dst]`. | `SPECIFIED` |

### 5.3 Tensor Domain (`DOMAIN_TENSOR = 0x2`)

| Mnemonic | Opcode | Format | Syntax | Semantics & Behavior | Status |
| :--- | :---: | :---: | :--- | :--- | :---: |
| `T_LOAD` | `0x20` | `M` | `T_LOAD dst, base, imm` | Preloads an `8×8` matrix tile from SRAM `S[base] + imm` into systolic buffers (`T[dst]`). | `CONFORMANT` |
| `T_STORE` | `0x21` | `M` | `T_STORE src, base, imm` | Drains an `8×8` accumulated matrix tile from `T[src]` to SRAM `S[base] + imm`. | `CONFORMANT` |
| `T_MATMUL` | `0x22` | `R` | `T_MATMUL dst, src0, src1, flags` | Executes `T[dst] += T[src0] × T[src1]` across the `8×8` systolic array (64 PEs). | `CONFORMANT` |
| `T_CONV` | `0x23` | `R` | `T_CONV dst, src0, src1, flags` | Executes lowered 2D convolution (`im2col` implicit mapping) on `8×8` array. | `SPECIFIED` |
| `T_ACT` | `0x24` | `R` | `T_ACT dst, src0, flags` | Applies elementwise non-linear activation (`flags[6:3]`: ReLU, GELU, SiLU) to tile `T[src0]`. | `SPECIFIED` |

### 5.4 DMA Domain (`DOMAIN_DMA = 0x3`)

| Mnemonic | Opcode | Format | Syntax | Semantics & Behavior | Status |
| :--- | :---: | :---: | :--- | :--- | :---: |
| `DMA_LOAD` | `0x30` | `M` | `DMA_LOAD reg, base, imm` | Initiates async transfer from host/DRAM (`D[reg]`) into local SRAM (`S[base] + imm`). | `CONFORMANT` |
| `DMA_STORE` | `0x31` | `M` | `DMA_STORE reg, base, imm` | Initiates async transfer from local SRAM (`S[base] + imm`) to host/DRAM (`D[reg]`). | `CONFORMANT` |
| `DMA_WAIT` | `0x32` | `M` | `DMA_WAIT reg, imm` | Stalls issue until DMA channel `reg` completes all pending transactions. | `SPECIFIED` |
| `DMA_SEND` | `0x33` | `M` | `DMA_SEND reg, base, imm` | Pushes tile data over NoC link to neighboring core/cluster (`imm` = target node ID). | `SPECIFIED` |
| `DMA_RECV` | `0x34` | `M` | `DMA_RECV reg, base, imm` | Receives tile data from NoC link into local SRAM (`imm` = source node ID). | `SPECIFIED` |

### 5.5 Synchronization Domain (`DOMAIN_SYNC = 0x4`)

| Mnemonic | Opcode | Format | Syntax | Semantics & Behavior | Status |
| :--- | :---: | :---: | :--- | :--- | :---: |
| `SYNC` | `0x38` | `S` | `SYNC` | Pipeline fence: stalls subsequent instructions until all active Tensor/Vector ops retire. | `CONFORMANT` |
| `BARRIER` | `0x39` | `S` | `BARRIER scope` | Hardware barrier across tile group bitmask `scope[4:0]`. | `SPECIFIED` |
| `SYNC_DMA` | `0x3A` | `S` | `SYNC_DMA` | Memory fence guaranteeing global visibility of all completed DMA writes before compute. | `SPECIFIED` |


# AINeuronX N200 — ISA Instruction Matrix & Architecture Specification
**Version:** 1.0.0-FREEZE  
**Status:** Official / Production (Synced with `RTL/decoder/isa_decoder.sv`)  
**Instruction Width:** 32-bit (Fixed-Length, Little-Endian)  
**Copyright (c) 2026 AINeuronX. All rights reserved.**

---

## 1. General Instruction Format (32-Bit)

All instructions in the N200 architecture have a fixed length of **32 bits** with a 10-bit upper header (`[31:22]`) and 5-bit register addressing (32 registers per register file):

```text
 31    28 27      22 21     17 16     12 11      7 6         0
+--------+----------+---------+---------+---------+-----------+

| DOMAIN |  OPCODE  |   DST   |  SRC0   |  SRC1   |   FLAGS   |
+--------+----------+---------+---------+---------+-----------+
  4 bits    6 bits     5 bits    5 bits    5 bits     7 bits

                                        |<-   IMM [11:0]    ->|
```

### 1.1 Domain Encoding (`DOMAIN [31:28]`)

| Binary Code | Hex | Domain | Execution Unit | Description |
| :--- | :--- | :--- | :--- | :--- |
| `0000` | `0x0` | **SCALAR** | Scalar ALU / Control | Integer arithmetic, control flow, loops, and address management. |
| `0001` | `0x1` | **VECTOR** | Vector SIMD Unit | Activation functions (ReLU, GELU, Softmax), normalization, and scaling. |
| `0010` | `0x2` | **TENSOR** | Systolic Array (2x2–16x16) | Matrix multiplication (GEMM), convolutions, and FP16/FP8 accumulation. |
| `0011` | `0x3` | **DMA** | Asynchronous DMA Engine | Block transfers between DRAM, L2 Cache, and L1 Tile Buffers. |
| `0100` | `0x4` | **SYNC** | Sync & Cluster Controller | Synchronization barriers, semaphores, and multi-chip coordination. |
| `0101`–`1111` | `0x5`–`0xF` | **RESERVED** | — | Reserved for N300–N900 generations. Asserts `illegal_instr = 1`. |

---

## 2. Register File Architecture (32 Registers per Bank)

Each N200 core provides independent register banks addressable via 5 bits (`0` to `31`):

* **Scalar Registers (`S0` – `S31`):** 32 **32-bit** registers (`INT32` / memory addresses). `S0` is hardwired to zero (`0x00000000`).
* **Vector Registers (`V0` – `V31`):** 32 **256-bit** registers (storing 16 `FP16` elements or 32 `FP8` elements).
* **Tensor Registers / Tile Descriptors (`T0` – `T31`):** 32 **128-bit** descriptors pointing to matrix blocks in local L1 memory (`Base_Addr`, `Rows`, `Cols`, `Stride`, `DType`).
* **Special & Control Registers (`C0` – `C31`):** 32 status registers (`PC`, `STATUS`, `CLUSTER_ID`, `TILE_DIM`, `ERR_CODE`, `CYCLE_CNT`).

---

## 3. Data Types and Flags (`FLAGS [6:0]`)

In the **Vector** and **Tensor** domains, field `[6:0]` specifies numerical precision and execution modes:

| Bits `[1:0]` | Data Type (`DTYPE`) | Format | Primary Use |
| :--- | :--- | :--- | :--- |
| `00` | `FP16` | IEEE 754 Half (1-5-10) | Activations, high-precision weights. |
| `01` | `FP8_E4M3` | 1 sign, 4 exp, 3 mantissa | Fast inference, weights, and activations. |
| `10` | `FP8_E5M2` | 1 sign, 5 exp, 2 mantissa | Gradients and high-dynamic-range training. |
| `11` | `INT32` / `FP32` | Standard 32-bit | Internal accumulation without precision loss. |

* **Bit `[2]` (`ACC_EN`):** `1` = Accumulate into destination (`DST += SRC0 * SRC1`), `0` = Overwrite (`DST = SRC0 * SRC1`).
* **Bit `[3]` (`SAT_EN`):** `1` = Saturate on overflow, `0` = Wrap / IEEE Infinity.
* **Bits `[6:4]`:** Reserved (must be `000` in N200 v1.0).

---

## 4. Instruction Matrix by Domain (`OPCODE [27:22]`)

### 4.1 SCALAR Domain (`DOMAIN = 0x0`)

| Mnemonic | Opcode (`[27:22]`) | Syntax | Semantic Operation |
| :--- | :--- | :--- | :--- |
| `S.NOP` | `000000` (`0x00`) | `S.NOP` | No operation (consumes 1 cycle). |
| `S.ADD` | `000001` (`0x01`) | `S.ADD Sd, Ss0, Ss1` | `Sd = Ss0 + Ss1` |
| `S.SUB` | `000010` (`0x02`) | `S.SUB Sd, Ss0, Ss1` | `Sd = Ss0 - Ss1` |
| `S.MUL` | `000011` (`0x03`) | `S.MUL Sd, Ss0, Ss1` | `Sd = (Ss0 * Ss1)[31:0]` |
| `S.ADDI` | `000100` (`0x04`) | `S.ADDI Sd, Ss0, imm12` | `Sd = Ss0 + sign_ext(imm[11:0])` |
| `S.LDW` | `000101` (`0x05`) | `S.LDW Sd, [Ss0 + imm12]` | Load 32-bit word from L1 into `Sd`. |
| `S.STW` | `000110` (`0x06`) | `S.STW dst, [Ss0 + imm12]` | Store 32-bit word from `dst` into L1. |
| `S.BEQ` | `000111` (`0x07`) | `S.BEQ dst, Ss0, imm12` | If `dst == Ss0`, `PC += sign_ext(imm[11:0])` |
| `S.BLT` | `001000` (`0x08`) | `S.BLT dst, Ss0, imm12` | If `dst < Ss0` (signed), `PC += sign_ext(imm[11:0])` |
| `S.JMP` | `001001` (`0x09`) | `S.JMP imm12` | Unconditional `PC`-relative jump (`PC += sign_ext(imm[11:0])`). |
| `S.CSRR` | `001010` (`0x0A`) | `S.CSRR Sd, Cs0` | Read control register `Cs0` into `Sd`. |
| `S.CSRW` | `001011` (`0x0B`) | `S.CSRW Cd, Ss0` | Write `Ss0` into control register `Cd`. |
| `S.HALT` | `111111` (`0x3F`) | `S.HALT` | Halt core execution and notify NeuronOS. |

### 4.2 VECTOR Domain (`DOMAIN = 0x1`)

| Mnemonic | Opcode (`[27:22]`) | Syntax | Semantic Operation |
| :--- | :--- | :--- | :--- |
| `V.ADD` | `000001` (`0x01`) | `V.ADD Vd, Vs0, Vs1, flags` | Element-wise addition (`FP16`/`FP8`). |
| `V.SUB` | `000010` (`0x02`) | `V.SUB Vd, Vs0, Vs1, flags` | Element-wise subtraction (`FP16`/`FP8`). |
| `V.MUL` | `000011` (`0x03`) | `V.MUL Vd, Vs0, Vs1, flags` | Element-wise multiplication. |
| `V.FMA` | `000100` (`0x04`) | `V.FMA Vd, Vs0, Vs1, flags` | `Vd = (Vs0 * Vs1) + Vd` |
| `V.RELU` | `000101` (`0x05`) | `V.RELU Vd, Vs0, flags` | `Vd[i] = max(0.0, Vs0[i])` |
| `V.GELU` | `000110` (`0x06`) | `V.GELU Vd, Vs0, flags` | Element-wise hardware GELU approximation. |
| `V.EXP` | `000111` (`0x07`) | `V.EXP Vd, Vs0, flags` | Fast exponential for Softmax. |
| `V.RSQRT` | `001000` (`0x08`) | `V.RSQRT Vd, Vs0, flags` | Reciprocal square root (`1/sqrt(x)`) for LayerNorm. |
| `V.REDUCE` | `001001` (`0x09`) | `V.REDUCE Sd, Vs0, flags` | Horizontal sum across all lanes of `Vs0` into `Sd`. |
| `V.CVT` | `001010` (`0x0A`) | `V.CVT Vd, Vs0, flags` | Format conversion (`FP16 <-> FP8_E4M3 / E5M2`). |

### 4.3 TENSOR Domain (`DOMAIN = 0x2`) — Systolic Array

| Mnemonic | Opcode (`[27:22]`) | Syntax | Semantic Operation |
| :--- | :--- | :--- | :--- |
| `T.CFG` | `000001` (`0x01`) | `T.CFG Td, Ss0, imm12` | Configure tile descriptor `Td` (dimension and stride). |
| `T.LOAD.A` | `000010` (`0x02`) | `T.LOAD.A Td, [Ss0 + imm12]` | Load activation matrix `A` into north/west systolic buffer. |
| `T.LOAD.B` | `000011` (`0x03`) | `T.LOAD.B Td, [Ss0 + imm12]` | Load weight matrix `B` into local registers of each tile. |
| `T.GEMM` | `000100` (`0x04`) | `T.GEMM Td, Ts0, Ts1, flags` | Execute `Td = Ts0 × Ts1` (+ `Td` if `ACC_EN=1`) on systolic array. |
| `T.STORE` | `000101` (`0x05`) | `T.STORE Td, [Ss0 + imm12]` | Drain accumulated results from tiles into L1 memory. |
| `T.ZERO` | `000110` (`0x06`) | `T.ZERO Td` | Clear internal accumulators of tile `Td` to zero. |
| `T.TRANS` | `000111` (`0x07`) | `T.TRANS Td, Ts0, flags` | Transpose matrix block `Ts0` into `Td`. |

### 4.4 DMA Domain (`DOMAIN = 0x3`)

| Mnemonic | Opcode (`[27:22]`) | Syntax | Semantic Operation |
| :--- | :--- | :--- | :--- |
| `D.COPY.IN` | `000001` (`0x01`) | `D.COPY.IN Td, [Ss0 + imm12]` | Copy `imm12` blocks from DRAM/L2 (`Ss0`) into L1 (`Td`). |
| `D.COPY.OUT` | `000010` (`0x02`) | `D.COPY.OUT Td, [Ss0 + imm12]` | Copy `imm12` blocks from L1 (`Td`) into DRAM/L2 (`Ss0`). |
| `D.PREFETCH` | `000011` (`0x03`) | `D.PREFETCH Ss0, imm12` | Hint to `l1_cache_adaptive` to prefetch data block. |
| `D.FENCE` | `000100` (`0x04`) | `D.FENCE` | Order all pending DMA transfers before proceeding. |

### 4.5 SYNCHRONIZATION Domain (`DOMAIN = 0x4`)

| Mnemonic | Opcode (`[27:22]`) | Syntax | Semantic Operation |
| :--- | :--- | :--- | :--- |
| `Y.WAIT.T` | `000001` (`0x01`) | `Y.WAIT.T` | Stall scalar thread until the Tensor unit completes active GEMM. |
| `Y.WAIT.D` | `000010` (`0x02`) | `Y.WAIT.D imm12` | Wait until the DMA channel specified in `imm12` finishes. |
| `Y.BARRIER` | `000011` (`0x03`) | `Y.BARRIER imm12` | Hardware barrier across all cluster cores (`imm12` = barrier ID). |
| `Y.SIGNAL` | `000100` (`0x04`) | `Y.SIGNAL Ss0, imm12` | Send interrupt/event to `NeuronOS` runtime or another virtual chip. |

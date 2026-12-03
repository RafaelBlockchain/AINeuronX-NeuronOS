# AINeuronX N200 — ISA Instruction Matrix & Architecture Specification
**Version:** 1.0.0-FREEZE  
**Status:** Official / Production (N200 Virtual & RTL Core)  
**Instruction Width:** 32-bit (Fixed-Length, Little-Endian)  
**Copyright (c) 2026 AINeuronX. All rights reserved.**

---

## 1. General Instruction Format (32-Bit)

All instructions in the N200 architecture have a fixed length of **32 bits** and are partitioned into 5 functional domains using the 3 most significant bits (`[31:29]`).

```text
 31   29 28      24 23      18 17      12 11       6 5        0
+-------+----------+----------+----------+----------+----------+

|DOMAIN |  OPCODE  |    RD    |   RS1    |   RS2    | FLAGS/IMM|
+-------+----------+----------+----------+----------+----------+
  3 bits   5 bits     6 bits     6 bits     6 bits     6 bits
```

### 1.1 Domain Encoding (`DOMAIN [31:29]`)

| Binary Code | Hex | Domain | Execution Unit | Description |
| :--- | :--- | :--- | :--- | :--- |
| `000` | `0x0` | **SCALAR** | Scalar ALU / Control | Integer arithmetic, control flow, loops, and address management. |
| `001` | `0x1` | **VECTOR** | Vector SIMD Unit | Activation functions (ReLU, GELU, Softmax), normalization, and scaling. |
| `010` | `0x2` | **TENSOR** | Systolic Array (2x2–16x16) | Matrix multiplication (GEMM), convolutions, and FP16/FP8 accumulation. |
| `011` | `0x3` | **DMA** | Asynchronous DMA Engine | Block transfers between DRAM, L2 Cache, and L1 Tile Buffers. |
| `100` | `0x4` | **SYNC** | Sync & Cluster Controller | Synchronization barriers, semaphores, and multi-chip coordination. |
| `101`–`111` | `0x5`–`0x7` | **RESERVED** | — | Reserved for future generations (N300+). Raises `ERR_ILLEGAL_INST`. |

---

## 2. Register File Architecture

Each N200 core provides independent register banks addressable via 6 bits (`0` to `63`):

* **Scalar Registers (`S0` – `S63`):** 64 **32-bit** registers (`INT32` / memory addresses). `S0` is hardwired to zero (`0x00000000`).
* **Vector Registers (`V0` – `V63`):** 64 **256-bit** registers (storing 16 `FP16` elements or 32 `FP8` elements).
* **Tensor Registers / Tile Descriptors (`T0` – `T63`):** 64 **128-bit** descriptors pointing to matrix blocks in local L1 memory (`Base_Addr`, `Rows`, `Cols`, `Stride`, `DType`).
* **Special & Control Registers (`C0` – `C31`):** 32 status registers (`PC`, `STATUS`, `CLUSTER_ID`, `TILE_DIM`, `ERR_CODE`, `CYCLE_CNT`).

---

## 3. Data Types and Flags (`FLAGS [5:0]`)

In the **Vector** and **Tensor** domains, field `[5:0]` specifies numerical precision and rounding/accumulation modes:

| Bits `[1:0]` | Data Type (`DTYPE`) | Format | Primary Use |
| :--- | :--- | :--- | :--- |
| `00` | `FP16` | IEEE 754 Half (1-5-10) | Activations, high-precision weights. |
| `01` | `FP8_E4M3` | 1 sign, 4 exp, 3 mantissa | Fast inference, weights, and activations. |
| `10` | `FP8_E5M2` | 1 sign, 5 exp, 2 mantissa | Gradients and high-dynamic-range training. |
| `11` | `INT32` / `FP32` | Standard 32-bit | Internal accumulation without precision loss. |

* **Bit `[2]` (`ACC_EN`):** `1` = Accumulate into destination (`RD += RS1 * RS2`), `0` = Overwrite destination (`RD = RS1 * RS2`).
* **Bit `[3]` (`SAT_EN`):** `1` = Saturate on overflow, `0` = Wrap / IEEE Infinity.
* **Bits `[5:4]`:** Reserved (must be set to `00` in v1.0).

---

## 4. Instruction Matrix by Domain

### 4.1 SCALAR Domain (`DOMAIN = 000`)

| Mnemonic | Opcode (`[28:24]`) | Syntax | Semantic Operation | Latency (Cycles) |
| :--- | :--- | :--- | :--- | :--- |
| `S.NOP` | `00000` (`0x00`) | `S.NOP` | No operation (consumes 1 cycle). | 1 |
| `S.ADD` | `00001` (`0x01`) | `S.ADD Sd, Ss1, Ss2` | `Sd = Ss1 + Ss2` | 1 |
| `S.SUB` | `00010` (`0x02`) | `S.SUB Sd, Ss1, Ss2` | `Sd = Ss1 - Ss2` | 1 |
| `S.MUL` | `00011` (`0x03`) | `S.MUL Sd, Ss1, Ss2` | `Sd = (Ss1 * Ss2)[31:0]` | 2 |
| `S.ADDI` | `00100` (`0x04`) | `S.ADDI Sd, Ss1, imm12` | `Sd = Ss1 + sign_ext(imm12)` (uses `[11:0]`) | 1 |
| `S.LDW` | `00101` (`0x05`) | `S.LDW Sd, [Ss1 + imm6]` | Load 32-bit word from L1 into `Sd`. | 2 |
| `S.STW` | `00110` (`0x06`) | `S.STW Ss2, [Ss1 + imm6]` | Store 32-bit word from `Ss2` into L1. | 2 |
| `S.BEQ` | `00111` (`0x07`) | `S.BEQ Ss1, Ss2, offset` | If `Ss1 == Ss2`, `PC += offset` | 1 |
| `S.BLT` | `01000` (`0x08`) | `S.BLT Ss1, Ss2, offset` | If `Ss1 < Ss2` (signed), `PC += offset` | 1 |
| `S.JMP` | `01001` (`0x09`) | `S.JMP target` | Unconditional `PC`-relative jump. | 1 |
| `S.CSRR` | `01010` (`0x0A`) | `S.CSRR Sd, Cs1` | Read control register `Cs1` into `Sd`. | 1 |
| `S.CSRW` | `01011` (`0x0B`) | `S.CSRW Cd, Ss1` | Write `Ss1` into control register `Cd`. | 1 |
| `S.HALT` | `11111` (`0x1F`) | `S.HALT` | Halt core execution and notify NeuronOS. | 1 |

---

### 4.2 VECTOR Domain (`DOMAIN = 001`)

| Mnemonic | Opcode (`[28:24]`) | Syntax | Semantic Operation | Latency (Cycles) |
| :--- | :--- | :--- | :--- | :--- |
| `V.ADD` | `00001` (`0x01`) | `V.ADD Vd, Vs1, Vs2, flags` | Element-wise addition (`FP16`/`FP8`). | 2 |
| `V.SUB` | `00010` (`0x02`) | `V.SUB Vd, Vs1, Vs2, flags` | Element-wise subtraction (`FP16`/`FP8`). | 2 |
| `V.MUL` | `00011` (`0x03`) | `V.MUL Vd, Vs1, Vs2, flags` | Element-wise multiplication. | 2 |
| `V.FMA` | `00100` (`0x04`) | `V.FMA Vd, Vs1, Vs2, flags` | `Vd = (Vs1 * Vs2) + Vd` | 3 |
| `V.RELU` | `00101` (`0x05`) | `V.RELU Vd, Vs1, flags` | `Vd[i] = max(0.0, Vs1[i])` | 1 |
| `V.GELU` | `00110` (`0x06`) | `V.GELU Vd, Vs1, flags` | Element-wise hardware GELU approximation. | 4 |
| `V.EXP` | `00111` (`0x07`) | `V.EXP Vd, Vs1, flags` | Fast exponential for Softmax. | 4 |
| `V.RSQRT` | `01000` (`0x08`) | `V.RSQRT Vd, Vs1, flags` | Reciprocal square root (`1/sqrt(x)`) for LayerNorm. | 4 |
| `V.REDUCE` | `01001` (`0x09`) | `V.REDUCE Sd, Vs1, flags` | Horizontal sum across all lanes of `Vs1` into `Sd`. | 3 |
| `V.CVT` | `01010` (`0x0A`) | `V.CVT Vd, Vs1, flags` | Format conversion (`FP16 <-> FP8_E4M3 / E5M2`). | 2 |

---

### 4.3 TENSOR Domain (`DOMAIN = 010`) — Systolic Array

Tensor instructions operate on configured systolic arrays (`2x2`, `4x4`, `8x8`, or `16x16`) with output retention under backpressure.

| Mnemonic | Opcode (`[28:24]`) | Syntax | Semantic Operation | Base Latency |
| :--- | :--- | :--- | :--- | :--- |
| `T.CFG` | `00001` (`0x01`) | `T.CFG Td, Ss1, Ss2` | Configure tile descriptor `Td` (dimension and stride). | 1 |
| `T.LOAD.A` | `00010` (`0x02`) | `T.LOAD.A Td, [Ss1], flags` | Load activation matrix `A` into north/west systolic buffer. | 4 + N |
| `T.LOAD.B` | `00011` (`0x03`) | `T.LOAD.B Td, [Ss1], flags` | Load weight matrix `B` into local registers of each tile. | 4 + N |
| `T.GEMM` | `00100` (`0x04`) | `T.GEMM Td, Ts1, Ts2, flags` | Execute `Td = Ts1 × Ts2` (+ `Td` if `ACC_EN=1`) on systolic array. | N + 2*Dim |
| `T.STORE` | `00101` (`0x05`) | `T.STORE [Ss1], Ts2, flags` | Drain accumulated results from tiles into L1 memory. | 4 + N |
| `T.ZERO` | `00110` (`0x06`) | `T.ZERO Td` | Clear internal accumulators of tile `Td` to zero. | 1 |
| `T.TRANS` | `00111` (`0x07`) | `T.TRANS Td, Ts1, flags` | Transpose matrix block `Ts1` into `Td`. | Dim |

*(Note: `Dim` corresponds to the active systolic array width: 2, 4, 8, or 16).*

---

### 4.4 DMA Domain (`DOMAIN = 011`)

Enables asynchronous background data movement while the systolic array executes compute workloads.

| Mnemonic | Opcode (`[28:24]`) | Syntax | Semantic Operation |
| :--- | :--- | :--- | :--- |
| `D.COPY.IN` | `00001` (`0x01`) | `D.COPY.IN Td, [Ss1], Ss2` | Copy `Ss2` bytes from DRAM/L2 (`Ss1`) into L1 (`Td`). |
| `D.COPY.OUT` | `00010` (`0x02`) | `D.COPY.OUT [Ss1], Ts2, Ss2` | Copy `Ss2` bytes from L1 (`Ts2`) into DRAM/L2 (`Ss1`). |
| `D.PREFETCH` | `00011` (`0x03`) | `D.PREFETCH [Ss1], Ss2` | Hint to `l1_cache_adaptive` to prefetch data block. |
| `D.FENCE` | `00100` (`0x04`) | `D.FENCE` | Order all pending DMA transfers before proceeding. |

---

### 4.5 SYNCHRONIZATION Domain (`DOMAIN = 100`)

Coordinates multiple cores, clusters, or concurrent N200 virtual instances.

| Mnemonic | Opcode (`[28:24]`) | Syntax | Semantic Operation |
| :--- | :--- | :--- | :--- |
| `Y.WAIT.T` | `00001` (`0x01`) | `Y.WAIT.T` | Stall scalar thread until the Tensor unit completes the active GEMM. |
| `Y.WAIT.D` | `00010` (`0x02`) | `Y.WAIT.D imm6` | Wait until the DMA channel specified in `imm6` finishes. |
| `Y.BARRIER` | `00011` (`0x03`) | `Y.BARRIER imm6` | Hardware barrier across all cores in the cluster (`imm6` = barrier ID). |
| `Y.SIGNAL` | `00100` (`0x04`) | `Y.SIGNAL Ss1, imm6` | Send interrupt/event to `NeuronOS` runtime or another virtual chip. |

---

## 5. Compliance and Exception Rules (v1.0)

To be certified as **AINeuronX N200 v1.0 Compliant**, any implementation (SystemVerilog RTL, C++/Rust Emulator, or FPGA accelerator) must satisfy:

1. **Bit-Exact Differential Compliance:** For any valid instruction sequence, the final state of all register banks (`S`, `V`, `T`) and L1 memory must match bit-for-bit between the reference model (`isa_decoder.sv`) and the emulation engine (`n200-emu`).
2. **Exception Handling (`ERR_CODE`):**
   * `0x01` (`ERR_ILLEGAL_INST`): Reserved domain (`101`–`111`), undefined opcode, or non-zero reserved bits.
   * `0x02` (`ERR_UNALIGNED_MEM`): L1/DMA memory access not aligned to 16 bytes during Tensor/Vector operations.
   * `0x03` (`ERR_TILE_OVERFLOW`): Requested tile dimension exceeds the licensed instance limit (`2x2` to `16x16`).
   * `0x04` (`ERR_DMA_TIMEOUT`): External transfer channel fault or timeout.
   

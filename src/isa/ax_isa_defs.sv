// ============================================================================
// AINeuronX N200 — ISA Definitions & Instruction Encoding (v1.0.0-FREEZE)
// File: src/isa/ax_isa_defs.sv
// Copyright (c) 2026 AINeuronX. All rights reserved.
// ============================================================================

`ifndef AX_ISA_DEFS_SV
`define AX_ISA_DEFS_SV

package ax_isa_pkg;

  // Instruction Bit-Field Slices (32-bit fixed width)
  localparam int INST_WIDTH     = 32;
  localparam int DOMAIN_MSB     = 31;
  localparam int DOMAIN_LSB     = 29;
  localparam int OPCODE_MSB     = 28;
  localparam int OPCODE_LSB     = 24;
  localparam int RD_MSB         = 23;
  localparam int RD_LSB         = 18;
  localparam int RS1_MSB        = 17;
  localparam int RS1_LSB        = 12;
  localparam int RS2_MSB        = 11;
  localparam int RS2_LSB        = 6;
  localparam int FLAGS_MSB      = 5;
  localparam int FLAGS_LSB      = 0;

  // 1. Functional Domains [31:29]
  typedef enum logic [2:0] {
    DOM_SCALAR   = 3'b000, // 0x0: Scalar ALU & Control
    DOM_VECTOR   = 3'b001, // 0x1: Vector SIMD Unit
    DOM_TENSOR   = 3'b010, // 0x2: Systolic Array (2x2 - 16x16)
    DOM_DMA      = 3'b011, // 0x3: Asynchronous DMA Engine
    DOM_SYNC     = 3'b100, // 0x4: Synchronization & Cluster Control
    DOM_RESV_5   = 3'b101, // 0x5: Reserved (N300+)
    DOM_RESV_6   = 3'b110, // 0x6: Reserved (N300+)
    DOM_RESV_7   = 3'b111  // 0x7: Reserved (N300+)
  } ax_domain_e;

  // 2. Data Types [1:0] in FLAGS
  typedef enum logic [1:0] {
    DTYPE_FP16     = 2'b00, // IEEE 754 Half-Precision (1-5-10)
    DTYPE_FP8_E4M3 = 2'b01, // FP8 E4M3 (Weights/Activations)
    DTYPE_FP8_E5M2 = 2'b10, // FP8 E5M2 (Gradients)
    DTYPE_INT32    = 2'b11  // INT32 / FP32 Accumulation
  } ax_dtype_e;

  // Flag Bit Positions
  localparam int FLAG_ACC_EN_BIT = 2;
  localparam int FLAG_SAT_EN_BIT = 3;

  // 3. Opcodes [28:24] per Domain
  // 3.1 SCALAR Opcodes (DOM_SCALAR)
  typedef enum logic [4:0] {
    OP_S_NOP   = 5'b00000, // 0x00
    OP_S_ADD   = 5'b00001, // 0x01
    OP_S_SUB   = 5'b00010, // 0x02
    OP_S_MUL   = 5'b00011, // 0x03
    OP_S_ADDI  = 5'b00100, // 0x04
    OP_S_LDW   = 5'b00101, // 0x05
    OP_S_STW   = 5'b00110, // 0x06
    OP_S_BEQ   = 5'b00111, // 0x07
    OP_S_BLT   = 5'b01000, // 0x08
    OP_S_JMP   = 5'b01001, // 0x09
    OP_S_CSRR  = 5'b01010, // 0x0A
    OP_S_CSRW  = 5'b01011, // 0x0B
    OP_S_HALT  = 5'b11111  // 0x1F
  } ax_op_scalar_e;

  // 3.2 VECTOR Opcodes (DOM_VECTOR)
  typedef enum logic [4:0] {
    OP_V_ADD    = 5'b00001, // 0x01
    OP_V_SUB    = 5'b00010, // 0x02
    OP_V_MUL    = 5'b00011, // 0x03
    OP_V_FMA    = 5'b00100, // 0x04
    OP_V_RELU   = 5'b00101, // 0x05
    OP_V_GELU   = 5'b00110, // 0x06
    OP_V_EXP    = 5'b00111, // 0x07
    OP_V_RSQRT  = 5'b01000, // 0x08
    OP_V_REDUCE = 5'b01001, // 0x09
    OP_V_CVT    = 5'b01010  // 0x0A
  } ax_op_vector_e;

  // 3.3 TENSOR Opcodes (DOM_TENSOR)
  typedef enum logic [4:0] {
    OP_T_CFG    = 5'b00001, // 0x01
    OP_T_LOAD_A = 5'b00010, // 0x02
    OP_T_LOAD_B = 5'b00011, // 0x03
    OP_T_GEMM   = 5'b00100, // 0x04
    OP_T_STORE  = 5'b00101, // 0x05
    OP_T_ZERO   = 5'b00110, // 0x06
    OP_T_TRANS  = 5'b00111  // 0x07
  } ax_op_tensor_e;

  // 3.4 DMA Opcodes (DOM_DMA)
  typedef enum logic [4:0] {
    OP_D_COPY_IN  = 5'b00001, // 0x01
    OP_D_COPY_OUT = 5'b00010, // 0x02
    OP_D_PREFETCH = 5'b00011, // 0x03
    OP_D_FENCE    = 5'b00100  // 0x04
  } ax_op_dma_e;

  // 3.5 SYNC Opcodes (DOM_SYNC)
  typedef enum logic [4:0] {
    OP_Y_WAIT_T  = 5'b00001, // 0x01
    OP_Y_WAIT_D  = 5'b00010, // 0x02
    OP_Y_BARRIER = 5'b00011, // 0x03
    OP_Y_SIGNAL  = 5'b00100  // 0x04
  } ax_op_sync_e;

  // 4. Exception Error Codes (ERR_CODE)
  typedef enum logic [7:0] {
    ERR_NONE          = 8'h00,
    ERR_ILLEGAL_INST  = 8'h01,
    ERR_UNALIGNED_MEM = 8'h02,
    ERR_TILE_OVERFLOW = 8'h03,
    ERR_DMA_TIMEOUT   = 8'h04
  } ax_err_code_e;

  // Decoded Instruction Struct
  typedef struct packed {
    ax_domain_e  domain;
    logic [4:0]  opcode;
    logic [5:0]  rd;
    logic [5:0]  rs1;
    logic [5:0]  rs2;
    logic [5:0]  flags_imm;
  } ax_inst_t;

endpackage

`endif // AX_ISA_DEFS_SV

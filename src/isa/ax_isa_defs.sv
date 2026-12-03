// ============================================================================
// AINeuronX N200 — ISA Definitions & Instruction Encoding (v1.0.0-FREEZE)
// File: src/isa/ax_isa_defs.sv
// Synced 1:1 with RTL/decoder/isa_decoder.sv
// Copyright (c) 2026 AINeuronX. All rights reserved.
// ============================================================================

`ifndef AX_ISA_DEFS_SV
`define AX_ISA_DEFS_SV

package ax_isa_pkg;

  // Instruction Bit-Field Slices (Matches isa_decoder.sv)
  localparam int INST_WIDTH   = 32;
  localparam int DOMAIN_MSB   = 31;
  localparam int DOMAIN_LSB   = 28; // 4 bits
  localparam int OPCODE_MSB   = 27;
  localparam int OPCODE_LSB   = 22; // 6 bits
  localparam int DST_MSB      = 21;
  localparam int DST_LSB      = 17; // 5 bits (32 regs)
  localparam int SRC0_MSB     = 16;
  localparam int SRC0_LSB     = 12; // 5 bits (32 regs)
  localparam int SRC1_MSB     = 11;
  localparam int SRC1_LSB     = 7;  // 5 bits (32 regs)
  localparam int FLAGS_MSB    = 6;
  localparam int FLAGS_LSB    = 0;  // 7 bits
  localparam int IMM_MSB      = 11;
  localparam int IMM_LSB      = 0;  // 12 bits

  // 1. Functional Domains [31:28] (4 bits: 0x0..0x4 legal in N200)
  typedef enum logic [3:0] {
    DOM_SCALAR = 4'h0,
    DOM_VECTOR = 4'h1,
    DOM_TENSOR = 4'h2,
    DOM_DMA    = 4'h3,
    DOM_SYNC   = 4'h4
    // 4'h5 .. 4'hF reserved for N300-N900
  } ax_domain_e;

  // 2. Data Types [1:0] in FLAGS
  typedef enum logic [1:0] {
    DTYPE_FP16     = 2'b00,
    DTYPE_FP8_E4M3 = 2'b01,
    DTYPE_FP8_E5M2 = 2'b10,
    DTYPE_INT32    = 2'b11
  } ax_dtype_e;

  localparam int FLAG_ACC_EN_BIT = 2;
  localparam int FLAG_SAT_EN_BIT = 3;

  // 3. Opcodes [27:22] (6 bits per Domain)
  typedef enum logic [5:0] {
    OP_S_NOP   = 6'h00,
    OP_S_ADD   = 6'h01,
    OP_S_SUB   = 6'h02,
    OP_S_MUL   = 6'h03,
    OP_S_ADDI  = 6'h04,
    OP_S_LDW   = 6'h05,
    OP_S_STW   = 6'h06,
    OP_S_BEQ   = 6'h07,
    OP_S_BLT   = 6'h08,
    OP_S_JMP   = 6'h09,
    OP_S_CSRR  = 6'h0A,
    OP_S_CSRW  = 6'h0B,
    OP_S_HALT  = 6'h3F
  } ax_op_scalar_e;

  typedef enum logic [5:0] {
    OP_V_ADD    = 6'h01,
    OP_V_SUB    = 6'h02,
    OP_V_MUL    = 6'h03,
    OP_V_FMA    = 6'h04,
    OP_V_RELU   = 6'h05,
    OP_V_GELU   = 6'h06,
    OP_V_EXP    = 6'h07,
    OP_V_RSQRT  = 6'h08,
    OP_V_REDUCE = 6'h09,
    OP_V_CVT    = 6'h0A
  } ax_op_vector_e;

  typedef enum logic [5:0] {
    OP_T_CFG    = 6'h01,
    OP_T_LOAD_A = 6'h02,
    OP_T_LOAD_B = 6'h03,
    OP_T_GEMM   = 6'h04,
    OP_T_STORE  = 6'h05,
    OP_T_ZERO   = 6'h06,
    OP_T_TRANS  = 6'h07
  } ax_op_tensor_e;

  typedef enum logic [5:0] {
    OP_D_COPY_IN  = 6'h01,
    OP_D_COPY_OUT = 6'h02,
    OP_D_PREFETCH = 6'h03,
    OP_D_FENCE    = 6'h04
  } ax_op_dma_e;

  typedef enum logic [5:0] {
    OP_Y_WAIT_T  = 6'h01,
    OP_Y_WAIT_D  = 6'h02,
    OP_Y_BARRIER = 6'h03,
    OP_Y_SIGNAL  = 6'h04
  } ax_op_sync_e;

endpackage

`endif // AX_ISA_DEFS_SV

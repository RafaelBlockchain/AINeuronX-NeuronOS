`ifndef AX_INSTRUCTION_SV
`define AX_INSTRUCTION_SV

import ax_isa_defs::*;

// Estructura canonica unificada de 32 bits (N200 ISA v1)
typedef struct packed {
    logic [3:0]  domain;   // [31:28] Dominio: Scalar, Vector, Tensor, DMA, Sync
    logic [5:0]  opcode;   // [27:22] Codigo de operacion (hasta 64 por dominio)
    logic [21:0] payload;  // [21:0]  Operandos (Registros / Flags / Inmediato)
} ax_instr_t;

// Funciones auxiliares sintetizables para leer los subcampos del payload
function automatic logic [4:0] ax_get_dst(input ax_instr_t instr);
    return instr.payload[21:17];
endfunction

function automatic logic [4:0] ax_get_src0(input ax_instr_t instr);
    return instr.payload[16:12];
endfunction

function automatic logic [4:0] ax_get_src1(input ax_instr_t instr);
    return instr.payload[11:7];
endfunction

function automatic logic [6:0] ax_get_flags(input ax_instr_t instr);
    return instr.payload[6:0];
endfunction

function automatic logic [11:0] ax_get_imm(input ax_instr_t instr);
    return instr.payload[11:0];
endfunction

`endif

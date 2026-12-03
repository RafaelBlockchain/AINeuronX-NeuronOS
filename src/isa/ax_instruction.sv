`ifndef AX_INSTRUCTION_SV
`define AX_INSTRUCTION_SV

// Estructura canonica unificada de 32 bits (N200 ISA v1)
typedef struct packed {
    logic [3:0]  domain;   // [31:28] Dominio: Scalar, Vector, Tensor, DMA, Sync
    logic [5:0]  opcode;   // [27:22] Codigo de operacion (hasta 64 por dominio)
    logic [21:0] payload;  // [21:0]  Operandos (Registros / Flags / Inmediato)
} ax_instr_t;

// Funciones auxiliares sintetizables (operan sobre payload[21:0] sin bits sin usar)
function automatic logic [4:0] ax_get_dst(input logic [21:0] payload);
    return payload[21:17];
endfunction

function automatic logic [4:0] ax_get_src0(input logic [21:0] payload);
    return payload[16:12];
endfunction

function automatic logic [4:0] ax_get_src1(input logic [21:0] payload);
    return payload[11:7];
endfunction

function automatic logic [6:0] ax_get_flags(input logic [21:0] payload);
    return payload[6:0];
endfunction

function automatic logic [11:0] ax_get_imm(input logic [21:0] payload);
    return payload[11:0];
endfunction

`endif

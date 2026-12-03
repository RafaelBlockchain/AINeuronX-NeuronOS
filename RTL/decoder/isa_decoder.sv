module isa_decoder (
    input  logic [31:0] instr,
    output logic [3:0]  domain,
    output logic [5:0]  opcode,
    output logic [4:0]  dst,
    output logic [4:0]  src0,
    output logic [4:0]  src1,
    output logic [6:0]  flags,
    output logic [11:0] imm,
    output logic        illegal_instr
);

    // 1. Cabecera fija (10 bits superiores)
    assign domain = instr[31:28];
    assign opcode = instr[27:22];

    // 2. Extracción de registros de 5 bits (32 registros por archivo)
    assign dst    = instr[21:17];
    assign src0   = instr[16:12];
    assign src1   = instr[11:7];
    assign flags  = instr[6:0];

    // 3. Inmediato extendido de 12 bits para Memoria, DMA y Saltos
    assign imm    = instr[11:0];

    // 4. Validación básica de dominios legales en N200 (0x0 a 0x4)
    always_comb begin
        illegal_instr = 1'b0;
        if (domain > 4'h4) begin
            illegal_instr = 1'b1; // Dominios 0x5..0xF reservados para N300
        end
    end

endmodule

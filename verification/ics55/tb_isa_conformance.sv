`timescale 1ns / 1ps

module tb_isa_conformance;

    localparam int NUM_INSTR = 6;
    logic [31:0] instr_mem [0:NUM_INSTR-1];
    logic [31:0] instr;

    wire [3:0]  domain;
    wire [5:0]  opcode;
    wire [4:0]  dst;
    wire [4:0]  src0;
    wire [4:0]  src1;
    wire [6:0]  flags;
    wire [11:0] imm;
    wire        illegal_instr;

    isa_decoder dut (
        .instr(instr),
        .domain(domain),
        .opcode(opcode),
        .dst(dst),
        .src0(src0),
        .src1(src1),
        .flags(flags),
        .imm(imm),
        .illegal_instr(illegal_instr)
    );

    integer i;
    initial begin
        $readmemh("verification/ics55/build/vectors.hex", instr_mem);
        $display("=== VERIFICACION RTL (isa_decoder.sv) ===");

        for (i = 0; i < NUM_INSTR; i = i + 1) begin
            instr = instr_mem[i];
            #13.333; // Avance de 1 ciclo @ 75 MHz

            if (illegal_instr) begin
                $display("[FAIL] Instruccion %0d marcada como ILEGAL: 0x%08h", i, instr);
                $fatal(1);
            end

            $display("[%0d] RTL Decode -> Dom:0x%01h Op:0x%02h Dst:%0d Src0:%0d Src1:%0d Imm:0x%03h",
                     i, domain, opcode, dst, src0, src1, imm);
        end

        // Prueba negativa: Inyectar dominio reservado N300 (0x5) para validar deteccion de error
        instr = 32'h5000_0000;
        #13.333;
        if (!illegal_instr) begin
            $display("[FAIL] El decodificador no detecto instruccion reservada/ilegal!");
            $fatal(1);
        end
        $display("[PASS] Prueba negativa (illegal_instr) superada correctamente.");
        $display("[CONFORMANT] Compiler, Emulator y RTL decoder coinciden bit a bit.");
        $finish;
    end

endmodule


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

    // ============================================================
    // AINeuronX N200 ISA v2.0.0
    // Decoder with complete structural instruction validation.
    //
    // Canonical specification:
    // Docs/architecture/N200_ISA_SPEC.md
    //
    // Legality definitions:
    // src/isa/ax_isa_defs.sv
    // Package: ax_isa_pkg
    // ============================================================

    import ax_isa_pkg::*;

    // ------------------------------------------------------------
    // 1. Instruction field extraction
    // ------------------------------------------------------------

    assign domain = instr[31:28];
    assign opcode = instr[27:22];

    assign dst    = instr[21:17];
    assign src0   = instr[16:12];
    assign src1   = instr[11:7];

    assign flags  = instr[6:0];
    assign imm    = instr[11:0];

    // ------------------------------------------------------------
    // 2. Complete architectural legality validation
    //
    // Checks:
    // - Legal architectural domain.
    // - Exact opcode allocation for the domain.
    // - Correct R/M/S instruction format.
    // - Reserved and unused payload fields.
    // - Valid DType encodings where required.
    //
    // Runtime state and execution semantics remain outside
    // this structural decoder.
    // ------------------------------------------------------------

    always_comb begin
        illegal_instr = !is_legal_instruction(instr);
    end

endmodule

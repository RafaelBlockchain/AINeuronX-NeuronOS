
`timescale 1ns / 1ps

module tb_isa_conformance;

    logic [31:0] instr;

    wire [3:0]  domain;
    wire [5:0]  opcode;
    wire [4:0]  dst;
    wire [4:0]  src0;
    wire [4:0]  src1;
    wire [6:0]  flags;
    wire [11:0] imm;
    wire        illegal_instr;

    logic [3:0] domain_value;
    logic [5:0] opcode_value;
    logic expected_legal;

    integer domain_index;
    integer opcode_index;
    integer legal_count;
    integer illegal_count;
    integer structural_test_count;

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

    // ============================================================
    // Independent architectural opcode legality oracle.
    // ============================================================

    function automatic logic expected_legal_opcode(
        input logic [3:0] test_domain,
        input logic [5:0] test_opcode
    );

        begin
            expected_legal_opcode = 1'b0;

            case (test_domain)

                4'h0: begin
                    case (test_opcode)
                        6'h00, 6'h01, 6'h02, 6'h03:
                            expected_legal_opcode = 1'b1;
                        default:
                            expected_legal_opcode = 1'b0;
                    endcase
                end

                4'h1: begin
                    case (test_opcode)
                        6'h10, 6'h11, 6'h12,
                        6'h13, 6'h14, 6'h15:
                            expected_legal_opcode = 1'b1;
                        default:
                            expected_legal_opcode = 1'b0;
                    endcase
                end

                4'h2: begin
                    case (test_opcode)
                        6'h20, 6'h21, 6'h22,
                        6'h23, 6'h24:
                            expected_legal_opcode = 1'b1;
                        default:
                            expected_legal_opcode = 1'b0;
                    endcase
                end

                4'h3: begin
                    case (test_opcode)
                        6'h30, 6'h31, 6'h32,
                        6'h33, 6'h34:
                            expected_legal_opcode = 1'b1;
                        default:
                            expected_legal_opcode = 1'b0;
                    endcase
                end

                4'h4: begin
                    case (test_opcode)
                        6'h38, 6'h39, 6'h3A:
                            expected_legal_opcode = 1'b1;
                        default:
                            expected_legal_opcode = 1'b0;
                    endcase
                end

                default:
                    expected_legal_opcode = 1'b0;

            endcase
        end

    endfunction

    // ============================================================
    // Structural rejection helper.
    // ============================================================

    task automatic expect_illegal(
        input logic [31:0] test_instruction,
        input string test_name
    );
        begin
            instr = test_instruction;
            #1;

            if (illegal_instr !== 1'b1) begin
                $display(
                    "[FAIL] Structural test accepted illegal instruction: %s",
                    test_name
                );
                $display(
                    "[FAIL] Instruction=0x%08h",
                    test_instruction
                );
                $fatal(1);
            end

            structural_test_count = structural_test_count + 1;

            $display("[PASS] Rejected: %s", test_name);
        end
    endtask

    // ============================================================
    // Test execution.
    // ============================================================

    initial begin

        instr = 32'b0;
        domain_value = 4'b0;
        opcode_value = 6'b0;
        expected_legal = 1'b0;

        legal_count = 0;
        illegal_count = 0;
        structural_test_count = 0;

        $display("==============================================");
        $display(" AINeuronX N200 ISA v2.0.0");
        $display(" RTL DECODER LEGALITY CONFORMANCE");
        $display("==============================================");

        // --------------------------------------------------------
        // TEST 1:
        // Exhaustive domain/opcode legality matrix.
        // 16 domains x 64 opcodes = 1024 combinations.
        // Payload is zero to isolate header legality.
        // --------------------------------------------------------

        $display("[TEST 1] Exhaustive domain/opcode matrix");

        for (domain_index = 0;
             domain_index < 16;
             domain_index = domain_index + 1) begin

            for (opcode_index = 0;
                 opcode_index < 64;
                 opcode_index = opcode_index + 1) begin

                domain_value = domain_index;
                opcode_value = opcode_index;

                instr = {
                    domain_value,
                    opcode_value,
                    22'b0
                };

                #1;

                expected_legal = expected_legal_opcode(
                    domain_value,
                    opcode_value
                );

                if (illegal_instr !== !expected_legal) begin

                    $display(
                        "[FAIL] Domain=0x%01h Opcode=0x%02h ExpectedLegal=%0b ActualIllegal=%0b",
                        domain_value,
                        opcode_value,
                        expected_legal,
                        illegal_instr
                    );

                    $fatal(1);

                end

                if (expected_legal)
                    legal_count = legal_count + 1;
                else
                    illegal_count = illegal_count + 1;

            end
        end

        $display(
            "[PASS] Exhaustive matrix: %0d legal, %0d illegal",
            legal_count,
            illegal_count
        );

        // --------------------------------------------------------
        // TEST 2:
        // Reserved domains must always be illegal.
        // --------------------------------------------------------

        $display("[TEST 2] Reserved domain validation");

        for (domain_index = 5;
             domain_index < 16;
             domain_index = domain_index + 1) begin

            domain_value = domain_index;
            opcode_value = 6'h00;

            instr = {
                domain_value,
                opcode_value,
                22'b0
            };

            #1;

            if (illegal_instr !== 1'b1) begin
                $display(
                    "[FAIL] Reserved domain accepted: 0x%01h",
                    domain_value
                );
                $fatal(1);
            end

        end

        $display("[PASS] Reserved domains rejected");

        // --------------------------------------------------------
        // TEST 3:
        // Cross-domain and unassigned opcode rejection.
        // --------------------------------------------------------

        $display("[TEST 3] Cross-domain opcode rejection");

        instr = {4'h0, 6'h12, 22'b0};
        #1;
        if (illegal_instr !== 1'b1)
            $fatal(1, "Vector opcode accepted in scalar domain");

        instr = {4'h1, 6'h01, 22'b0};
        #1;
        if (illegal_instr !== 1'b1)
            $fatal(1, "Scalar opcode accepted in vector domain");

        instr = {4'h3, 6'h35, 22'b0};
        #1;
        if (illegal_instr !== 1'b1)
            $fatal(1, "Unassigned DMA opcode accepted");

        instr = {4'h4, 6'h3B, 22'b0};
        #1;
        if (illegal_instr !== 1'b1)
            $fatal(1, "Unassigned synchronization opcode accepted");

        $display("[PASS] Cross-domain and unassigned opcodes rejected");

        // --------------------------------------------------------
        // TEST 4:
        // Valid instruction field extraction.
        //
        // V_ADD uses DTYPE_INT16 = 3'b001.
        // FLAGS[6:3] remain zero.
        // --------------------------------------------------------

        $display("[TEST 4] Instruction field extraction");

        instr = {
            4'h1,
            6'h12,
            5'd17,
            5'd9,
            5'd7,
            7'h01
        };

        #1;

        if (domain !== 4'h1)
            $fatal(1, "Incorrect domain extraction");

        if (opcode !== 6'h12)
            $fatal(1, "Incorrect opcode extraction");

        if (dst !== 5'd17)
            $fatal(1, "Incorrect destination extraction");

        if (src0 !== 5'd9)
            $fatal(1, "Incorrect source 0 extraction");

        if (src1 !== 5'd7)
            $fatal(1, "Incorrect source 1 extraction");

        if (flags !== 7'h01)
            $fatal(1, "Incorrect flags extraction");

        if (imm !== 12'h381)
            $fatal(1, "Incorrect immediate extraction");

        if (illegal_instr !== 1'b0)
            $fatal(1, "Valid V_ADD instruction marked illegal");

        $display("[PASS] Instruction fields extracted correctly");

        // --------------------------------------------------------
        // TEST 5:
        // Full structural legality validation.
        // Rules match ax_isa_pkg::is_legal_instruction().
        // --------------------------------------------------------

        $display("[TEST 5] Structural instruction validation");

        // SC_NOP requires all payload bits to be zero.
        expect_illegal(
            {4'h0, 6'h00, 5'd1, 17'b0},
            "SC_NOP with nonzero destination"
        );

        // SC_ADD and SC_SUB require FLAGS to be zero.
        expect_illegal(
            {4'h0, 6'h01, 5'd1, 5'd2, 5'd3, 7'h01},
            "SC_ADD with nonzero flags"
        );

        // V_REDUCE requires src1 to be zero and a valid dtype.
        expect_illegal(
            {4'h1, 6'h15, 5'd1, 5'd2, 5'd1, 7'h00},
            "V_REDUCE with nonzero src1"
        );

        // Vector arithmetic requires a valid dtype in FLAGS[2:0].
        expect_illegal(
            {4'h1, 6'h12, 5'd1, 5'd2, 5'd3, 7'h05},
            "V_ADD with reserved dtype"
        );

        // DMA_WAIT requires the base field [16:12] to be zero.
        expect_illegal(
            {4'h3, 6'h32, 5'd1, 5'd1, 12'h001},
            "DMA_WAIT with nonzero base"
        );

        // SYNC and SYNC_DMA require all payload bits to be zero.
        expect_illegal(
            {4'h4, 6'h38, 5'd1, 5'd0, 12'h000},
            "SYNC with nonzero scope"
        );

        // BARRIER requires condition and immediate fields to be zero.
        // Scope [21:17] is not constrained by the current RTL package.
        expect_illegal(
            {4'h4, 6'h39, 5'd0, 5'd1, 12'h000},
            "BARRIER with nonzero condition"
        );

        $display(
            "[PASS] Structural rejection tests: %0d",
            structural_test_count
        );

        // --------------------------------------------------------
        // FINAL REPORT
        // --------------------------------------------------------

        $display("==============================================");
        $display(" RTL DECODER TESTS PASSED");
        $display(" Legal opcode combinations:   %0d", legal_count);
        $display(" Illegal opcode combinations: %0d", illegal_count);
        $display(" Header combinations tested:  %0d",
                 legal_count + illegal_count);
        $display(" Structural tests passed:     %0d",
                 structural_test_count);
        $display("==============================================");

        $display("[PASS] N200 ISA v2.0.0 RTL decoder conformance");

        $finish;

    end

endmodule

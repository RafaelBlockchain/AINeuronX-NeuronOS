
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

    logic [6:0] test_flags;
    logic subtype_bit;

    integer domain_index;
    integer opcode_index;
    integer legal_count;
    integer illegal_count;
    integer header_test_count;
    integer structural_test_count;
    integer positive_test_count;
    integer dtype_index;
    integer subtype_index;
    integer activation_index;
    integer arithmetic_opcode_index;
    integer error_count;

    logic [5:0] arithmetic_opcodes [0:5];
    logic [3:0] arithmetic_domains [0:5];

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
                error_count = error_count + 1;
                $display(
                    "[FAIL] Accepted illegal instruction: %s",
                    test_name
                );
                $display(
                    "[FAIL] Instruction=0x%08h",
                    test_instruction
                );
                $fatal(1);
            end

            structural_test_count =
                structural_test_count + 1;

            $display("[PASS] Rejected: %s", test_name);
        end
    endtask

    // ============================================================
    // Positive legality helper.
    // ============================================================

    task automatic expect_legal(
        input logic [31:0] test_instruction,
        input string test_name
    );
        begin
            instr = test_instruction;
            #1;

            if (illegal_instr !== 1'b0) begin
                error_count = error_count + 1;
                $display(
                    "[FAIL] Rejected legal instruction: %s",
                    test_name
                );
                $display(
                    "[FAIL] Instruction=0x%08h",
                    test_instruction
                );
                $fatal(1);
            end

            positive_test_count =
                positive_test_count + 1;

            $display("[PASS] Accepted: %s", test_name);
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

        test_flags = 7'b0;
        subtype_bit = 1'b0;

        legal_count = 0;
        illegal_count = 0;
        header_test_count = 0;
        structural_test_count = 0;
        positive_test_count = 0;
        error_count = 0;

        arithmetic_opcodes[0] = 6'h12;
        arithmetic_opcodes[1] = 6'h13;
        arithmetic_opcodes[2] = 6'h14;
        arithmetic_opcodes[3] = 6'h15;
        arithmetic_opcodes[4] = 6'h22;
        arithmetic_opcodes[5] = 6'h23;

        arithmetic_domains[0] = 4'h1;
        arithmetic_domains[1] = 4'h1;
        arithmetic_domains[2] = 4'h1;
        arithmetic_domains[3] = 4'h1;
        arithmetic_domains[4] = 4'h2;
        arithmetic_domains[5] = 4'h2;

        $display("==============================================");
        $display(" AINeuronX N200 ISA v2.0.0");
        $display(" RTL DECODER LEGALITY CONFORMANCE");
        $display("==============================================");

        // --------------------------------------------------------
        // TEST 1:
        // Exhaustive domain/opcode legality matrix.
        // 16 domains x 64 opcodes = 1024 combinations.
        // Zero payload isolates header legality.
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
                    error_count = error_count + 1;

                    $display(
                        "[FAIL] Domain=0x%01h Opcode=0x%02h ExpectedLegal=%0b ActualIllegal=%0b",
                        domain_value,
                        opcode_value,
                        expected_legal,
                        illegal_instr
                    );

                    $fatal(1);
                end

                header_test_count = header_test_count + 1;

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
                error_count = error_count + 1;
                $fatal(
                    1,
                    "Reserved domain accepted: 0x%01h",
                    domain_value
                );
            end

        end

        $display("[PASS] Reserved domains rejected");

        // --------------------------------------------------------
        // TEST 3:
        // Cross-domain and unassigned opcode rejection.
        // --------------------------------------------------------

        $display("[TEST 3] Cross-domain opcode rejection");

        expect_illegal(
            {4'h0, 6'h12, 22'b0},
            "Vector opcode in scalar domain"
        );

        expect_illegal(
            {4'h1, 6'h01, 22'b0},
            "Scalar opcode in vector domain"
        );

        expect_illegal(
            {4'h3, 6'h35, 22'b0},
            "Unassigned DMA opcode"
        );

        expect_illegal(
            {4'h4, 6'h3B, 22'b0},
            "Unassigned synchronization opcode"
        );

        $display("[PASS] Cross-domain and unassigned opcodes rejected");

        // --------------------------------------------------------
        // TEST 4:
        // Valid instruction field extraction.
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
        // Positive arithmetic and tensor dtype validation.
        //
        // INT8  = 000
        // INT16 = 001
        // FP8   = 010
        // FP16  = 011
        // FP32  = 100
        //
        // FP8 subtype:
        // 0 = E4M3FN
        // 1 = E5M2
        //
        // Arithmetic modifiers [6:4] must be zero.
        // --------------------------------------------------------

        $display("[TEST 5] Positive arithmetic/tensor dtype validation");

        for (arithmetic_opcode_index = 0;
             arithmetic_opcode_index < 6;
             arithmetic_opcode_index = arithmetic_opcode_index + 1) begin

            for (dtype_index = 0;
                 dtype_index < 5;
                 dtype_index = dtype_index + 1) begin

                for (subtype_index = 0;
                     subtype_index < 2;
                     subtype_index = subtype_index + 1) begin

                    subtype_bit = subtype_index[0];

                    if ((dtype_index != 2) &&
                        (subtype_index != 0)) begin
                        // Non-FP8 types cannot use subtype bit.
                    end
                    else begin

                        test_flags = {
                            3'b000,
                            subtype_bit,
                            dtype_index[2:0]
                        };

                        if (arithmetic_opcodes[arithmetic_opcode_index]
                            == 6'h15) begin

                            expect_legal(
                                {
                                    arithmetic_domains[arithmetic_opcode_index],
                                    arithmetic_opcodes[arithmetic_opcode_index],
                                    5'd1,
                                    5'd2,
                                    5'd0,
                                    test_flags
                                },
                                "V_REDUCE valid dtype"
                            );

                        end
                        else begin

                            expect_legal(
                                {
                                    arithmetic_domains[arithmetic_opcode_index],
                                    arithmetic_opcodes[arithmetic_opcode_index],
                                    5'd1,
                                    5'd2,
                                    5'd3,
                                    test_flags
                                },
                                "Arithmetic/tensor valid dtype"
                            );

                        end

                    end

                end
            end
        end

        // --------------------------------------------------------
        // TEST 6:
        // Invalid dtype, non-FP8 subtype use, modifiers,
        // and V_REDUCE source constraint.
        // --------------------------------------------------------

        $display("[TEST 6] Negative arithmetic/tensor flag validation");

        for (arithmetic_opcode_index = 0;
             arithmetic_opcode_index < 6;
             arithmetic_opcode_index = arithmetic_opcode_index + 1) begin

            if (arithmetic_opcodes[arithmetic_opcode_index] == 6'h15) begin

                expect_illegal(
                    {
                        arithmetic_domains[arithmetic_opcode_index],
                        arithmetic_opcodes[arithmetic_opcode_index],
                        5'd1,
                        5'd2,
                        5'd1,
                        7'h01
                    },
                    "V_REDUCE with nonzero src1"
                );

            end

            expect_illegal(
                {
                    arithmetic_domains[arithmetic_opcode_index],
                    arithmetic_opcodes[arithmetic_opcode_index],
                    5'd1,
                    5'd2,
                    5'd3,
                    7'b0000101
                },
                "Arithmetic/tensor reserved dtype"
            );

            expect_illegal(
                {
                    arithmetic_domains[arithmetic_opcode_index],
                    arithmetic_opcodes[arithmetic_opcode_index],
                    5'd1,
                    5'd2,
                    5'd3,
                    7'b0010001
                },
                "Arithmetic/tensor nonzero modifier"
            );

            expect_illegal(
                {
                    arithmetic_domains[arithmetic_opcode_index],
                    arithmetic_opcodes[arithmetic_opcode_index],
                    5'd1,
                    5'd2,
                    5'd3,
                    7'b0001001
                },
                "Arithmetic/tensor non-FP8 subtype bit"
            );

        end

        // --------------------------------------------------------
        // TEST 7:
        // T_ACT positive activation validation.
        //
        // FLAGS[6:4]:
        // 000 = Identity
        // 001 = ReLU
        // 010 = ReLU6
        //
        // src1 must be zero.
        // --------------------------------------------------------

        $display("[TEST 7] T_ACT valid activation validation");

        for (dtype_index = 0;
             dtype_index < 5;
             dtype_index = dtype_index + 1) begin

            for (subtype_index = 0;
                 subtype_index < 2;
                 subtype_index = subtype_index + 1) begin

                subtype_bit = subtype_index[0];

                if ((dtype_index != 2) &&
                    (subtype_index != 0)) begin
                    // Non-FP8 types cannot use subtype bit.
                end
                else begin

                    for (activation_index = 0;
                         activation_index < 3;
                         activation_index = activation_index + 1) begin

                        test_flags = {
                            activation_index[2:0],
                            subtype_bit,
                            dtype_index[2:0]
                        };

                        expect_legal(
                            {
                                4'h2,
                                6'h24,
                                5'd1,
                                5'd2,
                                5'd0,
                                test_flags
                            },
                            "T_ACT valid activation and dtype"
                        );

                    end
                end
            end
        end

        // --------------------------------------------------------
        // TEST 8:
        // T_ACT rejects invalid activations, nonzero src1,
        // reserved dtype and invalid subtype.
        // --------------------------------------------------------

        $display("[TEST 8] T_ACT illegal activation validation");

        expect_illegal(
            {
                4'h2, 6'h24,
                5'd1, 5'd2, 5'd0,
                3'b011, 1'b0, 3'b001
            },
            "T_ACT reserved activation 011"
        );

        expect_illegal(
            {
                4'h2, 6'h24,
                5'd1, 5'd2, 5'd0,
                3'b111, 1'b0, 3'b001
            },
            "T_ACT reserved activation 111"
        );

        expect_illegal(
            {
                4'h2, 6'h24,
                5'd1, 5'd2, 5'd1,
                3'b000, 1'b0, 3'b001
            },
            "T_ACT with nonzero src1"
        );

        expect_illegal(
            {
                4'h2, 6'h24,
                5'd1, 5'd2, 5'd0,
                3'b000, 1'b0, 3'b101
            },
            "T_ACT with reserved dtype"
        );

        expect_illegal(
            {
                4'h2, 6'h24,
                5'd1, 5'd2, 5'd0,
                3'b000, 1'b1, 3'b011
            },
            "T_ACT with FP8 subtype bit on FP16"
        );

        
        // --------------------------------------------------------
        // TEST 9:
        // DMA_WAIT positive and negative validation.
        //
        // Format M:
        // [21:17] descriptor register
        // [16:12] base
        // [11:0]  immediate
        //
        // DMA_WAIT requires base=0 and immediate=0.
        // --------------------------------------------------------

        $display("[TEST 9] DMA_WAIT structural validation");

        expect_legal(
            {
                4'h3,
                6'h32,
                5'd1,
                5'd0,
                12'd0
            },
            "DMA_WAIT with zero base and immediate"
        );

        expect_illegal(
            {
                4'h3,
                6'h32,
                5'd1,
                5'd1,
                12'd0
            },
            "DMA_WAIT with nonzero base"
        );

        expect_illegal(
            {
                4'h3,
                6'h32,
                5'd1,
                5'd0,
                12'd1
            },
            "DMA_WAIT with nonzero immediate"
        );

        // --------------------------------------------------------
        // TEST 10:
        // Scalar and synchronization structural constraints.
        // --------------------------------------------------------

        $display("[TEST 10] Scalar and synchronization validation");

        // SC_NOP: all payload bits must be zero.

        expect_legal(
            {4'h0, 6'h00, 22'b0},
            "SC_NOP with zero payload"
        );

        expect_illegal(
            {4'h0, 6'h00, 5'd1, 17'b0},
            "SC_NOP with nonzero destination"
        );

        // SC_ADD: flags must be zero.

        expect_legal(
            {
                4'h0, 6'h01,
                5'd1, 5'd2, 5'd3,
                7'b0
            },
            "SC_ADD with zero flags"
        );

        expect_illegal(
            {
                4'h0, 6'h01,
                5'd1, 5'd2, 5'd3,
                7'b0000001
            },
            "SC_ADD with nonzero flags"
        );

        // SC_SUB: flags must be zero.

        expect_legal(
            {
                4'h0, 6'h02,
                5'd1, 5'd2, 5'd3,
                7'b0
            },
            "SC_SUB with zero flags"
        );

        expect_illegal(
            {
                4'h0, 6'h02,
                5'd1, 5'd2, 5'd3,
                7'b0000001
            },
            "SC_SUB with nonzero flags"
        );

        // SC_BRANCH: scope/destination field must be zero.

        expect_legal(
            {
                4'h0, 6'h03,
                5'd0, 5'd1, 5'd0,
                12'd4
            },
            "SC_BRANCH with zero scope"
        );

        expect_illegal(
            {
                4'h0, 6'h03,
                5'd1, 5'd1, 5'd0,
                12'd4
            },
            "SC_BRANCH with nonzero scope"
        );

        // SYNC and SYNC_DMA: all payload bits must be zero.

        expect_legal(
            {4'h4, 6'h38, 22'b0},
            "SYNC with zero payload"
        );

        expect_illegal(
            {4'h4, 6'h38, 5'd1, 17'b0},
            "SYNC with nonzero payload"
        );

        expect_legal(
            {4'h4, 6'h3A, 22'b0},
            "SYNC_DMA with zero payload"
        );

        expect_illegal(
            {4'h4, 6'h3A, 5'd1, 17'b0},
            "SYNC_DMA with nonzero payload"
        );

        // BARRIER:
        // Scope is not assigned an enumerated value here.
        // Condition and immediate must be zero.

        expect_legal(
            {4'h4, 6'h39, 22'b0},
            "BARRIER with zero condition and immediate"
        );

        expect_illegal(
            {
                4'h4, 6'h39,
                5'd0, 5'd1, 5'd0,
                12'd0
            },
            "BARRIER with nonzero condition"
        );

        expect_illegal(
            {
                4'h4, 6'h39,
                5'd0, 5'd0, 5'd0,
                12'd1
            },
            "BARRIER with nonzero immediate"
        );

        // --------------------------------------------------------
        // FINAL MATRIX ACCOUNTING
        // --------------------------------------------------------

        $display("[TEST FINAL] Matrix accounting");

        if (header_test_count != 1024) begin
            error_count = error_count + 1;
            $fatal(
                1,
                "Incorrect header matrix count: %0d",
                header_test_count
            );
        end

        if (legal_count != 23) begin
            error_count = error_count + 1;
            $fatal(
                1,
                "Incorrect legal header count: %0d",
                legal_count
            );
        end

        if (illegal_count != 1001) begin
            error_count = error_count + 1;
            $fatal(
                1,
                "Incorrect illegal header count: %0d",
                illegal_count
            );
        end

        // --------------------------------------------------------
        // FINAL REPORT
        // --------------------------------------------------------

        $display("");
        $display("================================================");
        $display("AINeuronX N200 ISA v2.0.0");
        $display("RTL STRUCTURAL CONFORMANCE SUMMARY");
        $display("================================================");

        $display("Header matrix checks:       %0d", header_test_count);
        $display("Legal headers:              %0d", legal_count);
        $display("Illegal headers:            %0d", illegal_count);
        $display("Positive structural tests:  %0d", positive_test_count);
        $display("Rejected structural tests:  %0d", structural_test_count);
        $display("Total errors:               %0d", error_count);

        $display("================================================");

        if (error_count == 0) begin
            $display("RESULT: PASS");
            $display("N200 ISA RTL structural decoder checks passed.");
            $finish;
        end
        else begin
            $display("RESULT: FAIL");
            $fatal(
                1,
                "N200 ISA RTL conformance testbench failed"
            );
        end

    end

endmodule

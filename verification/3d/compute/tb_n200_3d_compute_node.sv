
`timescale 1ns/1ps

module tb_n200_3d_compute_node;

    localparam integer COORD_WIDTH  = 8;
    localparam integer PAYLOAD_WIDTH = 160;
    localparam integer PACKET_WIDTH  = 3*COORD_WIDTH + PAYLOAD_WIDTH;

    localparam [1:0] OP_ADD   = 2'b00;
    localparam [1:0] OP_MUL   = 2'b01;
    localparam [1:0] OP_MAC   = 2'b10;
    localparam [1:0] OP_CLEAR = 2'b11;

    localparam integer TIMEOUT_CYCLES = 500;

    reg clk;
    reg rst_n;

    // ========================================================
    // NODE A: SOURCE (0,0,0)
    // ========================================================

    reg  [5:0] a_network_in_valid;
    wire [5:0] a_network_in_ready;

    reg  [5:0][PACKET_WIDTH-1:0] a_network_in_data;

    wire [5:0] a_network_out_valid;
    reg  [5:0] a_network_out_ready;

    wire [5:0][PACKET_WIDTH-1:0] a_network_out_data;

    wire        a_result_valid;
    reg         a_result_ready;
    wire [127:0] a_result_data;

    wire [6:0] a_route_error;

    // ========================================================
    // NODE B: COMPUTE DESTINATION (1,0,0)
    // ========================================================

    reg  [5:0] b_network_in_valid;
    wire [5:0] b_network_in_ready;

    reg  [5:0][PACKET_WIDTH-1:0] b_network_in_data;

    wire [5:0] b_network_out_valid;
    reg  [5:0] b_network_out_ready;

    wire [5:0][PACKET_WIDTH-1:0] b_network_out_data;

    wire        b_result_valid;
    reg         b_result_ready;
    wire [127:0] b_result_data;

    wire [6:0] b_route_error;

    // ========================================================
    // CLOCK
    // ========================================================

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // ========================================================
    // NODE A
    //
    // Coordinate: 0,0,0
    // Enabled direction: +X (bit 0)
    // ========================================================

    AINeuronX_N200_3D_COMPUTE_NODE #(
        .COORD_WIDTH(COORD_WIDTH),
        .TILE_X(0),
        .TILE_Y(0),
        .TILE_Z(0),
        .CARDINAL_MASK(6'b000001)
    ) node_a (
        .clk(clk),
        .rst_n(rst_n),

        .network_in_valid(a_network_in_valid),
        .network_in_ready(a_network_in_ready),
        .network_in_data(a_network_in_data),

        .network_out_valid(a_network_out_valid),
        .network_out_ready(a_network_out_ready),
        .network_out_data(a_network_out_data),

        .result_valid(a_result_valid),
        .result_ready(a_result_ready),
        .result_data(a_result_data),

        .route_error(a_route_error)
    );

    // ========================================================
    // NODE B
    //
    // Coordinate: 1,0,0
    // Enabled direction: -X (bit 1)
    // ========================================================

    AINeuronX_N200_3D_COMPUTE_NODE #(
        .COORD_WIDTH(COORD_WIDTH),
        .TILE_X(1),
        .TILE_Y(0),
        .TILE_Z(0),
        .CARDINAL_MASK(6'b000010)
    ) node_b (
        .clk(clk),
        .rst_n(rst_n),

        .network_in_valid(b_network_in_valid),
        .network_in_ready(b_network_in_ready),
        .network_in_data(b_network_in_data),

        .network_out_valid(b_network_out_valid),
        .network_out_ready(b_network_out_ready),
        .network_out_data(b_network_out_data),

        .result_valid(b_result_valid),
        .result_ready(b_result_ready),
        .result_data(b_result_data),

        .route_error(b_route_error)
    );

    // ========================================================
    // CARDINAL LINK
    //
    // Node B output -X (port 1)
    //          |
    //          v
    // Node A input +X (port 0)
    //
    // The reverse direction is not used in this test.
    // ========================================================

    always @* begin

        a_network_in_valid = 6'b000000;
        a_network_in_data  = '0;

        a_network_in_valid[0] = b_network_out_valid[1];
        a_network_in_data[0]  = b_network_out_data[1];

        b_network_out_ready = 6'b000000;
        b_network_out_ready[1] = a_network_in_ready[0];

    end

    // ========================================================
    // COMMAND SOURCE
    //
    // Testbench injects a command into Node B input -X.
    // The command destination is Node B.
    // The response destination is Node A.
    // ========================================================

    function automatic [PACKET_WIDTH-1:0] make_command;

        input [1:0] opcode;

        input [15:0] a0;
        input [15:0] a1;
        input [15:0] a2;
        input [15:0] a3;

        input [15:0] b0;
        input [15:0] b1;
        input [15:0] b2;
        input [15:0] b3;

        begin

            make_command = {

                // Destination: Node B (1,0,0)
                8'd1,
                8'd0,
                8'd0,

                // Operation
                opcode,

                // Vector A: lane 3 to lane 0
                a3, a2, a1, a0,

                // Vector B: lane 3 to lane 0
                b3, b2, b1, b0,

                // Original source: Node A (0,0,0)
                8'd0,
                8'd0,
                8'd0,

                // Reserved command bits
                6'b000000

            };

        end

    endfunction

    // ========================================================
    // SEND COMMAND
    // ========================================================

    task automatic send_command;

        input [PACKET_WIDTH-1:0] packet;

        begin

            @(negedge clk);

            b_network_in_data[1]  = packet;
            b_network_in_valid[1] = 1'b1;

            // Wait for input handshake.
            while (b_network_in_ready[1] !== 1'b1)
                @(negedge clk);

            @(posedge clk);
            @(negedge clk);

            b_network_in_valid[1] = 1'b0;
            b_network_in_data[1]  = '0;

        end

    endtask

    // ========================================================
    // WAIT FOR RESULT AT NODE A
    // ========================================================

    task automatic wait_for_result;

        input [127:0] expected;
        input integer test_number;

        integer cycle_count;
        integer found;

        begin

            cycle_count = 0;
            found = 0;

            begin : RESULT_WAIT_LOOP

                while (cycle_count < TIMEOUT_CYCLES) begin

                    @(negedge clk);

                    if (a_result_valid === 1'b1) begin

                        found = 1;

                        if (a_result_data !== expected) begin

                            $display(
                                "FAIL: Test %0d result mismatch",
                                test_number
                            );

                            $display(
                                "Expected: %h",
                                expected
                            );

                            $display(
                                "Received: %h",
                                a_result_data
                            );

                            tests_failed = tests_failed + 1;

                        end
                        else begin

                            $display(
                                "PASS: Test %0d response returned to Node A",
                                test_number
                            );

                            tests_passed = tests_passed + 1;

                        end

                        disable RESULT_WAIT_LOOP;

                    end

                    cycle_count = cycle_count + 1;

                end

            end

            if (!found) begin

                $display(
                    "FAIL: Test %0d response timeout",
                    test_number
                );

                tests_failed = tests_failed + 1;

            end

            // Allow the ready/valid handshake to complete.
            @(posedge clk);
            @(negedge clk);

        end

    endtask

    // ========================================================
    // TEST COUNTERS
    // ========================================================

    integer tests_passed;
    integer tests_failed;

    // ========================================================
    // MAIN TEST SEQUENCE
    // ========================================================

    initial begin

        rst_n = 1'b0;

        a_result_ready = 1'b1;
        b_result_ready = 1'b1;

        a_network_out_ready = 6'b000000;

        b_network_in_valid = 6'b000000;
        b_network_in_data  = '0;

        tests_passed = 0;
        tests_failed = 0;

        $display("");
        $display("==============================================");
        $display("AINeuronX N200 3D COMPUTE NODE VERIFICATION");
        $display("==============================================");

        $display("");
        $display("NODE A: (0,0,0)");
        $display("NODE B: (1,0,0)");
        $display("NETWORK: CARDINAL +X / -X");

        // Reset
        repeat (5) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        repeat (5) @(posedge clk);

        // ----------------------------------------------------
        // TEST 1: ADD
        //
        // A = [10, -3, 100, 7]
        // B = [5, 8, -20, 9]
        //
        // Expected = [15, 5, 80, 16]
        // ----------------------------------------------------

        $display("");
        $display("TEST 1: ADD");

        send_command(
            make_command(
                OP_ADD,

                16'd10,
                -16'sd3,
                16'd100,
                16'd7,

                16'd5,
                16'd8,
                -16'sd20,
                16'd9
            )
        );

        wait_for_result(
            {
                32'd16,
                32'd80,
                32'd5,
                32'd15
            },
            1
        );

        // ----------------------------------------------------
        // TEST 2: MUL
        //
        // Expected = [50, -24, -2000, 63]
        // ----------------------------------------------------

        $display("");
        $display("TEST 2: MUL");

        send_command(
            make_command(
                OP_MUL,

                16'd10,
                -16'sd3,
                16'd100,
                16'd7,

                16'd5,
                16'd8,
                -16'sd20,
                16'd9
            )
        );

        wait_for_result(
            {
                32'd63,
                -32'sd2000,
                -32'sd24,
                32'd50
            },
            2
        );

        // ----------------------------------------------------
        // TEST 3: CLEAR ACCUMULATOR
        //
        // Expected = [0,0,0,0]
        // ----------------------------------------------------

        $display("");
        $display("TEST 3: CLEAR ACCUMULATOR");

        send_command(
            make_command(
                OP_CLEAR,

                16'd0, 16'd0, 16'd0, 16'd0,
                16'd0, 16'd0, 16'd0, 16'd0
            )
        );

        wait_for_result(
            128'b0,
            3
        );

        // ----------------------------------------------------
        // TEST 4: MAC
        //
        // Accumulator was cleared in Test 3.
        //
        // Expected = [50, -24, -2000, 63]
        // ----------------------------------------------------

        $display("");
        $display("TEST 4: MAC");

        send_command(
            make_command(
                OP_MAC,

                16'd10,
                -16'sd3,
                16'd100,
                16'd7,

                16'd5,
                16'd8,
                -16'sd20,
                16'd9
            )
        );

        wait_for_result(
            {
                32'd63,
                -32'sd2000,
                -32'sd24,
                32'd50
            },
            4
        );

        // ----------------------------------------------------
        // TEST 5: ROUTE ERROR CHECK
        // ----------------------------------------------------

        $display("");
        $display("TEST 5: ROUTE ERROR CHECK");

        repeat (3) @(posedge clk);

        if (a_route_error !== 7'b0000000) begin

            $display(
                "FAIL: Node A route_error = %b",
                a_route_error
            );

            tests_failed = tests_failed + 1;

        end
        else begin

            $display("PASS: Node A has no route errors");

            tests_passed = tests_passed + 1;

        end

        if (b_route_error !== 7'b0000000) begin

            $display(
                "FAIL: Node B route_error = %b",
                b_route_error
            );

            tests_failed = tests_failed + 1;

        end
        else begin

            $display("PASS: Node B has no route errors");

            tests_passed = tests_passed + 1;

        end

        // ----------------------------------------------------
        // FINAL SUMMARY
        // ----------------------------------------------------

        $display("");
        $display("==============================================");
        $display("COMPUTE NODE VERIFICATION SUMMARY");
        $display("==============================================");

        $display("Passed: %0d", tests_passed);
        $display("Failed: %0d", tests_failed);
        $display("Expected: 6");

        if (
            tests_passed == 6 &&
            tests_failed == 0
        ) begin

            $display("");
            $display("RESULT: PASS");
            $display("N200 3D COMPUTE NODE VERIFIED");

            $finish;

        end
        else begin

            $display("");
            $display("RESULT: FAIL");

            $fatal(
                1,
                "N200 3D COMPUTE NODE VERIFICATION FAILED"
            );

        end

    end

    // ========================================================
    // GLOBAL WATCHDOG
    // ========================================================

    initial begin

        #1000000;

        $fatal(
            1,
            "GLOBAL WATCHDOG TIMEOUT"
        );

    end

endmodule

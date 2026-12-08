
`timescale 1ns/1ps

module tb_n200_3d_router_compute_tile;

    localparam int COORD_WIDTH = 8;

    localparam int PAYLOAD_WIDTH = 144;
    localparam int PACKET_WIDTH = 3*COORD_WIDTH + PAYLOAD_WIDTH;

    localparam int EXPECTED_TESTS = 18;

    logic clk;
    logic rst_n;

    // Network interfaces
    logic [5:0] network_in_valid;
    logic [5:0] network_in_ready;

    logic [5:0][PACKET_WIDTH-1:0] network_in_data;

    logic [5:0] network_out_valid;
    logic [5:0] network_out_ready;

    logic [5:0][PACKET_WIDTH-1:0] network_out_data;

    // Compute response interface
    logic result_valid;
    logic result_ready;

    logic [127:0] result_data;

    // Router diagnostics
    logic [6:0] route_error;

    // Vector operands
    logic [63:0] vector_a;
    logic [63:0] vector_b;

    integer tests_passed;
    integer tests_failed;
    integer packet_count;

    integer timeout;

    logic signed [31:0] actual_result;

    // =================================================
    // DEVICE UNDER TEST
    // =================================================

    AINeuronX_N200_3D_ROUTER_COMPUTE_TILE #(
        .COORD_WIDTH(COORD_WIDTH),

        .ROUTER_DATA_WIDTH(16),
        .ROUTER_VECTOR_LANES(9),

        .TILE_X(1),
        .TILE_Y(1),
        .TILE_Z(1),

        .CARDINAL_MASK(6'b111111)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),

        .network_in_valid(network_in_valid),
        .network_in_ready(network_in_ready),
        .network_in_data(network_in_data),

        .network_out_valid(network_out_valid),
        .network_out_ready(network_out_ready),
        .network_out_data(network_out_data),

        .result_valid(result_valid),
        .result_ready(result_ready),
        .result_data(result_data),

        .route_error(route_error)
    );

    // =================================================
    // CLOCK
    // =================================================

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // =================================================
    // PACKET FORMAT
    //
    // [167:160] DEST_X
    // [159:152] DEST_Y
    // [151:144] DEST_Z
    //
    // [143:142] OPCODE
    // [141:78]  VECTOR A
    // [77:14]   VECTOR B
    // [13:0]    RESERVED
    // =================================================

    function automatic logic [PACKET_WIDTH-1:0] make_packet(
        input logic [1:0] opcode,
        input logic [63:0] a,
        input logic [63:0] b
    );
        begin

            make_packet = {
                8'd1,
                8'd1,
                8'd1,

                opcode,
                a,
                b,

                14'b0
            };

        end
    endfunction

    // =================================================
    // SEND PACKET THROUGH +X INPUT
    // =================================================

    task automatic send_packet(
        input logic [PACKET_WIDTH-1:0] packet
    );

        begin

            @(negedge clk);

            network_in_valid[0] = 1'b1;
            network_in_data[0] = packet;

            timeout = 0;

            while (
                network_in_ready[0] !== 1'b1 &&
                timeout < 30
            ) begin

                @(negedge clk);
                timeout = timeout + 1;

            end

            if (network_in_ready[0] !== 1'b1) begin

                $fatal(
                    1,
                    "NETWORK INPUT HANDSHAKE TIMEOUT"
                );

            end

            // Input handshake.
            @(posedge clk);

            packet_count = packet_count + 1;

            @(negedge clk);

            network_in_valid[0] = 1'b0;
            network_in_data[0] = '0;

        end

    endtask

    // =================================================
    // WAIT FOR COMPUTE RESPONSE
    // =================================================

    task automatic wait_result;

        begin

            timeout = 0;

            while (
                result_valid !== 1'b1 &&
                timeout < 100
            ) begin

                @(negedge clk);
                timeout = timeout + 1;

            end

            if (result_valid !== 1'b1) begin

                $fatal(
                    1,
                    "COMPUTE RESPONSE TIMEOUT"
                );

            end

        end

    endtask

    // =================================================
    // CHECK RESULT LANES
    // =================================================

    task automatic check_lane(
        input integer lane_index,
        input integer expected,
        input [8*16-1:0] operation_name
    );

        begin

            actual_result = $signed(
                result_data[
                    lane_index*32 +: 32
                ]
            );

            if (actual_result !== expected) begin

                tests_failed = tests_failed + 1;

                $display(
                    "FAIL: %0s lane %0d expected %0d got %0d",
                    operation_name,
                    lane_index,
                    expected,
                    actual_result
                );

            end
            else begin

                tests_passed = tests_passed + 1;

                $display(
                    "PASS: %0s lane %0d = %0d",
                    operation_name,
                    lane_index,
                    actual_result
                );

            end

        end

    endtask

    // =================================================
    // EXECUTE ONE NETWORK COMMAND
    // =================================================

    task automatic run_command(
        input logic [1:0] opcode,
        input logic [63:0] a,
        input logic [63:0] b,

        input integer expected0,
        input integer expected1,
        input integer expected2,
        input integer expected3,

        input [8*16-1:0] operation_name
    );

        begin

            $display("");
            $display("COMMAND: %0s", operation_name);

            // Send command through the cardinal router.
            send_packet(
                make_packet(opcode, a, b)
            );

            // Wait until the Compute Tile responds.
            wait_result();

            // Verify all four vector lanes.
            check_lane(
                0,
                expected0,
                operation_name
            );

            check_lane(
                1,
                expected1,
                operation_name
            );

            check_lane(
                2,
                expected2,
                operation_name
            );

            check_lane(
                3,
                expected3,
                operation_name
            );

            // Accept the response.
            @(posedge clk);

            @(negedge clk);

        end

    endtask

    // =================================================
    // MAIN VERIFICATION
    // =================================================

    initial begin : MAIN_TEST

        tests_passed = 0;
        tests_failed = 0;
        packet_count = 0;

        rst_n = 1'b0;

        network_in_valid = '0;
        network_in_data = '0;

        network_out_ready = '0;

        result_ready = 1'b1;

        vector_a = '0;
        vector_b = '0;

        $display("");
        $display("================================================");
        $display("N200 ROUTER + COMPUTE TILE INTEGRATION");
        $display("================================================");

        // ---------------------------------------------
        // TEST 0: RESET
        // ---------------------------------------------

        repeat (5) @(negedge clk);

        rst_n = 1'b1;

        repeat (3) @(negedge clk);

        // ---------------------------------------------
        // VECTOR OPERANDS
        // ---------------------------------------------

        vector_a[0*16 +: 16] = 16'sd10;
        vector_a[1*16 +: 16] = -16'sd3;
        vector_a[2*16 +: 16] = 16'sd100;
        vector_a[3*16 +: 16] = 16'sd7;

        vector_b[0*16 +: 16] = 16'sd5;
        vector_b[1*16 +: 16] = 16'sd8;
        vector_b[2*16 +: 16] = -16'sd20;
        vector_b[3*16 +: 16] = 16'sd9;

        // ---------------------------------------------
        // TEST 1: VECTOR ADD
        // ---------------------------------------------

        run_command(
            2'b00,
            vector_a,
            vector_b,

            15,
            5,
            80,
            16,

            "ADD"
        );

        // ---------------------------------------------
        // TEST 2: VECTOR MUL
        // ---------------------------------------------

        run_command(
            2'b01,
            vector_a,
            vector_b,

            50,
            -24,
            -2000,
            63,

            "MUL"
        );

        // ---------------------------------------------
        // TEST 3: CLEAR MAC ACCUMULATOR
        // ---------------------------------------------

        run_command(
            2'b11,
            64'b0,
            64'b0,

            0,
            0,
            0,
            0,

            "CLEAR"
        );

        // ---------------------------------------------
        // TEST 4: VECTOR MAC
        // ---------------------------------------------

        run_command(
            2'b10,
            vector_a,
            vector_b,

            50,
            -24,
            -2000,
            63,

            "MAC"
        );

        // ---------------------------------------------
        // TEST 5: PACKET ACCEPTANCE
        // ---------------------------------------------

        if (packet_count == 4) begin

            tests_passed = tests_passed + 1;

            $display(
                "PASS: All four packets accepted by router"
            );

        end
        else begin

            tests_failed = tests_failed + 1;

            $display(
                "FAIL: Expected 4 packets, accepted %0d",
                packet_count
            );

        end

        // ---------------------------------------------
        // TEST 6: ROUTING ERRORS
        // ---------------------------------------------

        if (route_error == 7'b0) begin

            tests_passed = tests_passed + 1;

            $display(
                "PASS: No router route errors"
            );

        end
        else begin

            tests_failed = tests_failed + 1;

            $display(
                "FAIL: Router route_error = %b",
                route_error
            );

        end

        // ---------------------------------------------
        // FINAL VERIFICATION SUMMARY
        // ---------------------------------------------

        $display("");
        $display("================================================");
        $display("ROUTER + COMPUTE TILE SUMMARY");
        $display("================================================");

        $display(
            "Passed: %0d",
            tests_passed
        );

        $display(
            "Failed: %0d",
            tests_failed
        );

        $display(
            "Expected: %0d",
            EXPECTED_TESTS
        );

        $display(
            "Packets accepted: %0d",
            packet_count
        );

        if (
            tests_failed == 0 &&
            tests_passed == EXPECTED_TESTS
        ) begin

            $display("");
            $display("RESULT: PASS");
            $display("N200 ROUTER + COMPUTE TILE VERIFIED");

            $display("================================================");

            $finish;

        end
        else begin

            $display("");
            $display("RESULT: FAIL");

            $fatal(
                1,
                "Router + Compute Tile verification failed"
            );

        end

    end

    // =================================================
    // GLOBAL WATCHDOG
    // =================================================

    initial begin

        #1000000;

        $fatal(
            1,
            "GLOBAL WATCHDOG: Router + Compute Tile timeout"
        );

    end

endmodule

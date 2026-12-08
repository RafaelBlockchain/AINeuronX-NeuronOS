
`timescale 1ns/1ps

module tb_n200_3d_compute_mesh_4x4x4;

    localparam integer COORD_WIDTH = 8;
    localparam integer PAYLOAD_WIDTH = 160;
    localparam integer PACKET_WIDTH = 184;

    localparam integer TIMEOUT_CYCLES = 2000;

    localparam [1:0] OP_ADD   = 2'b00;
    localparam [1:0] OP_MUL   = 2'b01;
    localparam [1:0] OP_MAC   = 2'b10;
    localparam [1:0] OP_CLEAR = 2'b11;

    reg clk;
    reg rst_n;

    // ========================================================
    // HOST INTERFACE
    // ========================================================

    reg [15:0] host_in_valid;
    wire [15:0] host_in_ready;

    reg [15:0][PACKET_WIDTH-1:0] host_in_data;

    wire [15:0] host_result_valid;
    reg [15:0] host_result_ready;

    wire [15:0][127:0] host_result_data;

    wire [63:0][6:0] node_route_error;

    // ========================================================
    // DUT
    // ========================================================

    AINeuronX_N200_3D_COMPUTE_MESH_4X4X4 #(
        .COORD_WIDTH(COORD_WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),

        .host_in_valid(host_in_valid),
        .host_in_ready(host_in_ready),
        .host_in_data(host_in_data),

        .host_result_valid(host_result_valid),
        .host_result_ready(host_result_ready),
        .host_result_data(host_result_data),

        .node_route_error(node_route_error)
    );

    // ========================================================
    // CLOCK
    // ========================================================

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // ========================================================
    // TEST COUNTERS
    // ========================================================

    integer tests_passed;
    integer tests_failed;

    // ========================================================
    // COMMAND PACKET GENERATOR
    //
    // Packet:
    // {DEST_X, DEST_Y, DEST_Z, PAYLOAD}
    //
    // Payload:
    // [159:158] opcode
    // [157:94]  vector A
    // [93:30]   vector B
    // [29:22]   source X
    // [21:14]   source Y
    // [13:6]    source Z
    // [5:0]     reserved
    // ========================================================

    function automatic [PACKET_WIDTH-1:0] make_command;

        input [7:0] dest_x;
        input [7:0] dest_y;
        input [7:0] dest_z;

        input [1:0] opcode;

        input [63:0] vector_a;
        input [63:0] vector_b;

        input [7:0] source_x;
        input [7:0] source_y;
        input [7:0] source_z;

        begin

            make_command = {
                dest_x,
                dest_y,
                dest_z,

                opcode,
                vector_a,
                vector_b,

                source_x,
                source_y,
                source_z,

                6'b000000
            };

        end

    endfunction

    // ========================================================
    // SEND COMMAND
    //
    // HOST_ID = Y + 4*Z
    //
    // Source coordinates:
    // X = 0
    // Y = HOST_ID % 4
    // Z = HOST_ID / 4
    // ========================================================

    task automatic send_command;

        input integer host_id;

        input [PACKET_WIDTH-1:0] packet;

        integer cycles;

        begin

            if (host_id < 0 || host_id > 15)
                $fatal(1, "Invalid host channel");

            @(negedge clk);

            host_in_data[host_id] = packet;
            host_in_valid[host_id] = 1'b1;

            cycles = 0;

            while (
                host_in_ready[host_id] !== 1'b1 &&
                cycles < TIMEOUT_CYCLES
            ) begin

                @(negedge clk);
                cycles = cycles + 1;

            end

            if (host_in_ready[host_id] !== 1'b1) begin

                $fatal(
                    1,
                    "HOST INPUT TIMEOUT: channel %0d",
                    host_id
                );

            end

            // Complete the input handshake.

            @(posedge clk);
            @(negedge clk);

            host_in_valid[host_id] = 1'b0;
            host_in_data[host_id] = '0;

        end

    endtask

    // ========================================================
    // WAIT FOR RESULT
    //
    // Verifies:
    // 1. Response returns to the correct source channel.
    // 2. Result data is correct.
    // 3. VALID and DATA remain stable under backpressure.
    // 4. Response is accepted after READY is asserted.
    // ========================================================

    task automatic wait_for_result;

        input integer host_id;

        input [127:0] expected;

        input integer test_number;

        integer cycles;
        integer found;
        integer stable_ok;

        reg [127:0] captured_result;

        begin

            cycles = 0;
            found = 0;
            stable_ok = 1;

            // Keep result channel blocked initially.

            host_result_ready[host_id] = 1'b0;

            begin : RESULT_WAIT_LOOP

                while (cycles < TIMEOUT_CYCLES) begin

                    @(negedge clk);

                    if (
                        host_result_valid[host_id] === 1'b1
                    ) begin

                        found = 1;

                        captured_result =
                            host_result_data[host_id];

                        disable RESULT_WAIT_LOOP;

                    end

                    cycles = cycles + 1;

                end

            end

            if (!found) begin

                $display(
                    "FAIL: Test %0d response timeout on host %0d",
                    test_number,
                    host_id
                );

                tests_failed = tests_failed + 1;

            end
            else begin

                if (captured_result !== expected) begin

                    $display(
                        "FAIL: Test %0d result mismatch",
                        test_number
                    );

                    $display(
                        "Host channel: %0d",
                        host_id
                    );

                    $display(
                        "Expected: %h",
                        expected
                    );

                    $display(
                        "Received: %h",
                        captured_result
                    );

                    tests_failed = tests_failed + 1;

                end
                else begin

                    // Hold READY low and verify stability.

                    repeat (3) begin

                        @(negedge clk);

                        if (
                            host_result_valid[host_id] !== 1'b1 ||
                            host_result_data[host_id] !== captured_result
                        ) begin

                            stable_ok = 0;

                        end

                    end

                    if (!stable_ok) begin

                        $display(
                            "FAIL: Test %0d response changed during backpressure",
                            test_number
                        );

                        tests_failed = tests_failed + 1;

                    end
                    else begin

                        $display(
                            "PASS: Test %0d result and backpressure",
                            test_number
                        );

                        tests_passed = tests_passed + 1;

                    end

                end

                // Release response backpressure.

                host_result_ready[host_id] = 1'b1;

                @(posedge clk);
                @(negedge clk);

                host_result_ready[host_id] = 1'b0;

            end

        end

    endtask

    // ========================================================
    // ROUTE ERROR CHECK
    //
    // Check all 64 nodes.
    // ========================================================

    task automatic check_all_route_errors;

        integer n;
        integer errors_found;

        begin

            errors_found = 0;

            repeat (5) @(negedge clk);

            for (n = 0; n < 64; n = n + 1) begin

                if (node_route_error[n] !== 7'b0000000) begin

                    errors_found = errors_found + 1;

                    $display(
                        "ROUTE ERROR: Node %0d error=%b",
                        n,
                        node_route_error[n]
                    );

                end

            end

            if (errors_found == 0) begin

                $display(
                    "PASS: All 64 nodes have zero route errors"
                );

                tests_passed = tests_passed + 1;

            end
            else begin

                $display(
                    "FAIL: %0d nodes reported route errors",
                    errors_found
                );

                tests_failed = tests_failed + 1;

            end

        end

    endtask

    // ========================================================
    // COMMON VECTOR OPERANDS
    //
    // Lane 0 = 10,  lane 1 = -3
    // Lane 2 = 100, lane 3 = 7
    //
    // B:
    // Lane 0 = 5,   lane 1 = 8
    // Lane 2 = -20, lane 3 = 9
    // ========================================================

    localparam [63:0] VECTOR_A =
        64'h0007_0064_FFFD_000A;

    localparam [63:0] VECTOR_B =
        64'h0009_FFEC_0008_0005;

    localparam [127:0] EXPECTED_ADD =
        128'h00000010_00000050_00000005_0000000F;

    localparam [127:0] EXPECTED_MUL =
        128'h0000003F_FFFFF830_FFFFFFE8_00000032;

    // ========================================================
    // MAIN TEST SEQUENCE
    // ========================================================

    initial begin

        rst_n = 1'b0;

        host_in_valid = '0;
        host_in_data = '0;

        host_result_ready = '0;

        tests_passed = 0;
        tests_failed = 0;

        $display("");
        $display("==================================================");
        $display("AINeuronX N200 3D COMPUTE MESH 4X4X4 VERIFICATION");
        $display("==================================================");

        $display("Compute nodes: 64");
        $display("Mesh dimensions: 4 x 4 x 4");
        $display("Cardinal links: 144 bidirectional");
        $display("Packet width: 184 bits");
        $display("Host channels: 16");

        // ----------------------------------------------------
        // RESET
        // ----------------------------------------------------

        repeat (8) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        repeat (8) @(posedge clk);

        // ----------------------------------------------------
        // TEST 1
        //
        // Source:      (0,0,0)
        // Destination: (0,0,0)
        //
        // Local delivery.
        // ----------------------------------------------------

        $display("");
        $display("TEST 1: LOCAL NODE DELIVERY");

        send_command(
            0,
            make_command(
                8'd0, 8'd0, 8'd0,
                OP_ADD,
                VECTOR_A,
                VECTOR_B,
                8'd0, 8'd0, 8'd0
            )
        );

        wait_for_result(
            0,
            EXPECTED_ADD,
            1
        );

        // ----------------------------------------------------
        // TEST 2
        //
        // Source:      (0,0,0)
        // Destination: (3,0,0)
        //
        // X-axis traversal.
        // ----------------------------------------------------

        $display("");
        $display("TEST 2: X AXIS ROUTING");

        send_command(
            0,
            make_command(
                8'd3, 8'd0, 8'd0,
                OP_MUL,
                VECTOR_A,
                VECTOR_B,
                8'd0, 8'd0, 8'd0
            )
        );

        wait_for_result(
            0,
            EXPECTED_MUL,
            2
        );

        // ----------------------------------------------------
        // TEST 3
        //
        // Source:      (0,1,0)
        // Destination: (2,3,0)
        //
        // X + Y traversal.
        // HOST_ID = 1
        // ----------------------------------------------------

        $display("");
        $display("TEST 3: X + Y AXIS ROUTING");

        send_command(
            1,
            make_command(
                8'd2, 8'd3, 8'd0,
                OP_ADD,
                VECTOR_A,
                VECTOR_B,
                8'd0, 8'd1, 8'd0
            )
        );

        wait_for_result(
            1,
            EXPECTED_ADD,
            3
        );

        // ----------------------------------------------------
        // TEST 4
        //
        // Source:      (0,0,2)
        // Destination: (1,2,3)
        //
        // X + Y + Z traversal.
        // HOST_ID = 8
        //
        // Clear the destination node accumulator.
        // ----------------------------------------------------

        $display("");
        $display("TEST 4: XYZ ROUTING AND CLEAR");

        send_command(
            8,
            make_command(
                8'd1, 8'd2, 8'd3,
                OP_CLEAR,
                64'b0,
                64'b0,
                8'd0, 8'd0, 8'd2
            )
        );

        wait_for_result(
            8,
            128'b0,
            4
        );

        // ----------------------------------------------------
        // TEST 5
        //
        // MAC at the same destination.
        //
        // Accumulator was cleared in Test 4.
        // ----------------------------------------------------

        $display("");
        $display("TEST 5: XYZ ROUTING AND MAC");

        send_command(
            8,
            make_command(
                8'd1, 8'd2, 8'd3,
                OP_MAC,
                VECTOR_A,
                VECTOR_B,
                8'd0, 8'd0, 8'd2
            )
        );

        wait_for_result(
            8,
            EXPECTED_MUL,
            5
        );

        // ----------------------------------------------------
        // TEST 6
        //
        // Check route errors across all 64 nodes.
        // ----------------------------------------------------

        $display("");
        $display("TEST 6: ALL NODE ROUTE ERROR CHECK");

        check_all_route_errors();

        // ----------------------------------------------------
        // FINAL SUMMARY
        // ----------------------------------------------------

        $display("");
        $display("==================================================");
        $display("COMPUTE MESH 4X4X4 VERIFICATION SUMMARY");
        $display("==================================================");

        $display("Passed: %0d", tests_passed);
        $display("Failed: %0d", tests_failed);
        $display("Expected: 6");

        if (
            tests_passed == 6 &&
            tests_failed == 0
        ) begin

            $display("");
            $display("RESULT: PASS");
            $display("N200 3D COMPUTE MESH 4X4X4 VERIFIED");

            $finish;

        end
        else begin

            $display("");
            $display("RESULT: FAIL");

            $fatal(
                1,
                "N200 3D COMPUTE MESH 4X4X4 VERIFICATION FAILED"
            );

        end

    end

    // ========================================================
    // GLOBAL WATCHDOG
    // ========================================================

    initial begin

        #5000000;

        $fatal(
            1,
            "GLOBAL WATCHDOG TIMEOUT"
        );

    end

endmodule

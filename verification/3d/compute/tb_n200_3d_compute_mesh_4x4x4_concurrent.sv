
`timescale 1ns/1ps

module tb_n200_3d_compute_mesh_4x4x4_concurrent;

    localparam integer COORD_WIDTH = 8;
    localparam integer PAYLOAD_WIDTH = 160;
    localparam integer PACKET_WIDTH = 184;
    localparam integer TIMEOUT_CYCLES = 10000;

    localparam [1:0] OP_ADD = 2'b00;
    localparam [1:0] OP_MUL = 2'b01;

    reg clk;
    reg rst_n;

    reg [15:0] host_in_valid;
    wire [15:0] host_in_ready;
    reg [15:0][PACKET_WIDTH-1:0] host_in_data;

    wire [15:0] host_result_valid;
    reg [15:0] host_result_ready;
    wire [15:0][127:0] host_result_data;

    wire [63:0][6:0] node_route_error;

    integer tests_passed;
    integer tests_failed;

    // --------------------------------------------------------
    // DUT
    // --------------------------------------------------------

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

    // --------------------------------------------------------
    // CLOCK
    // --------------------------------------------------------

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // --------------------------------------------------------
    // RESPONSE ROUTING DIAGNOSTICS
    //
    // Generate indices are constants, compatible with Icarus.
    // A response packet is identified by OP_CLEAR and marker.
    // --------------------------------------------------------

    genvar dbg_node;
    genvar dbg_port;

    generate
        for (dbg_node = 0; dbg_node < 64; dbg_node = dbg_node + 1) begin : GEN_DBG_NODE
            for (dbg_port = 0; dbg_port < 6; dbg_port = dbg_port + 1) begin : GEN_DBG_PORT

                always @(posedge clk) begin
                    if (
                        rst_n &&
                        dut.node_net_out_valid[dbg_node][dbg_port] &&
                        dut.node_net_out_ready[dbg_node][dbg_port] &&
                        dut.node_net_out_data[dbg_node][dbg_port][159:158] == 2'b11 &&
                        dut.node_net_out_data[dbg_node][dbg_port][5:0] == 6'b101010
                    ) begin
                        $display(
                            "RESPONSE HOP: node=%0d port=%0d destination=(%0d,%0d,%0d)",
                            dbg_node,
                            dbg_port,
                            dut.node_net_out_data[dbg_node][dbg_port][183:176],
                            dut.node_net_out_data[dbg_node][dbg_port][175:168],
                            dut.node_net_out_data[dbg_node][dbg_port][167:160]
                        );
                    end
                end

            end
        end
    endgenerate

    // Monitor the two source host result interfaces.

    always @(posedge clk) begin
        if (rst_n && dut.node_result_valid[0]) begin
            $display(
                "HOST 0 RESPONSE VALID: %h",
                dut.node_result_data[0]
            );
        end

        if (rst_n && dut.node_result_valid[4]) begin
            $display(
                "HOST 1 RESPONSE VALID: %h",
                dut.node_result_data[4]
            );
        end
    end

    // --------------------------------------------------------
    // PACKET AND DATA HELPERS
    // --------------------------------------------------------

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
                6'b0
            };
        end
    endfunction

    function automatic [63:0] make_vector;
        input integer lane_value;
        reg [15:0] lane;
        begin
            lane = lane_value;
            make_vector = {lane, lane, lane, lane};
        end
    endfunction

    function automatic [127:0] make_expected;
        input integer lane_value;
        reg [31:0] lane;
        begin
            lane = lane_value;
            make_expected = {lane, lane, lane, lane};
        end
    endfunction

    // --------------------------------------------------------
    // SEND A BATCH OF COMMANDS
    //
    // All selected hosts assert VALID together.
    // Each channel remains asserted until its own handshake.
    // --------------------------------------------------------

    task automatic send_batch;
        input [15:0] channel_mask;
        input [15:0][PACKET_WIDTH-1:0] packets;

        reg [15:0] pending;
        integer cycles;
        integer i;

        begin
            @(negedge clk);

            pending = channel_mask;
            host_in_valid = channel_mask;

            for (i = 0; i < 16; i = i + 1) begin
                if (channel_mask[i])
                    host_in_data[i] = packets[i];
            end

            cycles = 0;

            while (pending != 16'b0 &&
                   cycles < TIMEOUT_CYCLES) begin

                @(posedge clk);

                for (i = 0; i < 16; i = i + 1) begin
                    if (pending[i] && host_in_ready[i])
                        pending[i] = 1'b0;
                end

                @(negedge clk);

                host_in_valid = pending;

                for (i = 0; i < 16; i = i + 1) begin
                    if (!pending[i])
                        host_in_data[i] = '0;
                end

                cycles = cycles + 1;
            end

            if (pending != 16'b0) begin
                $display("FAIL: Host command batch timeout");
                $display("Pending channels: %h", pending);
                $fatal(1, "Concurrent command injection failed");
            end
        end
    endtask

    // --------------------------------------------------------
    // WAIT FOR A BATCH OF RESULTS
    //
    // Checks:
    // 1. Every selected host receives a result.
    // 2. Each result matches its host-specific expectation.
    // 3. VALID and DATA remain stable under backpressure.
    // 4. All selected results are accepted after READY.
    // --------------------------------------------------------

    task automatic wait_batch;
        input [15:0] channel_mask;
        input [15:0][127:0] expected_results;
        input integer test_number;

        reg [15:0] pending;
        integer cycles;
        integer i;
        integer local_errors;

        begin
            pending = channel_mask;
            cycles = 0;
            local_errors = 0;

            host_result_ready = host_result_ready & ~channel_mask;

            begin : WAIT_ALL_RESULTS
                while (pending != 16'b0 &&
                       cycles < TIMEOUT_CYCLES) begin

                    @(negedge clk);

                    for (i = 0; i < 16; i = i + 1) begin
                        if (pending[i] &&
                            host_result_valid[i] === 1'b1) begin
                            pending[i] = 1'b0;
                        end
                    end

                    cycles = cycles + 1;
                end
            end

            if (pending != 16'b0) begin
                $display(
                    "FAIL: Test %0d result timeout",
                    test_number
                );
                $display("Missing host channels: %h", pending);
                $fatal(1, "Concurrent result collection failed");
            end

            // Check host-specific result data.

            for (i = 0; i < 16; i = i + 1) begin
                if (channel_mask[i]) begin
                    if (host_result_data[i] !== expected_results[i]) begin
                        local_errors = local_errors + 1;

                        $display(
                            "FAIL: Test %0d host %0d result mismatch",
                            test_number,
                            i
                        );

                        $display(
                            "Expected: %h",
                            expected_results[i]
                        );

                        $display(
                            "Received: %h",
                            host_result_data[i]
                        );
                    end
                end
            end

            // Hold all selected result channels under backpressure.

            repeat (3) begin
                @(negedge clk);

                for (i = 0; i < 16; i = i + 1) begin
                    if (channel_mask[i]) begin
                        if (host_result_valid[i] !== 1'b1 ||
                            host_result_data[i] !== expected_results[i]) begin

                            local_errors = local_errors + 1;

                            $display(
                                "FAIL: Test %0d host %0d changed under backpressure",
                                test_number,
                                i
                            );
                        end
                    end
                end
            end

            // Release all selected result channels together.

            host_result_ready = host_result_ready | channel_mask;

            @(posedge clk);
            @(negedge clk);

            host_result_ready = host_result_ready & ~channel_mask;

            if (local_errors == 0) begin
                $display(
                    "PASS: Test %0d concurrent results and backpressure",
                    test_number
                );

                tests_passed = tests_passed + 1;
            end
            else begin
                $display(
                    "FAIL: Test %0d had %0d result errors",
                    test_number,
                    local_errors
                );

                tests_failed = tests_failed + 1;
            end
        end
    endtask

    // --------------------------------------------------------
    // CHECK ROUTE ERRORS ACROSS ALL 64 NODES
    // --------------------------------------------------------

    task automatic check_all_route_errors;
        integer i;
        integer errors_found;

        begin
            errors_found = 0;

            repeat (5) @(negedge clk);

            for (i = 0; i < 64; i = i + 1) begin
                if (node_route_error[i] !== 7'b0) begin
                    errors_found = errors_found + 1;

                    $display(
                        "ROUTE ERROR: Node %0d = %b",
                        i,
                        node_route_error[i]
                    );
                end
            end

            if (errors_found == 0) begin
                $display(
                    "PASS: All 64 nodes report zero route errors"
                );

                tests_passed = tests_passed + 1;
            end
            else begin
                $display(
                    "FAIL: %0d route errors detected",
                    errors_found
                );

                tests_failed = tests_failed + 1;
            end
        end
    endtask

    // --------------------------------------------------------
    // COMMON OPERANDS
    //
    // A lanes: 10, -3, 100, 7
    // B lanes: 5, 8, -20, 9
    //
    // ADD: 15, 5, 80, 16
    // MUL: 50, -24, -2000, 63
    // --------------------------------------------------------

    localparam [63:0] VECTOR_A =
        64'h0007_0064_FFFD_000A;

    localparam [63:0] VECTOR_B =
        64'h0009_FFEC_0008_0005;

    localparam [127:0] EXPECTED_ADD =
        128'h00000010_00000050_00000005_0000000F;

    localparam [127:0] EXPECTED_MUL =
        128'h0000003F_FFFFF830_FFFFFFE8_00000032;

    // --------------------------------------------------------
    // MAIN TEST SEQUENCE
    // --------------------------------------------------------

    integer i;

    reg [15:0][PACKET_WIDTH-1:0] batch_packets;
    reg [15:0][127:0] expected_results;

    reg [7:0] dest_x;
    reg [7:0] dest_y;
    reg [7:0] dest_z;

    initial begin
        rst_n = 1'b0;

        host_in_valid = '0;
        host_in_data = '0;
        host_result_ready = '0;

        batch_packets = '0;
        expected_results = '0;

        tests_passed = 0;
        tests_failed = 0;

        $display("");
        $display("==================================================");
        $display("N200 3D COMPUTE MESH 4X4X4 CONCURRENT VERIFICATION");
        $display("==================================================");
        $display("Compute nodes: 64");
        $display("Host channels: 16");
        $display("Cardinal links: 144 bidirectional");
        $display("Packet width: 184 bits");

        // Reset.

        repeat (8) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        repeat (8) @(posedge clk);

        // ====================================================
        // TEST 1: TWO HOSTS, ONE DESTINATION
        //
        // Host 0 source: (0,0,0)
        // Host 1 source: (0,1,0)
        //
        // Both commands target (3,2,0).
        // The destination must serialize the operations and
        // return each result to the correct originating host.
        // ====================================================

        $display("");
        $display("TEST 1: TWO HOSTS CONVERGING ON ONE COMPUTE NODE");

        batch_packets = '0;
        expected_results = '0;

        batch_packets[0] = make_command(
            8'd3, 8'd2, 8'd0,
            OP_ADD,
            VECTOR_A,
            VECTOR_B,
            8'd0, 8'd0, 8'd0
        );

        batch_packets[1] = make_command(
            8'd3, 8'd2, 8'd0,
            OP_MUL,
            VECTOR_A,
            VECTOR_B,
            8'd0, 8'd1, 8'd0
        );

        expected_results[0] = EXPECTED_ADD;
        expected_results[1] = EXPECTED_MUL;

        send_batch(
            16'h0003,
            batch_packets
        );

        wait_batch(
            16'h0003,
            expected_results,
            1
        );

        // ====================================================
        // TEST 2: ALL 16 HOSTS INJECT SIMULTANEOUSLY
        //
        // Every host targets a different compute node.
        // Each host uses a unique operand value so that
        // incorrect response routing is detectable.
        //
        // Host source:
        //   X = 0
        //   Y = HOST_ID % 4
        //   Z = HOST_ID / 4
        //
        // Destination:
        //   X = 1 + (HOST_ID % 3)
        //   Y = (HOST_ID / 3) % 4
        //   Z = HOST_ID / 12
        // ====================================================

        $display("");
        $display("TEST 2: SIXTEEN HOSTS INJECT SIMULTANEOUSLY");

        batch_packets = '0;
        expected_results = '0;

        for (i = 0; i < 16; i = i + 1) begin

            dest_x = 1 + (i % 3);
            dest_y = (i / 3) % 4;
            dest_z = i / 12;

            batch_packets[i] = make_command(
                dest_x,
                dest_y,
                dest_z,

                OP_ADD,

                make_vector(i + 10),
                make_vector(2),

                8'd0,
                i % 4,
                i / 4
            );

            expected_results[i] = make_expected(i + 12);

        end

        send_batch(
            16'hFFFF,
            batch_packets
        );

        wait_batch(
            16'hFFFF,
            expected_results,
            2
        );

        // ====================================================
        // TEST 3: ALL NODE ROUTE ERROR CHECK
        // ====================================================

        $display("");
        $display("TEST 3: ALL 64 NODE ROUTE ERROR CHECK");

        check_all_route_errors();

        // ====================================================
        // FINAL SUMMARY
        // ====================================================

        $display("");
        $display("==================================================");
        $display("CONCURRENT MESH VERIFICATION SUMMARY");
        $display("==================================================");

        $display("Passed: %0d", tests_passed);
        $display("Failed: %0d", tests_failed);
        $display("Expected: 3");

        if (tests_passed == 3 && tests_failed == 0) begin
            $display("");
            $display("RESULT: PASS");
            $display("N200 3D COMPUTE MESH CONCURRENT TESTS PASSED");

            $finish;
        end
        else begin
            $display("");
            $display("RESULT: FAIL");

            $fatal(
                1,
                "N200 3D COMPUTE MESH CONCURRENT VERIFICATION FAILED"
            );
        end
    end

    // --------------------------------------------------------
    // GLOBAL WATCHDOG
    // --------------------------------------------------------

    initial begin
        #10000000;

        $fatal(
            1,
            "CONCURRENT MESH GLOBAL WATCHDOG TIMEOUT"
        );
    end

endmodule

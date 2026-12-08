
`timescale 1ns/1ps

module tb_n200_3d_compute_mesh_4x4x4_stress;

    localparam integer COORD_WIDTH = 8;
    localparam integer PACKET_WIDTH = 184;
    localparam integer TIMEOUT_CYCLES = 20000;

    localparam [1:0] OP_ADD = 2'b00;

    localparam integer STRESS_ROUNDS = 8;
    localparam integer HOST_COUNT = 16;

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
    integer total_errors;
    integer operations_completed;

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
    // PACKET HELPERS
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
    // SEND ONE 16-HOST BATCH
    //
    // Each channel holds VALID until its own handshake.
    // --------------------------------------------------------

    task automatic send_batch;
        input [15:0][PACKET_WIDTH-1:0] packets;

        reg [15:0] pending;
        integer cycles;
        integer h;

        begin
            @(negedge clk);

            pending = 16'hFFFF;
            host_in_valid = 16'hFFFF;

            for (h = 0; h < HOST_COUNT; h = h + 1)
                host_in_data[h] = packets[h];

            cycles = 0;

            while (pending != 16'b0 &&
                   cycles < TIMEOUT_CYCLES) begin

                @(posedge clk);

                for (h = 0; h < HOST_COUNT; h = h + 1) begin
                    if (pending[h] && host_in_ready[h])
                        pending[h] = 1'b0;
                end

                @(negedge clk);

                host_in_valid = pending;

                for (h = 0; h < HOST_COUNT; h = h + 1) begin
                    if (!pending[h])
                        host_in_data[h] = '0;
                end

                cycles = cycles + 1;
            end

            if (pending != 16'b0) begin
                $display("FAIL: Input batch timeout");
                $display("Pending hosts: %h", pending);
                total_errors = total_errors + 1;
                $fatal(1, "Stress command injection failed");
            end
        end
    endtask

    // --------------------------------------------------------
    // COLLECT AND VERIFY ONE RESULT PER HOST
    //
    // Checks:
    // 1. All 16 hosts receive a response.
    // 2. Each response contains the expected data.
    // 3. VALID and DATA remain stable for 12 cycles.
    // 4. All results are accepted.
    // 5. No duplicate or unexpected response appears
    //    during the following drain window.
    // --------------------------------------------------------

    task automatic collect_batch;
        input [15:0][127:0] expected_results;
        input integer round_id;
        input integer traffic_mode;

        reg [15:0] pending;
        integer cycles;
        integer h;
        integer local_errors;

        begin
            pending = 16'hFFFF;
            cycles = 0;
            local_errors = 0;

            host_result_ready = 16'b0;

            // Wait until every host has a pending response.

            while (pending != 16'b0 &&
                   cycles < TIMEOUT_CYCLES) begin

                @(negedge clk);

                for (h = 0; h < HOST_COUNT; h = h + 1) begin
                    if (pending[h] &&
                        host_result_valid[h] === 1'b1) begin
                        pending[h] = 1'b0;
                    end
                end

                cycles = cycles + 1;
            end

            if (pending != 16'b0) begin
                $display(
                    "FAIL: Round %0d mode %0d result timeout",
                    round_id,
                    traffic_mode
                );

                $display("Missing hosts: %h", pending);

                total_errors = total_errors + 1;
                $fatal(1, "Stress result collection failed");
            end

            // Check the expected response for every host.

            for (h = 0; h < HOST_COUNT; h = h + 1) begin
                if (host_result_data[h] !== expected_results[h]) begin

                    local_errors = local_errors + 1;

                    $display(
                        "FAIL: Round %0d mode %0d host %0d data mismatch",
                        round_id,
                        traffic_mode,
                        h
                    );

                    $display("Expected: %h", expected_results[h]);
                    $display("Received: %h", host_result_data[h]);
                end
            end

            // Prolonged backpressure.
            // READY remains low for twelve full clock cycles.

            repeat (12) begin
                @(negedge clk);

                for (h = 0; h < HOST_COUNT; h = h + 1) begin
                    if (
                        host_result_valid[h] !== 1'b1 ||
                        host_result_data[h] !== expected_results[h]
                    ) begin

                        local_errors = local_errors + 1;

                        $display(
                            "FAIL: Round %0d host %0d changed under backpressure",
                            round_id,
                            h
                        );
                    end
                end
            end

            // Release all result channels together.

            @(negedge clk);
            host_result_ready = 16'hFFFF;

            @(posedge clk);
            @(negedge clk);

            host_result_ready = 16'b0;

            operations_completed =
                operations_completed + HOST_COUNT;

            // Drain window: unexpected duplicate responses
            // must not appear after the accepted results.

            repeat (12) begin
                @(negedge clk);

                if (host_result_valid !== 16'b0) begin

                    local_errors = local_errors + 1;

                    $display(
                        "FAIL: Unexpected or duplicate response in round %0d",
                        round_id
                    );

                    $display(
                        "Unexpected valid mask: %h",
                        host_result_valid
                    );
                end
            end

            if (local_errors == 0) begin
                $display(
                    "PASS: Stress round %0d mode %0d",
                    round_id,
                    traffic_mode
                );
            end
            else begin
                total_errors = total_errors + local_errors;

                $display(
                    "FAIL: Stress round %0d mode %0d errors=%0d",
                    round_id,
                    traffic_mode,
                    local_errors
                );
            end
        end
    endtask

    // --------------------------------------------------------
    // GENERATE ONE STRESS ROUND
    //
    // traffic_mode = 1:
    //   All hosts converge on destination (3,3,3).
    //
    // traffic_mode = 2:
    //   All hosts target distinct destinations.
    //
    // Each host and round uses unique operand values.
    // --------------------------------------------------------

    task automatic run_stress_round;
        input integer round_id;
        input integer traffic_mode;

        reg [15:0][PACKET_WIDTH-1:0] packets;
        reg [15:0][127:0] expected_results;

        reg [7:0] dest_x;
        reg [7:0] dest_y;
        reg [7:0] dest_z;

        integer h;
        integer base_value;

        begin
            packets = '0;
            expected_results = '0;

            for (h = 0; h < HOST_COUNT; h = h + 1) begin

                base_value = 10 + (round_id * HOST_COUNT) + h;

                if (traffic_mode == 1) begin

                    // Hotspot convergence.

                    dest_x = 8'd3;
                    dest_y = 8'd3;
                    dest_z = 8'd3;

                end
                else begin

                    // Distributed destinations.
                    // Every host has a distinct Y/Z coordinate.
                    // X changes across rounds to vary link usage.

                    dest_x = 1 + ((h + round_id) % 3);
                    dest_y = h % 4;
                    dest_z = h / 4;

                end

                packets[h] = make_command(
                    dest_x,
                    dest_y,
                    dest_z,

                    OP_ADD,

                    make_vector(base_value),
                    make_vector(2),

                    8'd0,
                    h % 4,
                    h / 4
                );

                expected_results[h] =
                    make_expected(base_value + 2);

            end

            send_batch(packets);

            collect_batch(
                expected_results,
                round_id,
                traffic_mode
            );
        end
    endtask

    // --------------------------------------------------------
    // CHECK ROUTE ERRORS ON ALL 64 NODES
    // --------------------------------------------------------

    task automatic check_all_route_errors;
        integer n;
        integer errors_found;

        begin
            errors_found = 0;

            repeat (8) @(negedge clk);

            for (n = 0; n < 64; n = n + 1) begin

                if (node_route_error[n] !== 7'b0) begin

                    errors_found = errors_found + 1;

                    $display(
                        "ROUTE ERROR: Node %0d = %b",
                        n,
                        node_route_error[n]
                    );

                end

            end

            if (errors_found == 0) begin
                $display(
                    "PASS: All 64 nodes report zero route errors"
                );
            end
            else begin
                total_errors = total_errors + errors_found;

                $display(
                    "FAIL: %0d route errors detected",
                    errors_found
                );
            end
        end
    endtask

    // --------------------------------------------------------
    // MAIN TEST SEQUENCE
    // --------------------------------------------------------

    integer round_index;
    integer errors_before_group;

    initial begin

        rst_n = 1'b0;

        host_in_valid = '0;
        host_in_data = '0;
        host_result_ready = '0;

        tests_passed = 0;
        tests_failed = 0;
        total_errors = 0;
        operations_completed = 0;

        $display("");
        $display("==================================================");
        $display("N200 3D COMPUTE MESH 4X4X4 STRESS VERIFICATION");
        $display("==================================================");
        $display("Compute nodes: 64");
        $display("Host channels: 16");
        $display("Cardinal links: 144 bidirectional");
        $display("Packet width: 184 bits");
        $display("Stress rounds per mode: %0d", STRESS_ROUNDS);

        // Reset.

        repeat (8) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        repeat (8) @(posedge clk);

        // ====================================================
        // TEST 1: HOTSPOT CONVERGENCE
        //
        // Eight rounds.
        // Sixteen hosts per round.
        // All commands target node (3,3,3).
        // ====================================================

        $display("");
        $display("TEST 1: REPEATED HOTSPOT CONVERGENCE");

        errors_before_group = total_errors;

        for (
            round_index = 0;
            round_index < STRESS_ROUNDS;
            round_index = round_index + 1
        ) begin

            run_stress_round(round_index, 1);

        end

        if (total_errors == errors_before_group) begin
            tests_passed = tests_passed + 1;
            $display("PASS: Hotspot stress group");
        end
        else begin
            tests_failed = tests_failed + 1;
            $display("FAIL: Hotspot stress group");
        end

        // ====================================================
        // TEST 2: DISTRIBUTED CONTENTION
        //
        // Eight rounds.
        // Sixteen hosts per round.
        // Distinct destinations and changing X coordinates.
        // ====================================================

        $display("");
        $display("TEST 2: REPEATED DISTRIBUTED CONTENTION");

        errors_before_group = total_errors;

        for (
            round_index = 0;
            round_index < STRESS_ROUNDS;
            round_index = round_index + 1
        ) begin

            run_stress_round(round_index, 2);

        end

        if (total_errors == errors_before_group) begin
            tests_passed = tests_passed + 1;
            $display("PASS: Distributed contention group");
        end
        else begin
            tests_failed = tests_failed + 1;
            $display("FAIL: Distributed contention group");
        end

        // ====================================================
        // TEST 3: ROUTE ERROR CHECK
        // ====================================================

        $display("");
        $display("TEST 3: ALL 64 NODE ROUTE ERROR CHECK");

        errors_before_group = total_errors;

        check_all_route_errors();

        if (total_errors == errors_before_group) begin
            tests_passed = tests_passed + 1;
        end
        else begin
            tests_failed = tests_failed + 1;
        end

        // ====================================================
        // FINAL SUMMARY
        // ====================================================

        $display("");
        $display("==================================================");
        $display("N200 3D COMPUTE MESH STRESS SUMMARY");
        $display("==================================================");

        $display("Passed groups: %0d", tests_passed);
        $display("Failed groups: %0d", tests_failed);
        $display("Total errors: %0d", total_errors);

        $display(
            "Operations completed: %0d",
            operations_completed
        );

        $display(
            "Expected operations: %0d",
            2 * STRESS_ROUNDS * HOST_COUNT
        );

        if (
            tests_passed == 3 &&
            tests_failed == 0 &&
            total_errors == 0 &&
            operations_completed ==
                (2 * STRESS_ROUNDS * HOST_COUNT)
        ) begin

            $display("");
            $display("RESULT: PASS");
            $display("N200 3D COMPUTE MESH STRESS TESTS PASSED");

            $finish;

        end
        else begin

            $display("");
            $display("RESULT: FAIL");

            $fatal(
                1,
                "N200 3D COMPUTE MESH STRESS VERIFICATION FAILED"
            );

        end

    end

    // --------------------------------------------------------
    // GLOBAL WATCHDOG
    // --------------------------------------------------------

    initial begin

        #20000000;

        $fatal(
            1,
            "N200 3D COMPUTE MESH STRESS WATCHDOG TIMEOUT"
        );

    end

endmodule


`timescale 1ns/1ps

module tb_n200_3d_compute_mesh_4x4x4_saturation;

    // ========================================================
    // CONFIGURATION
    // ========================================================

    localparam integer COORD_WIDTH = 8;
    localparam integer PACKET_WIDTH = 184;
    localparam integer HOST_COUNT = 16;
    localparam integer NODE_COUNT = 64;

    localparam integer OPS_PER_HOST = 256;
    localparam integer TOTAL_OPERATIONS =
        HOST_COUNT * OPS_PER_HOST;

    localparam integer MAX_OUTSTANDING = 8;
    localparam integer QUEUE_DEPTH = 32;

    localparam integer MAX_CYCLES = 200000;

    localparam integer DIRECTED_LINKS = 288;

    localparam [1:0] OP_ADD = 2'b00;

    localparam integer MODE_HOTSPOT = 0;
    localparam integer MODE_DISTRIBUTED = 1;

    // ========================================================
    // SIGNALS
    // ========================================================

    reg clk;
    reg rst_n;

    reg phase_active;
    integer phase_mode;

    reg [15:0] host_in_valid;
    wire [15:0] host_in_ready;

    reg [15:0][PACKET_WIDTH-1:0] host_in_data;

    wire [15:0] host_result_valid;
    reg [15:0] host_result_ready;

    wire [15:0][127:0] host_result_data;

    wire [63:0][6:0] node_route_error;

    // ========================================================
    // PER-HOST SCOREBOARD
    // ========================================================

    integer issued [0:15];
    integer received [0:15];

    integer q_head [0:15];
    integer q_tail [0:15];
    integer q_count [0:15];

    reg [127:0] expected_queue
        [0:15][0:QUEUE_DEPTH-1];

    integer latency_queue
        [0:15][0:QUEUE_DEPTH-1];

    integer max_outstanding_seen [0:15];
    integer host_stall_cycles [0:15];

    // ========================================================
    // GLOBAL METRICS
    // ========================================================

    integer cycle_count;

    integer accepted_count;
    integer completed_count;

    integer data_errors;
    integer unexpected_responses;
    integer route_errors;

    integer total_latency;
    integer min_latency;
    integer max_latency;

    integer first_accept_cycle;
    integer last_complete_cycle;
    integer measurement_cycles;

    integer total_link_transfers;
    integer direction_transfers [0:5];

    integer injection_stall_cycles;

    integer h;
    integer n;
    integer p;

    integer latency_value;

    real average_latency;
    real throughput_ops_per_cycle;
    real link_utilization;
    real fairness_index;

    real fairness_sum;
    real fairness_square_sum;

    integer phase_pass;
    integer overall_pass;

    // ========================================================
    // DEVICE UNDER TEST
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
    // VECTOR GENERATION
    // ========================================================

    function automatic [63:0] make_vector;
        input integer value;

        reg [15:0] lane;

        begin
            lane = value;
            make_vector = {lane, lane, lane, lane};
        end
    endfunction

    function automatic [127:0] make_expected;
        input integer value;

        reg [31:0] lane;

        begin
            lane = value;
            make_expected = {lane, lane, lane, lane};
        end
    endfunction

    function automatic [127:0] expected_for;
        input integer host;
        input integer sequence_number;

        integer a;
        integer b;

        begin

            a = 1 + (
                (host * 37 + sequence_number * 11) % 1000
            );

            b = 2 + (
                (host * 13 + sequence_number * 7) % 50
            );

            expected_for = make_expected(a + b);

        end
    endfunction

    // ========================================================
    // FIXED DESTINATION PER HOST
    //
    // This is necessary because the current packet protocol
    // does not contain a transaction identifier.
    //
    // Each host therefore sends all its operations to one
    // fixed destination during each phase.
    //
    // This allows reliable FIFO response correlation while
    // multiple operations are outstanding.
    // ========================================================

    function automatic [23:0] destination_for;
        input integer host;
        input integer mode;

        reg [7:0] dx;
        reg [7:0] dy;
        reg [7:0] dz;

        begin

            if (mode == MODE_HOTSPOT) begin

                dx = 8'd3;
                dy = 8'd3;
                dz = 8'd3;

            end
            else begin

                dx = 1 + (host % 3);
                dy = (host / 3) % 4;
                dz = host / 12;

            end

            destination_for = {dx, dy, dz};

        end
    endfunction

    // ========================================================
    // COMMAND GENERATOR
    // ========================================================

    function automatic [PACKET_WIDTH-1:0] make_command;
        input integer host;
        input integer sequence_number;
        input integer mode;

        reg [7:0] dx;
        reg [7:0] dy;
        reg [7:0] dz;

        reg [7:0] source_y;
        reg [7:0] source_z;

        reg [23:0] destination;

        integer a;
        integer b;

        begin

            destination = destination_for(host, mode);

            dx = destination[23:16];
            dy = destination[15:8];
            dz = destination[7:0];

            source_y = host % 4;
            source_z = host / 4;

            a = 1 + (
                (host * 37 + sequence_number * 11) % 1000
            );

            b = 2 + (
                (host * 13 + sequence_number * 7) % 50
            );

            make_command = {
                dx,
                dy,
                dz,

                OP_ADD,

                make_vector(a),
                make_vector(b),

                8'd0,
                source_y,
                source_z,

                6'b0
            };

        end
    endfunction

    // ========================================================
    // HOST TRAFFIC GENERATOR
    //
    // One command is held stable until accepted.
    //
    // A host may have up to MAX_OUTSTANDING operations
    // accepted but not yet returned.
    // ========================================================

    integer drive_h;

    always @(negedge clk) begin

        if (!rst_n || !phase_active) begin

            host_in_valid = 16'b0;
            host_in_data = '0;

        end
        else begin

            for (
                drive_h = 0;
                drive_h < HOST_COUNT;
                drive_h = drive_h + 1
            ) begin

                if (
                    !host_in_valid[drive_h] &&
                    issued[drive_h] < OPS_PER_HOST &&
                    q_count[drive_h] < MAX_OUTSTANDING
                ) begin

                    host_in_valid[drive_h] = 1'b1;

                    host_in_data[drive_h] =
                        make_command(
                            drive_h,
                            issued[drive_h],
                            phase_mode
                        );

                end

            end

        end

    end

    // ========================================================
    // MONITOR
    //
    // Responses are processed before command acceptance.
    // This permits simultaneous response consumption and
    // new command acceptance for the same host.
    // ========================================================

    always @(posedge clk) begin

        if (!rst_n) begin

            cycle_count = 0;

        end
        else if (phase_active) begin

            cycle_count = cycle_count + 1;

            // ------------------------------------------------
            // ROUTE ERROR MONITOR
            // ------------------------------------------------

            for (n = 0; n < NODE_COUNT; n = n + 1) begin

                if (node_route_error[n] !== 7'b0)
                    route_errors = route_errors + 1;

            end

            // ------------------------------------------------
            // LINK TRANSFER MONITOR
            //
            // Ports:
            // 0 = +X
            // 1 = -X
            // 2 = +Y
            // 3 = -Y
            // 4 = +Z
            // 5 = -Z
            //
            // Only successful valid/ready transfers count.
            // Boundary ports are naturally excluded because
            // they have no successful physical transfer.
            // ------------------------------------------------

            if (accepted_count > 0) begin

                for (n = 0; n < NODE_COUNT; n = n + 1) begin

                    for (p = 0; p < 6; p = p + 1) begin

                        if (
                            dut.node_net_out_valid[n][p] &&
                            dut.node_net_out_ready[n][p]
                        ) begin

                            total_link_transfers =
                                total_link_transfers + 1;

                            direction_transfers[p] =
                                direction_transfers[p] + 1;

                        end

                    end

                end

            end

            // ------------------------------------------------
            // HOST RESPONSE HANDSHAKES
            // ------------------------------------------------

            for (h = 0; h < HOST_COUNT; h = h + 1) begin

                if (
                    host_result_valid[h] &&
                    host_result_ready[h]
                ) begin

                    if (q_count[h] <= 0) begin

                        unexpected_responses =
                            unexpected_responses + 1;

                        $display(
                            "ERROR: Unexpected response host=%0d cycle=%0d",
                            h,
                            cycle_count
                        );

                    end
                    else begin

                        latency_value =
                            cycle_count -
                            latency_queue[h][q_head[h]];

                        total_latency =
                            total_latency + latency_value;

                        if (latency_value < min_latency)
                            min_latency = latency_value;

                        if (latency_value > max_latency)
                            max_latency = latency_value;

                        if (
                            host_result_data[h] !==
                            expected_queue[h][q_head[h]]
                        ) begin

                            data_errors = data_errors + 1;

                            $display(
                                "ERROR: Data mismatch host=%0d received=%0d",
                                h,
                                received[h]
                            );

                            $display(
                                "Expected=%h Received=%h",
                                expected_queue[h][q_head[h]],
                                host_result_data[h]
                            );

                        end

                        q_head[h] =
                            (q_head[h] + 1) % QUEUE_DEPTH;

                        q_count[h] = q_count[h] - 1;

                        received[h] = received[h] + 1;

                        completed_count =
                            completed_count + 1;

                        last_complete_cycle = cycle_count;

                    end

                end

            end

            // ------------------------------------------------
            // COMMAND ACCEPTANCE
            // ------------------------------------------------

            for (h = 0; h < HOST_COUNT; h = h + 1) begin

                if (
                    host_in_valid[h] &&
                    host_in_ready[h]
                ) begin

                    if (
                        q_count[h] >= QUEUE_DEPTH ||
                        issued[h] >= OPS_PER_HOST
                    ) begin

                        data_errors = data_errors + 1;

                        $display(
                            "ERROR: Scoreboard overflow or invalid issue host=%0d",
                            h
                        );

                    end
                    else begin

                        if (accepted_count == 0)
                            first_accept_cycle = cycle_count;

                        expected_queue[h][q_tail[h]] =
                            expected_for(h, issued[h]);

                        latency_queue[h][q_tail[h]] =
                            cycle_count;

                        q_tail[h] =
                            (q_tail[h] + 1) % QUEUE_DEPTH;

                        q_count[h] = q_count[h] + 1;

                        issued[h] = issued[h] + 1;

                        accepted_count =
                            accepted_count + 1;

                        if (
                            q_count[h] >
                            max_outstanding_seen[h]
                        ) begin

                            max_outstanding_seen[h] =
                                q_count[h];

                        end

                    end

                    // The handshake has consumed this command.
                    // Nonblocking assignment avoids changing
                    // the interface during the active edge.

                    host_in_valid[h] <= 1'b0;

                end
                else if (
                    host_in_valid[h] &&
                    !host_in_ready[h]
                ) begin

                    host_stall_cycles[h] =
                        host_stall_cycles[h] + 1;

                    injection_stall_cycles =
                        injection_stall_cycles + 1;

                end

            end

        end

    end

    // ========================================================
    // PHASE EXECUTION
    // ========================================================

    task run_phase;

        input integer mode;

        integer init_h;
        integer init_p;

        real host_rate;

        begin

            // --------------------------------------------
            // QUIESCE
            // --------------------------------------------

            @(negedge clk);

            phase_active = 1'b0;

            host_in_valid = 16'b0;
            host_in_data = '0;

            repeat (4) @(negedge clk);

            // --------------------------------------------
            // RESET PHASE COUNTERS
            // --------------------------------------------

            phase_mode = mode;

            cycle_count = 0;

            accepted_count = 0;
            completed_count = 0;

            data_errors = 0;
            unexpected_responses = 0;
            route_errors = 0;

            total_latency = 0;

            min_latency = 32'h7fffffff;
            max_latency = 0;

            first_accept_cycle = 0;
            last_complete_cycle = 0;
            measurement_cycles = 0;

            total_link_transfers = 0;
            injection_stall_cycles = 0;

            average_latency = 0.0;
            throughput_ops_per_cycle = 0.0;
            link_utilization = 0.0;
            fairness_index = 0.0;

            fairness_sum = 0.0;
            fairness_square_sum = 0.0;

            phase_pass = 0;

            for (init_p = 0; init_p < 6; init_p = init_p + 1)
                direction_transfers[init_p] = 0;

            for (
                init_h = 0;
                init_h < HOST_COUNT;
                init_h = init_h + 1
            ) begin

                issued[init_h] = 0;
                received[init_h] = 0;

                q_head[init_h] = 0;
                q_tail[init_h] = 0;
                q_count[init_h] = 0;

                max_outstanding_seen[init_h] = 0;
                host_stall_cycles[init_h] = 0;

            end

            // --------------------------------------------
            // START PHASE
            // --------------------------------------------

            if (mode == MODE_HOTSPOT) begin

                $display("");
                $display("==================================================");
                $display("PHASE 1: HOTSPOT SATURATION");
                $display("Destination: (3,3,3)");
                $display("==================================================");

            end
            else begin

                $display("");
                $display("==================================================");
                $display("PHASE 2: DISTRIBUTED SATURATION");
                $display("Fixed destination per host");
                $display("==================================================");

            end

            $display("Hosts: %0d", HOST_COUNT);
            $display("Operations per host: %0d", OPS_PER_HOST);
            $display("Total operations: %0d", TOTAL_OPERATIONS);
            $display("Maximum outstanding per host: %0d",
                     MAX_OUTSTANDING);

            @(negedge clk);
            phase_active = 1'b1;

            // --------------------------------------------
            // WAIT FOR COMPLETION OR TIMEOUT
            // --------------------------------------------

            while (
                completed_count < TOTAL_OPERATIONS &&
                cycle_count < MAX_CYCLES
            ) begin

                @(negedge clk);

            end

            // --------------------------------------------
            // STOP TRAFFIC
            // --------------------------------------------

            @(negedge clk);

            phase_active = 1'b0;

            host_in_valid = 16'b0;
            host_in_data = '0;

            host_result_ready = 16'hFFFF;

            repeat (4) @(negedge clk);

            // --------------------------------------------
            // METRIC CALCULATIONS
            // --------------------------------------------

            measurement_cycles =
                last_complete_cycle -
                first_accept_cycle + 1;

            if (completed_count > 0) begin

                average_latency =
                    total_latency * 1.0 /
                    completed_count;

            end

            if (measurement_cycles > 0) begin

                throughput_ops_per_cycle =
                    completed_count * 1.0 /
                    measurement_cycles;

                link_utilization =
                    total_link_transfers * 100.0 /
                    (DIRECTED_LINKS * measurement_cycles);

            end

            // Jain fairness index based on per-host
            // completed operations over the measurement window.

            for (
                init_h = 0;
                init_h < HOST_COUNT;
                init_h = init_h + 1
            ) begin

                host_rate = received[init_h] * 1.0;

                fairness_sum =
                    fairness_sum + host_rate;

             

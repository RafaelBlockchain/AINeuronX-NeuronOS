
`timescale 1ns/1ps

module tb_n200_3d_compute_mesh_4x4x4_extended;

    localparam integer COORD_WIDTH = 8;
    localparam integer PACKET_WIDTH = 184;
    localparam integer HOST_COUNT = 16;

    localparam integer OPS_PER_HOST = 24;
    localparam integer TOTAL_OPERATIONS = HOST_COUNT * OPS_PER_HOST;

    localparam integer MAX_CYCLES = 200000;

    localparam [1:0] OP_ADD = 2'b00;

    reg clk;
    reg rst_n;

    reg [15:0] host_in_valid;
    wire [15:0] host_in_ready;

    reg [15:0][PACKET_WIDTH-1:0] host_in_data;

    wire [15:0] host_result_valid;
    reg [15:0] host_result_ready;

    wire [15:0][127:0] host_result_data;

    wire [63:0][6:0] node_route_error;

    integer issued [0:15];
    integer received [0:15];

    integer outstanding [0:15];
    reg [127:0] expected_data [0:15];

    integer issue_cycle [0:15];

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

    integer h;
    integer n;
    integer seq;
    integer base_value;
    integer add_value;
    integer latency_value;

    real average_latency;
    real throughput_ops_per_cycle;

    // --------------------------------------------------------
    // DEVICE UNDER TEST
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
    // DATA GENERATION
    // --------------------------------------------------------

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
            a = 1 + ((host * 37 +
                      sequence_number * 11) % 1000);

            b = 2 + ((host * 13 +
                      sequence_number * 7) % 50);

            expected_for = make_expected(a + b);
        end
    endfunction

    // --------------------------------------------------------
    // COMMAND GENERATOR
    //
    // Every fourth command targets the hotspot (3,3,3).
    // Other commands use distributed destinations.
    //
    // Source coordinates:
    // X = 0
    // Y = HOST_ID % 4
    // Z = HOST_ID / 4
    // --------------------------------------------------------

    function automatic [PACKET_WIDTH-1:0] make_command;
        input integer host;
        input integer sequence_number;

        reg [7:0] dx;
        reg [7:0] dy;
        reg [7:0] dz;

        // Explicit-width source coordinates.
        reg [7:0] source_y;
        reg [7:0] source_z;

        integer a;
        integer b;

        begin

            if ((sequence_number % 4) == 0) begin
                dx = 8'd3;
                dy = 8'd3;
                dz = 8'd3;
            end
            else begin
                dx = 1 + ((host + sequence_number) % 3);
                dy = (host + sequence_number) % 4;
                dz = ((host / 4) +
                      (sequence_number / 4)) % 4;
            end

            a = 1 + ((host * 37 +
                      sequence_number * 11) % 1000);

            b = 2 + ((host * 13 +
                      sequence_number * 7) % 50);

            // Explicit 8-bit source coordinate assignment.
            source_y = host % 4;
            source_z = host / 4;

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

    // --------------------------------------------------------
    // TRANSACTION MONITOR AND SCOREBOARD
    //
    // One outstanding command per host.
    // Responses are checked in source-host order.
    //
    // All accounting is performed at the active clock edge.
    // --------------------------------------------------------

    always @(posedge clk) begin

        if (!rst_n) begin
            cycle_count = 0;
        end
        else begin

            cycle_count = cycle_count + 1;

            // --------------------------------------------
            // ROUTING DIAGNOSTICS
            // --------------------------------------------

            for (n = 0; n < 64; n = n + 1) begin

                if (node_route_error[n] !== 7'b0) begin
                    route_errors = route_errors + 1;
                end

            end

            // --------------------------------------------
            // RESPONSE HANDSHAKES
            // --------------------------------------------

            for (h = 0; h < HOST_COUNT; h = h + 1) begin

                if (
                    host_result_valid[h] &&
                    host_result_ready[h]
                ) begin

                    if (outstanding[h] == 0) begin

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
                            cycle_count - issue_cycle[h];

                        total_latency =
                            total_latency + latency_value;

                        if (latency_value < min_latency)
                            min_latency = latency_value;

                        if (latency_value > max_latency)
                            max_latency = latency_value;

                        if (
                            host_result_data[h] !==
                            expected_data[h]
                        ) begin

                            data_errors = data_errors + 1;

                            $display(
                                "ERROR: Data mismatch host=%0d sequence=%0d",
                                h,
                                received[h]
                            );

                            $display(
                                "Expected=%h Received=%h",
                                expected_data[h],
                                host_result_data[h]
                            );

                        end

                        outstanding[h] = 0;

                        received[h] = received[h] + 1;

                        completed_count =
                            completed_count + 1;

                        last_complete_cycle = cycle_count;

                    end

                end

            end

            // --------------------------------------------
            // COMMAND HANDSHAKES
            // --------------------------------------------

            for (h = 0; h < HOST_COUNT; h = h + 1) begin

                if (
                    host_in_valid[h] &&
                    host_in_ready[h]
                ) begin

                    if (
                        outstanding[h] != 0 ||
                        issued[h] >= OPS_PER_HOST
                    ) begin

                        $display(
                            "ERROR: Invalid command handshake host=%0d",
                            h
                        );

                        data_errors = data_errors + 1;

                    end
                    else begin

                        if (accepted_count == 0)
                            first_accept_cycle = cycle_count;

                        outstanding[h] = 1;

                        issue_cycle[h] = cycle_count;

                        expected_data[h] =
                            expected_for(h, issued[h]);

                        issued[h] = issued[h] + 1;

                        accepted_count =
                            accepted_count + 1;

                    end

                end

            end

        end

    end

    // --------------------------------------------------------
    // INITIALIZATION
    // --------------------------------------------------------

    initial begin

        rst_n = 1'b0;

        host_in_valid = 16'b0;
        host_in_data = '0;

        host_result_ready = 16'b0;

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

        average_latency = 0.0;
        throughput_ops_per_cycle = 0.0;

        for (h = 0; h < HOST_COUNT; h = h + 1) begin
            issued[h] = 0;
            received[h] = 0;
            outstanding[h] = 0;
            expected_data[h] = 128'b0;
            issue_cycle[h] = 0;
        end

        $display("");
        $display("==================================================");
        $display("N200 3D COMPUTE MESH EXTENDED VERIFICATION");
        $display("==================================================");

        $display("Nodes: 64");
        $display("Hosts: 16");
        $display("Operations per host: %0d", OPS_PER_HOST);
        $display("Total expected operations: %0d",
                 TOTAL_OPERATIONS);

        // --------------------------------------------
        // RESET
        // --------------------------------------------

        repeat (8) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        // --------------------------------------------
        // SUSTAINED MULTI-HOST TRAFFIC
        //
        // No global batch barrier.
        // Each host issues a new command after its
        // previous response has been accepted.
        // --------------------------------------------

        while (
            completed_count < TOTAL_OPERATIONS &&
            cycle_count < MAX_CYCLES
        ) begin

            @(negedge clk);

            // Periodic host-side backpressure.
            // Three cycles blocked in each 20-cycle period.

            if ((cycle_count % 20) < 3)
                host_result_ready = 16'b0;
            else
                host_result_ready = 16'hFFFF;

            // Independently schedule each host.

            for (h = 0; h < HOST_COUNT; h = h + 1) begin

                if (
                    outstanding[h] == 0 &&
                    issued[h] < OPS_PER_HOST
                ) begin

                    host_in_valid[h] = 1'b1;

                    host_in_data[h] =
                        make_command(h, issued[h]);

                end
                else begin

                    host_in_valid[h] = 1'b0;
                    host_in_data[h] = '0;

                end

            end

            @(posedge clk);
            #1;

        end

        // --------------------------------------------
        // STOP INPUTS AND DRAIN
        // --------------------------------------------

        @(negedge clk);

        host_in_valid = 16'b0;
        host_in_data = '0;

        host_result_ready = 16'hFFFF;

        repeat (20) begin
            @(posedge clk);
            #1;
        end

        // --------------------------------------------
        // FINAL ACCOUNTING
        // --------------------------------------------

        measurement_cycles =
            last_complete_cycle - first_accept_cycle + 1;

        if (completed_count > 0) begin
            average_latency =
                total_latency * 1.0 / completed_count;
        end

        if (measurement_cycles > 0) begin
            throughput_ops_per_cycle =
                completed_count * 1.0 /
                measurement_cycles;
        end

        $display("");
        $display("==================================================");
        $display("EXTENDED VERIFICATION METRICS");
        $display("==================================================");

        $display("Accepted operations: %0d", accepted_count);
        $display("Completed operations: %0d", completed_count);
        $display("Expected operations: %0d", TOTAL_OPERATIONS);

        $display("Measurement cycles: %0d", measurement_cycles);

        $display("Average latency: %0.3f cycles",
                 average_latency);

        $display("Minimum latency: %0d cycles", min_latency);
        $display("Maximum latency: %0d cycles", max_latency);

        $display("Throughput: %0.6f operations/cycle",
                 throughput_ops_per_cycle);

        $display("Data errors: %0d", data_errors);

        $display("Unexpected/duplicate responses: %0d",
                 unexpected_responses);

        $display("Route error samples: %0d", route_errors);

        // --------------------------------------------
        // PER-HOST ACCOUNTING
        // --------------------------------------------

        $display("");
        $display("PER-HOST TRANSACTION ACCOUNTING");

        for (h = 0; h < HOST_COUNT; h = h + 1) begin

            $display(
                "Host %0d: issued=%0d received=%0d outstanding=%0d",
                h,
                issued[h],
                received[h],
                outstanding[h]
            );

            if (
                issued[h] != OPS_PER_HOST ||
                received[h] != OPS_PER_HOST ||
                outstanding[h] != 0
            ) begin
                data_errors = data_errors + 1;
            end

        end

        // --------------------------------------------
        // FINAL PASS / FAIL
        // --------------------------------------------

        $display("");
        $display("==================================================");

        if (
            accepted_count == TOTAL_OPERATIONS &&
            completed_count == TOTAL_OPERATIONS &&
            data_errors == 0 &&
            unexpected_responses == 0 &&
            route_errors == 0 &&
            cycle_count < MAX_CYCLES
        ) begin

            $display("RESULT: PASS");
            $display("N200 EXTENDED VERIFICATION PASSED");

            $finish;

        end
        else begin

            $display("RESULT: FAIL");

            $fatal(
                1,
                "N200 EXTENDED RELIABILITY VERIFICATION FAILED"
            );

        end

    end

endmodule

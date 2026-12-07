`timescale 1ns/1ps

module tb_n200_3d_cardinal_2x2x2;

    localparam int DATA_WIDTH   = 16;
    localparam int VECTOR_LANES = 4;
    localparam int COORD_WIDTH  = 8;

    localparam int PAYLOAD_WIDTH =
        DATA_WIDTH * VECTOR_LANES;

    localparam int PACKET_WIDTH =
        (3 * COORD_WIDTH) + PAYLOAD_WIDTH;

    logic clk;
    logic rst_n;

    logic [7:0] local_in_valid;
    logic [7:0] local_in_ready;

    logic [7:0][PACKET_WIDTH-1:0] local_in_data;

    logic [7:0] local_out_valid;
    logic [7:0] local_out_ready;

    logic [7:0][PACKET_WIDTH-1:0] local_out_data;

    int tests_passed;
    int tests_failed;

    // ========================================================
    // DEVICE UNDER TEST
    // ========================================================

    AINeuronX_N200_3D_CARDINAL_2X2X2 #(
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES),
        .COORD_WIDTH(COORD_WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),

        .local_in_valid(local_in_valid),
        .local_in_ready(local_in_ready),
        .local_in_data(local_in_data),

        .local_out_valid(local_out_valid),
        .local_out_ready(local_out_ready),
        .local_out_data(local_out_data)
    );

    // ========================================================
    // CLOCK GENERATION
    // ========================================================

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // ========================================================
    // PACKET GENERATOR
    // Packet format: {DEST_X, DEST_Y, DEST_Z, PAYLOAD}
    // ========================================================

    function automatic logic [PACKET_WIDTH-1:0] make_packet(
        input int dest_id,
        input logic [PAYLOAD_WIDTH-1:0] payload
    );

        logic [COORD_WIDTH-1:0] dx;
        logic [COORD_WIDTH-1:0] dy;
        logic [COORD_WIDTH-1:0] dz;

        begin
            dx = dest_id % 2;
            dy = (dest_id / 2) % 2;
            dz = dest_id / 4;

            make_packet = {dx, dy, dz, payload};
        end

    endfunction

    // ========================================================
    // INJECT ONE PACKET
    // ========================================================

    task automatic inject_packet(
        input int source_id,
        input int dest_id,
        input logic [PAYLOAD_WIDTH-1:0] payload
    );

        int timeout_count;

        begin : INJECT_PACKET_BODY

            timeout_count = 0;

            @(negedge clk);

            while (!local_in_ready[source_id]) begin

                @(negedge clk);

                timeout_count++;

                if (timeout_count > 100) begin

                    $error(
                        "Injection timeout: source %0d destination %0d",
                        source_id,
                        dest_id
                    );

                    tests_failed++;

                    disable INJECT_PACKET_BODY;

                end

            end

            local_in_data[source_id] =
                make_packet(dest_id, payload);

            local_in_valid[source_id] = 1'b1;

            @(posedge clk);

            @(negedge clk);

            local_in_valid[source_id] = 1'b0;

        end

    endtask

    // ========================================================
    // RECEIVE AND VERIFY ONE PACKET
    // ========================================================

    task automatic receive_packet(
        input int dest_id,
        input logic [PAYLOAD_WIDTH-1:0] expected_payload
    );

        int timeout_count;

        logic [PACKET_WIDTH-1:0] received_packet;

        begin : RECEIVE_PACKET_BODY

            timeout_count = 0;

            while (!local_out_valid[dest_id]) begin

                @(negedge clk);

                timeout_count++;

                if (timeout_count > 300) begin

                    $error(
                        "Receive timeout: destination %0d",
                        dest_id
                    );

                    tests_failed++;

                    disable RECEIVE_PACKET_BODY;

                end

            end

            received_packet = local_out_data[dest_id];

            if (
                received_packet[PAYLOAD_WIDTH-1:0]
                !== expected_payload
            ) begin

                $error(
                    "Payload mismatch at destination %0d",
                    dest_id
                );

                tests_failed++;

            end
            else begin

                tests_passed++;

            end

            // Complete local output handshake.

            local_out_ready[dest_id] = 1'b1;

            @(posedge clk);

            @(negedge clk);

            local_out_ready[dest_id] = 1'b0;

        end

    endtask

    // ========================================================
    // TEST 1: ALL 64 SOURCE/DESTINATION COMBINATIONS
    // ========================================================

    task automatic test_all_routes;

        logic [PAYLOAD_WIDTH-1:0] payload;

        begin

            $display("");
            $display("TEST 1: ALL 64 ROUTING COMBINATIONS");

            for (int source = 0; source < 8; source++) begin

                for (int dest = 0; dest < 8; dest++) begin

                    payload = '0;

                    payload[7:0] = source;
                    payload[15:8] = dest;
                    payload[31:16] = source * 100 + dest;

                    inject_packet(source, dest, payload);

                    receive_packet(dest, payload);

                end

            end

            $display("TEST 1 COMPLETED");

        end

    endtask

    // ========================================================
    // TEST 2: DESTINATION BACKPRESSURE
    // ========================================================

    task automatic test_backpressure;

        logic [PAYLOAD_WIDTH-1:0] payload;

        logic [PACKET_WIDTH-1:0] held_packet;

        begin

            $display("");
            $display("TEST 2: DESTINATION BACKPRESSURE");

            payload = '0;
            payload[31:0] = 32'hA55A1234;

            // Keep destination 7 blocked.

            local_out_ready[7] = 1'b0;

            inject_packet(0, 7, payload);

            // Wait for the packet to reach destination 7.

            repeat (20) @(negedge clk);

            if (!local_out_valid[7]) begin

                $error(
                    "Backpressure test: packet did not arrive"
                );

                tests_failed++;

            end
            else begin

                held_packet = local_out_data[7];

                // Verify valid and data stability.

                repeat (5) begin

                    @(negedge clk);

                    if (
                        !local_out_valid[7] ||
                        local_out_data[7] !== held_packet
                    ) begin

                        $error(
                            "Backpressure violation at destination 7"
                        );

                        tests_failed++;

                    end

                end

                if (
                    held_packet[PAYLOAD_WIDTH-1:0]
                    === payload
                ) begin

                    tests_passed++;

                end
                else begin

                    $error(
                        "Backpressure packet corruption"
                    );

                    tests_failed++;

                end

                // Release destination.

                local_out_ready[7] = 1'b1;

                @(posedge clk);

                @(negedge clk);

                local_out_ready[7] = 1'b0;

            end

            $display("TEST 2 COMPLETED");

        end

    endtask

    // ========================================================
    // TEST 3: SIMULTANEOUS INDEPENDENT TRANSFERS
    // ========================================================

    task automatic test_simultaneous_transfers;

        logic [PAYLOAD_WIDTH-1:0] payload_a;
        logic [PAYLOAD_WIDTH-1:0] payload_b;

        begin

            $display("");
            $display(
                "TEST 3: SIMULTANEOUS INDEPENDENT TRANSFERS"
            );

            payload_a = '0;
            payload_b = '0;

            payload_a[31:0] = 32'h11112222;
            payload_b[31:0] = 32'h33334444;

            // Node 0 -> Node 1.
            // Node 4 -> Node 5.

            @(negedge clk);

            wait (
                local_in_ready[0] &&
                local_in_ready[4]
            );

            local_in_data[0] = make_packet(1, payload_a);
            local_in_data[4] = make_packet(5, payload_b);

            local_in_valid[0] = 1'b1;
            local_in_valid[4] = 1'b1;

            @(posedge clk);

            @(negedge clk);

            local_in_valid[0] = 1'b0;
            local_in_valid[4] = 1'b0;

            // Receive both packets independently.

            fork

                begin
                    receive_packet(1, payload_a);
                end

                begin
                    receive_packet(5, payload_b);
                end

            join

            $display("TEST 3 COMPLETED");

        end

    endtask

    // ========================================================
    // MAIN TEST SEQUENCE
    // ========================================================

    initial begin

        rst_n = 1'b0;

        local_in_valid = '0;
        local_in_data = '0;

        local_out_ready = '0;

        tests_passed = 0;
        tests_failed = 0;

        repeat (5) @(posedge clk);

        @(negedge clk);

        rst_n = 1'b1;

        repeat (3) @(posedge clk);

        $display("");
        $display("========================================");
        $display("N200 3D CARDINAL 2X2X2 VERIFICATION");
        $display("========================================");

        test_all_routes();

        test_backpressure();

        test_simultaneous_transfers();

        repeat (5) @(posedge clk);

        $display("");
        $display("========================================");
        $display("VERIFICATION SUMMARY");
        $display("========================================");

        $display("Passed: %0d", tests_passed);
        $display("Failed: %0d", tests_failed);

        if (tests_failed == 0) begin

            $display("RESULT: PASS");
            $display("========================================");

            $finish;

        end
        else begin

            $display("RESULT: FAIL");
            $display("========================================");

            // Force non-zero simulation exit status.
            // GitHub Actions must fail this verification.

            $fatal(
                1,
                "N200 3D CARDINAL 2X2X2 VERIFICATION FAILED"
            );

        end

    end

    // ========================================================
    // GLOBAL SIMULATION WATCHDOG
    // ========================================================

    initial begin

        #1000000;

        $fatal(
            1,
            "GLOBAL TESTBENCH TIMEOUT"
        );

    end

endmodule

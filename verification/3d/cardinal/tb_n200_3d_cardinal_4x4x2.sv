
`timescale 1ns/1ps

module tb_n200_3d_cardinal_4x4x2;

    // ============================================================
    // CONFIGURATION
    // ============================================================

    localparam integer DATA_WIDTH   = 16;
    localparam integer VECTOR_LANES = 4;
    localparam integer COORD_WIDTH  = 8;

    localparam integer X_SIZE = 4;
    localparam integer Y_SIZE = 4;
    localparam integer Z_SIZE = 2;

    localparam integer ROUTER_COUNT =
        X_SIZE * Y_SIZE * Z_SIZE;

    localparam integer PAYLOAD_WIDTH =
        DATA_WIDTH * VECTOR_LANES;

    localparam integer PACKET_WIDTH =
        (3 * COORD_WIDTH) + PAYLOAD_WIDTH;

    localparam integer MAX_WAIT_CYCLES = 300;

    localparam integer EXPECTED_TESTS = 1031;

    // ============================================================
    // INTERFACE
    // ============================================================

    reg clk;
    reg rst_n;

    reg [31:0] local_in_valid;
    wire [31:0] local_in_ready;

    reg [31:0][PACKET_WIDTH-1:0] local_in_data;

    wire [31:0] local_out_valid;
    reg [31:0] local_out_ready;

    wire [31:0][PACKET_WIDTH-1:0] local_out_data;

    // ============================================================
    // TEST COUNTERS
    // ============================================================

    integer tests_passed;
    integer tests_failed;

    // ============================================================
    // DEVICE UNDER TEST
    // ============================================================

    AINeuronX_N200_3D_CARDINAL_4X4X2 #(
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

    // ============================================================
    // CLOCK
    // ============================================================

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // ============================================================
    // ROUTER COORDINATES
    //
    // ID = X + 4*Y + 16*Z
    // ============================================================

    function integer router_x(input integer id);
        begin
            router_x = id % X_SIZE;
        end
    endfunction

    function integer router_y(input integer id);
        begin
            router_y = (id / X_SIZE) % Y_SIZE;
        end
    endfunction

    function integer router_z(input integer id);
        begin
            router_z = id / (X_SIZE * Y_SIZE);
        end
    endfunction

    // ============================================================
    // PAYLOAD GENERATOR
    // ============================================================

    function [PAYLOAD_WIDTH-1:0] make_payload(
        input integer source,
        input integer destination
    );

        reg [PAYLOAD_WIDTH-1:0] payload;
        integer lane;

        begin
            payload = '0;

            for (
                lane = 0;
                lane < VECTOR_LANES;
                lane = lane + 1
            ) begin

                payload[lane*DATA_WIDTH +: DATA_WIDTH] =
                    source * 257 +
                    destination * 31 +
                    lane * 13;

            end

            make_payload = payload;
        end

    endfunction

    // ============================================================
    // PACKET GENERATOR
    //
    // Format:
    // {DEST_X, DEST_Y, DEST_Z, PAYLOAD}
    // ============================================================

    function [PACKET_WIDTH-1:0] make_packet(
        input integer destination,
        input integer source
    );

        reg [COORD_WIDTH-1:0] dest_x;
        reg [COORD_WIDTH-1:0] dest_y;
        reg [COORD_WIDTH-1:0] dest_z;

        reg [PAYLOAD_WIDTH-1:0] payload;

        begin

            dest_x = router_x(destination);
            dest_y = router_y(destination);
            dest_z = router_z(destination);

            payload = make_payload(source, destination);

            make_packet = {
                dest_x,
                dest_y,
                dest_z,
                payload
            };

        end

    endfunction

    // ============================================================
    // FAILURE COUNTER
    // ============================================================

    task record_fail(input integer test_id);
        begin

            tests_failed = tests_failed + 1;

            $display(
                "FAIL: Test %0d",
                test_id
            );

        end
    endtask

    // ============================================================
    // CLEAR INTERFACES
    // ============================================================

    task clear_interfaces;
        begin

            local_in_valid  = '0;
            local_out_ready = '0;
            local_in_data   = '0;

        end
    endtask

    // ============================================================
    // RESET
    //
    // Reset is asserted for five clock cycles and then released.
    // All tests must begin with rst_n = 1.
    // ============================================================

    task reset_dut;
        begin

            @(negedge clk);

            clear_interfaces();

            rst_n = 1'b0;

            repeat (5)
                @(posedge clk);

            @(negedge clk);

            rst_n = 1'b1;

            repeat (3)
                @(posedge clk);

            @(negedge clk);

        end
    endtask

    // ============================================================
    // SEND ONE PACKET AND RECEIVE IT
    //
    // 1. Assert source valid.
    // 2. Wait for source valid/ready handshake.
    // 3. Deassert source valid after accepting edge.
    // 4. Wait for destination valid/ready handshake.
    // 5. Compare the complete packet.
    // ============================================================

    task send_and_receive(
        input integer source,
        input integer destination,
        input [PACKET_WIDTH-1:0] packet,
        output reg success
    );

        integer timeout;

        reg input_accepted;
        reg output_received;

        reg [PACKET_WIDTH-1:0] received_packet;

        begin

            success = 1'b0;

            input_accepted = 1'b0;
            output_received = 1'b0;

            received_packet = '0;
            timeout = 0;

            // Drive on negative edge.

            @(negedge clk);

            local_out_ready[destination] = 1'b1;

            local_in_data[source] = packet;
            local_in_valid[source] = 1'b1;

            // Wait for source handshake.

            while (
                !input_accepted &&
                timeout < MAX_WAIT_CYCLES
            ) begin

                @(posedge clk);

                if (
                    local_in_valid[source] &&
                    local_in_ready[source]
                ) begin

                    input_accepted = 1'b1;

                end

                timeout = timeout + 1;

            end

            // Deassert source after the accepting edge.

            @(negedge clk);

            local_in_valid[source] = 1'b0;
            local_in_data[source] = '0;

            // Wait for destination handshake.

            if (input_accepted) begin

                timeout = 0;

                while (
                    !output_received &&
                    timeout < MAX_WAIT_CYCLES
                ) begin

                    @(posedge clk);

                    if (
                        local_out_valid[destination] &&
                        local_out_ready[destination]
                    ) begin

                        received_packet =
                            local_out_data[destination];

                        output_received = 1'b1;

                    end

                    timeout = timeout + 1;

                end

            end

            // Release destination.

            @(negedge clk);

            local_out_ready[destination] = 1'b0;

            // Validate transaction.

            if (
                input_accepted &&
                output_received &&
                received_packet === packet
            ) begin

                success = 1'b1;

            end
            else begin

                success = 1'b0;

            end

        end

    endtask

    // ============================================================
    // TEST 1
    //
    // ALL 1024 SOURCE-DESTINATION COMBINATIONS
    //
    // 32 sources x 32 destinations = 1024 tests.
    // ============================================================

    task test_all_routing_combinations;

        integer src;
        integer dst;

        reg success;

        reg [PACKET_WIDTH-1:0] packet;

        begin

            $display("");
            $display("TEST 1: ALL 1024 ROUTING COMBINATIONS");

            for (
                src = 0;
                src < ROUTER_COUNT;
                src = src + 1
            ) begin

                for (
                    dst = 0;
                    dst < ROUTER_COUNT;
                    dst = dst + 1
                ) begin

                    packet = make_packet(dst, src);

                    send_and_receive(
                        src,
                        dst,
                        packet,
                        success
                    );

                    if (success) begin

                        tests_passed = tests_passed + 1;

                    end
                    else begin

                        tests_failed = tests_failed + 1;

                        $display(
                            "FAIL: Routing %0d -> %0d",
                            src,
                            dst
                        );

                    end

                end

            end

            $display("TEST 1 COMPLETED");

            $display(
                "Routing tests passed: %0d",
                tests_passed
            );

            $display(
                "Routing tests failed: %0d",
                tests_failed
            );

        end

    endtask

    // ============================================================
    // TEST 2
    //
    // DESTINATION BACKPRESSURE
    //
    // Source 0 -> Destination 31.
    //
    // Four checks:
    // 1. Source acceptance.
    // 2. Packet arrival while destination is blocked.
    // 3. VALID and DATA stability.
    // 4. Successful delivery after release.
    // ============================================================

    task test_destination_backpressure;

        integer timeout;
        integer hold_cycle;

        reg input_accepted;
        reg packet_arrived;
        reg data_stable;
        reg packet_delivered;

        reg [PACKET_WIDTH-1:0] packet;
        reg [PACKET_WIDTH-1:0] held_packet;

        begin

            $display("");
            $display("TEST 2: DESTINATION BACKPRESSURE");

            reset_dut();

            packet = make_packet(31, 0);

            input_accepted = 1'b0;
            packet_arrived = 1'b0;
            data_stable = 1'b1;
            packet_delivered = 1'b0;

            held_packet = '0;
            timeout = 0;

            // Block destination 31.

            @(negedge clk);

            local_out_ready[31] = 1'b0;

            local_in_data[0] = packet;
            local_in_valid[0] = 1'b1;

            // Wait for source handshake.

            while (
                !input_accepted &&
                timeout < MAX_WAIT_CYCLES
            ) begin

                @(posedge clk);

                if (
                    local_in_valid[0] &&
                    local_in_ready[0]
                ) begin

                    input_accepted = 1'b1;

                end

                timeout = timeout + 1;

            end

            @(negedge clk);

            local_in_valid[0] = 1'b0;
            local_in_data[0] = '0;

            if (input_accepted) begin

                tests_passed = tests_passed + 1;

                $display(
                    "PASS: Backpressure source handshake"
                );

            end
            else begin

                record_fail(2001);

            end

            // Wait for packet at blocked destination.

            timeout = 0;

            while (
                !packet_arrived &&
                timeout < MAX_WAIT_CYCLES
            ) begin

                @(posedge clk);

                if (local_out_valid[31]) begin

                    packet_arrived = 1'b1;

                    held_packet = local_out_data[31];

                end

                timeout = timeout + 1;

            end

            if (
                packet_arrived &&
                held_packet === packet
            ) begin

                tests_passed = tests_passed + 1;

                $display(
                    "PASS: Packet reached blocked destination"
                );

            end
            else begin

                record_fail(2002);

            end

            // Verify VALID and DATA remain stable.

            if (packet_arrived) begin

                for (
                    hold_cycle = 0;
                    hold_cycle < 10;
                    hold_cycle = hold_cycle + 1
                ) begin

                    @(posedge clk);
                    #1;

                    if (
                        !local_out_valid[31] ||
                        local_out_data[31] !== held_packet
                    ) begin

                        data_stable = 1'b0;

                    end

                end

                if (
                    data_stable &&
                    held_packet === packet
                ) begin

                    tests_passed = tests_passed + 1;

                    $display(
                        "PASS: Backpressure VALID/DATA stability"
                    );

                end
                else begin

                    record_fail(2003);

                end

                // Release destination.

                @(negedge clk);

                local_out_ready[31] = 1'b1;

                timeout = 0;

                while (
                    !packet_delivered &&
                    timeout < MAX_WAIT_CYCLES
                ) begin

                    @(posedge clk);

                    if (
                        local_out_valid[31] &&
                        local_out_ready[31] &&
                        local_out_data[31] === packet
                    ) begin

                        packet_delivered = 1'b1;

                    end

                    timeout = timeout + 1;

                end

                if (packet_delivered) begin

                    tests_passed = tests_passed + 1;

                    $display(
                        "PASS: Backpressure released and packet delivered"
                    );

                end
                else begin

                    record_fail(2004);

                end

                @(negedge clk);

                local_out_ready[31] = 1'b0;

            end

            $display("TEST 2 COMPLETED");

        end

    endtask

    // ============================================================
    // END OF PART 1
    //
    // CONTINUE WITH PART 2 IMMEDIATELY AFTER THIS LINE.
    // ============================================================
    
    task automatic test_simultaneous_transfers;
        reg [PACKET_WIDTH-1:0] packet_a;
        reg [PACKET_WIDTH-1:0] packet_b;
        reg [PACKET_WIDTH-1:0] received_a;
        reg [PACKET_WIDTH-1:0] received_b;

        reg accepted_a;
        reg accepted_b;
        reg received_flag_a;
        reg received_flag_b;

        integer wait_cycles;

        begin
            $display("TEST 3: SIMULTANEOUS INDEPENDENT TRANSFERS");

            reset_dut();

            // Source 0 -> Destination 3
            // Source 16 -> Destination 19

            packet_a = make_packet(3, 0);
            packet_b = make_packet(19, 16);

            accepted_a = 1'b0;
            accepted_b = 1'b0;

            received_flag_a = 1'b0;
            received_flag_b = 1'b0;

            received_a = '0;
            received_b = '0;

            // Inject both packets simultaneously.

            @(negedge clk);

            local_in_data[0] = packet_a;
            local_in_data[16] = packet_b;

            local_in_valid[0] = 1'b1;
            local_in_valid[16] = 1'b1;

            local_out_ready[3] = 1'b1;
            local_out_ready[19] = 1'b1;

            wait_cycles = 0;

            while (
                (!accepted_a || !accepted_b) &&
                wait_cycles < MAX_WAIT_CYCLES
            ) begin

                @(posedge clk);

                if (
                    local_in_valid[0] &&
                    local_in_ready[0]
                )
                    accepted_a = 1'b1;

                if (
                    local_in_valid[16] &&
                    local_in_ready[16]
                )
                    accepted_b = 1'b1;

                wait_cycles = wait_cycles + 1;

            end

            @(negedge clk);

            local_in_valid[0] = 1'b0;
            local_in_valid[16] = 1'b0;

            local_in_data[0] = '0;
            local_in_data[16] = '0;

            if (accepted_a && accepted_b) begin

                tests_passed = tests_passed + 1;

                $display(
                    "PASS: Both independent sources accepted"
                );

            end
            else begin

                record_fail(3001);

            end

            // Wait for both destination handshakes.

            wait_cycles = 0;

            while (
                (!received_flag_a || !received_flag_b) &&
                wait_cycles < MAX_WAIT_CYCLES
            ) begin

                @(posedge clk);

                if (
                    local_out_valid[3] &&
                    local_out_ready[3] &&
                    !received_flag_a
                ) begin

                    received_a = local_out_data[3];
                    received_flag_a = 1'b1;

                end

                if (
                    local_out_valid[19] &&
                    local_out_ready[19] &&
                    !received_flag_b
                ) begin

                    received_b = local_out_data[19];
                    received_flag_b = 1'b1;

                end

                wait_cycles = wait_cycles + 1;

            end

            @(negedge clk);

            local_out_ready[3] = 1'b0;
            local_out_ready[19] = 1'b0;

            // Validate first transfer.

            if (!received_flag_a) begin

                record_fail(3002);

            end
            else if (received_a !== packet_a) begin

                record_fail(3003);

            end
            else begin

                tests_passed = tests_passed + 1;

                $display(
                    "PASS: First simultaneous transfer"
                );

            end

            // Validate second transfer.

            if (!received_flag_b) begin

                record_fail(3004);

            end
            else if (received_b !== packet_b) begin

                record_fail(3005);

            end
            else begin

                tests_passed = tests_passed + 1;

                $display(
                    "PASS: Second simultaneous transfer"
                );

            end

            $display("TEST 3 COMPLETED");

        end

    endtask

    // ============================================================
    // MAIN VERIFICATION
    // ============================================================

    initial begin

        clk = 1'b0;
        rst_n = 1'b0;

        tests_passed = 0;
        tests_failed = 0;

        clear_interfaces();

        $display("");
        $display("==============================================");
        $display("N200 3D CARDINAL 4X4X2 VERIFICATION");
        $display("==============================================");

        reset_dut();

        test_all_routing_combinations();

        test_destination_backpressure();

        test_simultaneous_transfers();

        $display("");
        $display("==============================================");
        $display("VERIFICATION SUMMARY");
        $display("==============================================");

        $display("Passed: %0d", tests_passed);
        $display("Failed: %0d", tests_failed);
        $display("Expected: %0d", EXPECTED_TESTS);

        if (
            tests_failed == 0 &&
            tests_passed == EXPECTED_TESTS
        ) begin

            $display("RESULT: PASS");

            $finish;

        end
        else begin

            $display("RESULT: FAIL");

            $fatal(
                1,
                "N200 3D CARDINAL 4X4X2 verification failed"
            );

        end

    end

    // ============================================================
    // GLOBAL WATCHDOG
    // ============================================================

    initial begin

        #10000000;

        $display("GLOBAL WATCHDOG TIMEOUT");

        $fatal(
            1,
            "Global verification watchdog expired"
        );

    end

endmodule

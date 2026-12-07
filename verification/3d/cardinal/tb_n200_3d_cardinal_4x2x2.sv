
`timescale 1ns/1ps

module tb_n200_3d_cardinal_4x2x2;

    localparam int DATA_WIDTH   = 16;
    localparam int VECTOR_LANES = 4;
    localparam int COORD_WIDTH  = 8;

    localparam int NUM_ROUTERS = 16;

    localparam int PAYLOAD_WIDTH =
        DATA_WIDTH * VECTOR_LANES;

    localparam int PACKET_WIDTH =
        (3 * COORD_WIDTH) + PAYLOAD_WIDTH;

    localparam int MAX_WAIT_CYCLES = 600;

    logic clk;
    logic rst_n;

    // Packed arrays: must match the 4X2X2 top-level interface.
    logic [15:0] local_in_valid;
    logic [15:0] local_in_ready;
    logic [15:0][PACKET_WIDTH-1:0] local_in_data;

    logic [15:0] local_out_valid;
    logic [15:0] local_out_ready;
    logic [15:0][PACKET_WIDTH-1:0] local_out_data;

    integer tests_passed;
    integer tests_failed;

    // ========================================================
    // DEVICE UNDER TEST
    // ========================================================

    AINeuronX_N200_3D_CARDINAL_4X2X2 #(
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
    // CLOCK
    // ========================================================

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // ========================================================
    // ROUTER COORDINATES
    // ID = X + 4*Y + 8*Z
    // ========================================================

    function automatic integer router_x(input integer id);
        router_x = id % 4;
    endfunction

    function automatic integer router_y(input integer id);
        router_y = (id / 4) % 2;
    endfunction

    function automatic integer router_z(input integer id);
        router_z = id / 8;
    endfunction

    // ========================================================
    // PACKET GENERATOR
    // Format: {DEST_X, DEST_Y, DEST_Z, PAYLOAD}
    // ========================================================

    function automatic logic [PACKET_WIDTH-1:0] make_packet(
        input integer destination,
        input logic [PAYLOAD_WIDTH-1:0] payload
    );

        logic [COORD_WIDTH-1:0] dest_x;
        logic [COORD_WIDTH-1:0] dest_y;
        logic [COORD_WIDTH-1:0] dest_z;

        begin
            // Store function results before concatenation.
            // This avoids unsupported function-result slicing
            // in some Icarus Verilog versions.

            dest_x = router_x(destination);
            dest_y = router_y(destination);
            dest_z = router_z(destination);

            make_packet = {
                dest_x,
                dest_y,
                dest_z,
                payload
            };
        end

    endfunction

    // ========================================================
    // PAYLOAD GENERATOR
    // ========================================================

    function automatic logic [PAYLOAD_WIDTH-1:0] make_payload(
        input integer source,
        input integer destination
    );

        integer lane;
        logic [PAYLOAD_WIDTH-1:0] value;

        begin
            value = '0;

            for (lane = 0; lane < VECTOR_LANES; lane = lane + 1) begin
                value[lane*DATA_WIDTH +: DATA_WIDTH] =
                    source * 257 +
                    destination * 31 +
                    lane * 13;
            end

            make_payload = value;
        end

    endfunction

    // ========================================================
    // TEST COUNTERS
    // ========================================================

    task automatic record_pass(input string test_name);
        begin
            tests_passed = tests_passed + 1;
            $display("PASS: %s", test_name);
        end
    endtask

    task automatic record_fail(input string test_name);
        begin
            tests_failed = tests_failed + 1;
            $display("FAIL: %s", test_name);
        end
    endtask

    // ========================================================
    // CLEAR INTERFACES
    // ========================================================

    task automatic clear_inputs;

        begin
            local_in_valid  = '0;
            local_out_ready = '0;
            local_in_data   = '0;
        end

    endtask

    // ========================================================
    // RESET
    // ========================================================

    task automatic reset_dut;

        begin
            @(negedge clk);

            clear_inputs();
            rst_n = 1'b0;

            repeat (5) @(posedge clk);

            @(negedge clk);
            rst_n = 1'b1;

            repeat (3) @(posedge clk);
        end

    endtask

    // ========================================================
    // SEND AND RECEIVE ONE PACKET
    // ========================================================

    task automatic send_and_receive(
        input integer source,
        input integer destination,
        input logic [PAYLOAD_WIDTH-1:0] payload,
        output logic success
    );

        integer timeout;
        logic accepted;
        logic received;

        logic [PACKET_WIDTH-1:0] packet;
        logic [PACKET_WIDTH-1:0] received_packet;

        begin
            success = 1'b0;
            accepted = 1'b0;
            received = 1'b0;
            timeout = 0;

            packet = make_packet(destination, payload);

            // Enable destination before injection.
            @(negedge clk);

            local_out_ready[destination] = 1'b1;

            local_in_data[source] = packet;
            local_in_valid[source] = 1'b1;

            // Wait for source handshake.
            while (!accepted && timeout < 150) begin

                @(posedge clk);

                if (local_in_ready[source]) begin
                    accepted = 1'b1;
                end

                timeout = timeout + 1;

            end

            @(negedge clk);

            local_in_valid[source] = 1'b0;
            local_in_data[source] = '0;

            if (!accepted) begin
                success = 1'b0;
            end
            else begin

                timeout = 0;

                // Wait for destination handshake.
                while (!received &&
                       timeout < MAX_WAIT_CYCLES) begin

                    @(posedge clk);

                    if (
                        local_out_valid[destination] &&
                        local_out_ready[destination]
                    ) begin

                        received_packet =
                            local_out_data[destination];

                        received = 1'b1;

                    end

                    timeout = timeout + 1;

                end

                if (
                    received &&
                    received_packet === packet
                ) begin
                    success = 1'b1;
                end

            end

            @(negedge clk);

            local_out_ready[destination] = 1'b0;

        end

    endtask

    // ========================================================
    // TEST 1: ALL 256 ROUTING COMBINATIONS
    // ========================================================

    task automatic test_all_routing_combinations;

        integer src;
        integer dst;

        logic success;

        begin

            $display("");
            $display("TEST 1: ALL 256 ROUTING COMBINATIONS");

            for (src = 0; src < NUM_ROUTERS; src = src + 1) begin

                for (dst = 0; dst < NUM_ROUTERS; dst = dst + 1) begin

                    send_and_receive(
                        src,
                        dst,
                        make_payload(src, dst),
                        success
                    );

                    if (success) begin
                        record_pass("Routing combination");
                    end
                    else begin
                        record_fail("Routing combination");
                    end

                end

            end

            $display("TEST 1 COMPLETED");

        end

    endtask

    // ========================================================
    // TEST 2: DESTINATION BACKPRESSURE
    // Source 0 -> Destination 15
    // ========================================================

    task automatic test_destination_backpressure;

        integer timeout;
        integer hold_cycles;

        logic accepted;
        logic stable;

        logic [PACKET_WIDTH-1:0] packet;
        logic [PACKET_WIDTH-1:0] held_packet;

        begin

            $display("");
            $display("TEST 2: DESTINATION BACKPRESSURE");

            reset_dut();

            packet = make_packet(
                15,
                make_payload(0, 15)
            );

            accepted = 1'b0;
            stable = 1'b1;
            timeout = 0;

            // Destination remains blocked.
            @(negedge clk);

            local_out_ready[15] = 1'b0;

            local_in_data[0] = packet;
            local_in_valid[0] = 1'b1;

            // Wait for source acceptance.
            while (!accepted && timeout < 150) begin

                @(posedge clk);

                if (local_in_ready[0]) begin
                    accepted = 1'b1;
                end

                timeout = timeout + 1;

            end

            @(negedge clk);

            local_in_valid[0] = 1'b0;
            local_in_data[0] = '0;

            if (!accepted) begin

                record_fail("Backpressure source acceptance");

            end
            else begin

                timeout = 0;

                // Wait until packet reaches blocked destination.
                while (
                    !local_out_valid[15] &&
                    timeout < MAX_WAIT_CYCLES
                ) begin

                    @(posedge clk);
                    timeout = timeout + 1;

                end

                if (!local_out_valid[15]) begin

                    record_fail("Backpressure packet arrival");

                end
                else begin

                    held_packet = local_out_data[15];

                    record_pass("Backpressure packet arrival");

                    // Verify valid and data remain stable.
                    for (
                        hold_cycles = 0;
                        hold_cycles < 30;
                        hold_cycles = hold_cycles + 1
                    ) begin

                        @(posedge clk);

                        if (
                            !local_out_valid[15] ||
                            local_out_data[15] !== held_packet
                        ) begin
                            stable = 1'b0;
                        end

                    end

                    if (
                        stable &&
                        held_packet === packet
                    ) begin

                        record_pass("Backpressure data stability");

                    end
                    else begin

                        record_fail("Backpressure data stability");

                    end

                    // Release destination.
                    @(negedge clk);

                    local_out_ready[15] = 1'b1;

                    @(posedge clk);

                    if (
                        local_out_valid[15] &&
                        local_out_ready[15] &&
                        local_out_data[15] === packet
                    ) begin

                        record_pass("Backpressure release");

                    end
                    else begin

                        record_fail("Backpressure release");

                    end

                    @(negedge clk);

                    local_out_ready[15] = 1'b0;

                end

            end

            $display("TEST 2 COMPLETED");

        end

    endtask

    // ========================================================
    // TEST 3: SIMULTANEOUS INDEPENDENT TRANSFERS
    //
    // Transfer A: Router 0 -> Router 3
    // Transfer B: Router 8 -> Router 11
    //
    // The transfers use separate Z planes.
    // ========================================================

    task automatic test_simultaneous_transfers;

        logic [PACKET_WIDTH-1:0] packet_a;
        logic [PACKET_WIDTH-1:0] packet_b;

        logic accepted_a;
        logic accepted_b;

        logic received_a;
        logic received_b;

        integer timeout;

        begin

            $display("");
            $display("TEST 3: SIMULTANEOUS INDEPENDENT TRANSFERS");

            reset_dut();

            packet_a = make_packet(
                3,
                make_payload(0, 3)
            );

            packet_b = make_packet(
                11,
                make_payload(8, 11)
            );

            accepted_a = 1'b0;
            accepted_b = 1'b0;

            received_a = 1'b0;
            received_b = 1'b0;

            timeout = 0;

            // Enable both destination interfaces.
            @(negedge clk);

            local_out_ready[3]  = 1'b1;
            local_out_ready[11] = 1'b1;

            // Inject both packets in the same cycle.
            local_in_data[0] = packet_a;
            local_in_data[8] = packet_b;

            local_in_valid[0] = 1'b1;
            local_in_valid[8] = 1'b1;

            // Wait for both source handshakes.
            while (
                (!accepted_a || !accepted_b) &&
                timeout < 150
            ) begin

                @(posedge clk);

                if (local_in_ready[0]) begin
                    accepted_a = 1'b1;
                end

                if (local_in_ready[8]) begin
                    accepted_b = 1'b1;
                end

                timeout = timeout + 1;

            end

            @(negedge clk);

            local_in_valid[0] = 1'b0;
            local_in_valid[8] = 1'b0;

            local_in_data[0] = '0;
            local_in_data[8] = '0;

            if (accepted_a && accepted_b) begin
                record_pass("Simultaneous source acceptance");
            end
            else begin
                record_fail("Simultaneous source acceptance");
            end

            // Wait for both destination handshakes.
            timeout = 0;

            while (
                (!received_a || !received_b) &&
                timeout < MAX_WAIT_CYCLES
            ) begin

                @(posedge clk);

                if (
                    !received_a &&
                    local_out_valid[3] &&
                    local_out_ready[3]
                ) begin

                    if (local_out_data[3] === packet_a) begin
                        received_a = 1'b1;
                    end

                end

                if (
                    !received_b &&
                    local_out_valid[11] &&
                    local_out_ready[11]
                ) begin

                    if (local_out_data[11] === packet_b) begin
                        received_b = 1'b1;
                    end

                end

                timeout = timeout + 1;

            end

            if (received_a) begin
                record_pass("Transfer router 0 to router 3");
            end
            else begin
                record_fail("Transfer router 0 to router 3");
            end

            if (received_b) begin
                record_pass("Transfer router 8 to router 11");
            end
            else begin
                record_fail("Transfer router 8 to router 11");
            end

            @(negedge clk);

            local_out_ready[3]  = 1'b0;
            local_out_ready[11] = 1'b0;

            $display("TEST 3 COMPLETED");

        end

    endtask

    // ========================================================
    // MAIN VERIFICATION SEQUENCE
    // ========================================================

    initial begin

        tests_passed = 0;
        tests_failed = 0;

        rst_n = 1'b0;

        clear_inputs();

        repeat (5) @(posedge clk);

        @(negedge clk);

        rst_n = 1'b1;

        repeat (3) @(posedge clk);

        $display("");
        $display("================================================");
        $display("N200 3D CARDINAL 4X2X2 VERIFICATION");
        $display("================================================");

        test_all_routing_combinations();

        test_destination_backpressure();

        test_simultaneous_transfers();

        repeat (5) @(posedge clk);

        $display("");
        $display("================================================");
        $display("VERIFICATION SUMMARY");
        $display("================================================");

        $display("Passed: %0d", tests_passed);
        $display("Failed: %0d", tests_failed);

        if (tests_failed == 0) begin

            $display("RESULT: PASS");

            $display("================================================");

            $finish;

        end
        else begin

            $display("RESULT: FAIL");

            $display("================================================");

            $fatal(
                1,
                "N200 3D CARDINAL 4X2X2 VERIFICATION FAILED"
            );

        end

    end

    // ========================================================
    // GLOBAL WATCHDOG
    // ========================================================

    initial begin

        #2000000;

        $fatal(
            1,
            "N200 3D CARDINAL 4X2X2 WATCHDOG TIMEOUT"
        );

    end

endmodule


`timescale 1ns/1ps

module tb_n200_3d_compute_node_regional_drain;

    localparam int COORD_WIDTH = 8;
    localparam int PAYLOAD_WIDTH = 160;
    localparam int PACKET_WIDTH = 3*COORD_WIDTH + PAYLOAD_WIDTH;

    localparam logic [1:0] OP_CLEAR = 2'b11;
    localparam logic [5:0] RESPONSE_MARKER = 6'b101010;

    localparam int TIMEOUT_CYCLES = 100;

    logic clk;
    logic rst_n;

    logic [5:0] network_in_valid;
    logic [5:0] network_in_ready;
    logic [5:0][PACKET_WIDTH-1:0] network_in_data;

    logic [5:0] network_out_valid;
    logic [5:0] network_out_ready;
    logic [5:0][PACKET_WIDTH-1:0] network_out_data;

    logic result_valid;
    logic result_ready;
    logic [127:0] result_data;

    logic [6:0] route_error;

    logic drain_request;
    logic drain_release;
    logic drain_active;
    logic drain_complete;

    integer tests_passed;
    integer tests_failed;

    logic [PACKET_WIDTH-1:0] observed_packet;

    // --------------------------------------------------------
    // CLOCK
    // --------------------------------------------------------

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // --------------------------------------------------------
    // DEVICE UNDER TEST
    //
    // Node coordinate: (1,0,0)
    // Both +X and -X directions enabled.
    // Regional Drain explicitly enabled.
    // --------------------------------------------------------

    AINeuronX_N200_3D_COMPUTE_NODE #(
        .COORD_WIDTH(COORD_WIDTH),
        .TILE_X(1),
        .TILE_Y(0),
        .TILE_Z(0),
        .CARDINAL_MASK(6'b000011),
        .ENABLE_REGIONAL_DRAIN(1'b1)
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

        .route_error(route_error),

        .drain_request(drain_request),
        .drain_release(drain_release),

        .drain_active(drain_active),
        .drain_complete(drain_complete)
    );

    // --------------------------------------------------------
    // PACKET GENERATION
    // --------------------------------------------------------

    function automatic logic [PACKET_WIDTH-1:0]
    make_clear_command;

        begin
            make_clear_command = {
                8'd1,               // Destination X
                8'd0,               // Destination Y
                8'd0,               // Destination Z

                OP_CLEAR,

                64'b0,              // Vector A
                64'b0,              // Vector B

                8'd0,               // Source X
                8'd0,               // Source Y
                8'd0,               // Source Z

                6'b0                // Reserved
            };
        end

    endfunction

    function automatic logic [PACKET_WIDTH-1:0]
    make_transit_packet;

        begin
            make_transit_packet = {
                8'd2,               // Destination X: another node
                8'd0,
                8'd0,

                160'h123456789ABCDEF
            };
        end

    endfunction

    // --------------------------------------------------------
    // SEND PACKET THROUGH INPUT PORT -X
    // --------------------------------------------------------

    task automatic send_packet(
        input logic [PACKET_WIDTH-1:0] packet
    );

        integer wait_cycles;

        begin

            @(negedge clk);

            network_in_data[1] = packet;
            network_in_valid[1] = 1'b1;

            wait_cycles = 0;

            while (network_in_ready[1] !== 1'b1) begin

                @(negedge clk);

                wait_cycles = wait_cycles + 1;

                if (wait_cycles >= TIMEOUT_CYCLES)
                    $fatal(1, "Input packet handshake timeout");

            end

            @(posedge clk);
            @(negedge clk);

            network_in_valid[1] = 1'b0;
            network_in_data[1] = '0;

        end

    endtask

    // --------------------------------------------------------
    // WAIT FOR NETWORK OUTPUT
    //
    // Capture valid/data while output is stalled.
    // Then allow exactly one output handshake.
    // --------------------------------------------------------

    task automatic wait_for_output(
        input integer output_port,
        output logic [PACKET_WIDTH-1:0] packet
    );

        integer cycles;
        logic found;

        begin

            cycles = 0;
            found = 1'b0;
            packet = '0;

            network_out_ready[output_port] = 1'b0;

            while (
                cycles < TIMEOUT_CYCLES &&
                !found
            ) begin

                @(negedge clk);

                if (network_out_valid[output_port] === 1'b1) begin

                    packet = network_out_data[output_port];
                    found = 1'b1;

                end

                cycles = cycles + 1;

            end

            if (!found)
                $fatal(
                    1,
                    "Timeout waiting for output port %0d",
                    output_port
                );

            // Packet captured. Permit the transfer now.

            network_out_ready[output_port] = 1'b1;

            @(posedge clk);
            @(negedge clk);

            network_out_ready[output_port] = 1'b0;

        end

    endtask

    // --------------------------------------------------------
    // WAIT FOR DRAIN COMPLETION
    // --------------------------------------------------------

    task automatic wait_for_drain_complete;

        integer cycles;
        logic found;

        begin

            cycles = 0;
            found = 1'b0;

            while (
                cycles < TIMEOUT_CYCLES &&
                !found
            ) begin

                @(negedge clk);

                if (drain_complete === 1'b1)
                    found = 1'b1;

                cycles = cycles + 1;

            end

            if (!found)
                $fatal(1, "Regional Drain completion timeout");

        end

    endtask

    // --------------------------------------------------------
    // MAIN TEST
    // --------------------------------------------------------

    initial begin

        rst_n = 1'b0;

        network_in_valid = '0;
        network_in_data = '0;

        // Outputs remain stalled until explicitly consumed.
        network_out_ready = '0;

        result_ready = 1'b1;

        drain_request = 1'b0;
        drain_release = 1'b0;

        tests_passed = 0;
        tests_failed = 0;

        $display("");
        $display("==============================================");
        $display("N200 COMPUTE NODE REGIONAL DRAIN TEST");
        $display("==============================================");

        // Reset
        repeat (5) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        repeat (3) @(posedge clk);

        // ----------------------------------------------------
        // TEST 1
        // Enqueue a local command before requesting drain.
        // Assert drain immediately after its input handshake.
        // The already-buffered command must still execute.
        // ----------------------------------------------------

        $display("");
        $display("TEST 1: PRE-EXISTING LOCAL COMMAND");

        @(negedge clk);

        network_in_data[1] = make_clear_command();
        network_in_valid[1] = 1'b1;

        while (network_in_ready[1] !== 1'b1)
            @(negedge clk);

        @(posedge clk);

        @(negedge clk);

        network_in_valid[1] = 1'b0;
        network_in_data[1] = '0;

        // The packet is now buffered for local delivery.
        // Request drain before the next local acceptance edge.

        drain_request = 1'b1;

        // Allow combinational control signals to settle.
        #1;

        if (drain_active !== 1'b1)
            $fatal(1, "Drain did not become active");

        @(posedge clk);
        @(negedge clk);

        if (drain_complete !== 1'b0)
            $fatal(1, "Drain completed before pending command execution");

        $display("PASS: Drain request accepted with pending local command");
        tests_passed = tests_passed + 1;

        // ----------------------------------------------------
        // TEST 2
        // A new packet addressed to this node must be blocked.
        // ----------------------------------------------------

        $display("");
        $display("TEST 2: BLOCK NEW LOCAL COMMAND");

        network_in_data[1] = make_clear_command();
        network_in_valid[1] = 1'b1;

        repeat (3) begin

            @(negedge clk);

            if (network_in_ready[1] !== 1'b0)
                $fatal(1, "New local command was not blocked");

        end

        network_in_valid[1] = 1'b0;
        network_in_data[1] = '0;

        $display("PASS: New packet addressed to this node is blocked");
        tests_passed = tests_passed + 1;

        // ----------------------------------------------------
        // TEST 3
        // Transit traffic to another node must continue.
        // Destination (2,0,0) routes through +X.
        // ----------------------------------------------------

        $display("");
        $display("TEST 3: TRANSIT TRAFFIC");

        send_packet(make_transit_packet());

        wait_for_output(0, observed_packet);

        if (observed_packet[PACKET_WIDTH-1 -: COORD_WIDTH] !== 8'd2)
            $fatal(1, "Transit packet destination X mismatch");

        $display("PASS: Transit packet forwarded during Regional Drain");
        tests_passed = tests_passed + 1;

        // ----------------------------------------------------
        // TEST 4
        // The pre-existing CLEAR command must return its
        // response to source coordinate (0,0,0), via -X.
        // ----------------------------------------------------

        $display("");
        $display("TEST 4: PENDING COMMAND RESPONSE");

        wait_for_output(1, observed_packet);

        if (observed_packet[5:0] !== RESPONSE_MARKER)
            $fatal(1, "Response marker mismatch");

        if (observed_packet[159:158] !== OP_CLEAR)
            $fatal(1, "Response opcode mismatch");

        if (observed_packet[157:30] !== 128'b0)
            $fatal(1, "CLEAR response data mismatch");

        $display("PASS: Previously buffered command executed and returned response");
        tests_passed = tests_passed + 1;

        // ----------------------------------------------------
        // TEST 5
        // Wait for local compute adapter and drain controller.
        // ----------------------------------------------------

        $display("");
        $display("TEST 5: DRAIN COMPLETION");

        wait_for_drain_complete();

        if (drain_active !== 1'b1)
            $fatal(1, "Drain active signal unexpectedly deasserted");

        $display("PASS: Regional Drain completed");
        tests_passed = tests_passed + 1;

        // ----------------------------------------------------
        // TEST 6
        // Release the drain and verify return to RUN.
        // ----------------------------------------------------

        $display("");
        $display("TEST 6: DRAIN RELEASE");

        @(negedge clk);

        drain_request = 1'b0;
        drain_release = 1'b1;

        @(posedge clk);
        @(negedge clk);

        drain_release = 1'b0;

        repeat (2) @(negedge clk);

        if (drain_active !== 1'b0)
            $fatal(1, "Drain did not return to RUN");

        if (drain_complete !== 1'b0)
            $fatal(1, "Drain complete did not clear after release");

        $display("PASS: Regional Drain released; node returned to RUN");
        tests_passed = tests_passed + 1;

        // ----------------------------------------------------
        // FINAL SUMMARY
        // ----------------------------------------------------

        $display("");
        $display("==============================================");
        $display("REGIONAL DRAIN VERIFICATION SUMMARY");
        $display("==============================================");

        $display("Passed: %0d", tests_passed);
        $display("Failed: %0d", tests_failed);
        $display("Expected: 6");

        if (
            tests_passed == 6 &&
            tests_failed == 0
        ) begin

            $display("RESULT: PASS");
            $finish;

        end
        else begin

            $fatal(1, "REGIONAL DRAIN VERIFICATION FAILED");

        end

    end

    // --------------------------------------------------------
    // GLOBAL WATCHDOG
    // --------------------------------------------------------

    initial begin

        #100000;

        $fatal(1, "REGIONAL DRAIN TEST WATCHDOG TIMEOUT");

    end

endmodule

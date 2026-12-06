
`timescale 1ns/1ps

// ============================================================
// AINeuronX N200 3D ROUTER TESTBENCH
// ============================================================
// Verification:
//   1. All 26 neighbor directions
//   2. Local routing
//   3. Packet integrity
//   4. Backpressure
//   5. Round-robin arbitration
//   6. Simultaneous independent outputs
//
// Router coordinates: (1,1,1)
// Coordinate range:    0..2
//
// Default payload: 64 bits
//
// ============================================================

module tb_n200_3d_router;

    localparam int DATA_WIDTH   = 16;
    localparam int VECTOR_LANES = 4;
    localparam int COORD_WIDTH  = 8;

    localparam int PAYLOAD_WIDTH =
        DATA_WIDTH * VECTOR_LANES;

    localparam int PACKET_WIDTH =
        (3 * COORD_WIDTH) + PAYLOAD_WIDTH;

    localparam int PORTS = 27;

    localparam int LOCAL_PORT = 26;

    // --------------------------------------------------------
    // CLOCK AND RESET
    // --------------------------------------------------------

    logic clk;
    logic rst_n;

    initial clk = 1'b0;

    always #5 clk = ~clk;

    // --------------------------------------------------------
    // ROUTER INTERFACE
    // --------------------------------------------------------

    logic [26:0] in_valid;
    logic [26:0] in_ready;

    logic [26:0][PACKET_WIDTH-1:0] in_data;

    logic [26:0] out_valid;
    logic [26:0] out_ready;

    logic [26:0][PACKET_WIDTH-1:0] out_data;

    // --------------------------------------------------------
    // DEVICE UNDER TEST
    // --------------------------------------------------------

    AINeuronX_N200_3D_ROUTER #(
        .DATA_WIDTH   (DATA_WIDTH),
        .VECTOR_LANES (VECTOR_LANES),
        .COORD_WIDTH  (COORD_WIDTH),

        .TILE_X (1),
        .TILE_Y (1),
        .TILE_Z (1)
    ) dut (

        .clk       (clk),
        .rst_n     (rst_n),

        .in_valid  (in_valid),
        .in_ready  (in_ready),
        .in_data   (in_data),

        .out_valid (out_valid),
        .out_ready (out_ready),
        .out_data  (out_data)

    );

    // --------------------------------------------------------
    // TEST COUNTERS
    // --------------------------------------------------------

    integer direction_tests;
    integer local_tests;
    integer arbitration_tests;
    integer simultaneous_tests;

    // --------------------------------------------------------
    // PACKET CREATION
    // --------------------------------------------------------

    function automatic logic [PACKET_WIDTH-1:0] make_packet(
        input integer dest_x,
        input integer dest_y,
        input integer dest_z,
        input logic [PAYLOAD_WIDTH-1:0] payload
    );

        make_packet = {
            dest_x[COORD_WIDTH-1:0],
            dest_y[COORD_WIDTH-1:0],
            dest_z[COORD_WIDTH-1:0],
            payload
        };

    endfunction

    // --------------------------------------------------------
    // INJECT PACKET INTO AN INPUT PORT
    // --------------------------------------------------------

    task automatic inject_packet(
        input integer input_port,
        input integer dest_x,
        input integer dest_y,
        input integer dest_z,
        input logic [PAYLOAD_WIDTH-1:0] payload
    );

        logic [PACKET_WIDTH-1:0] packet;

        begin

            packet = make_packet(
                dest_x,
                dest_y,
                dest_z,
                payload
            );

            @(negedge clk);

            in_valid[input_port] = 1'b1;

            in_data[input_port] = packet;

            do begin

                @(posedge clk);

            end while (!in_ready[input_port]);

            @(negedge clk);

            in_valid[input_port] = 1'b0;

        end

    endtask

    // --------------------------------------------------------
    // INJECT AND VERIFY ONE ROUTING DIRECTION
    // --------------------------------------------------------

    task automatic test_direction(
        input integer test_number,
        input integer dest_x,
        input integer dest_y,
        input integer dest_z,
        input integer expected_output
    );

        logic [PAYLOAD_WIDTH-1:0] payload;

        logic [PACKET_WIDTH-1:0] expected_packet;

        begin

            payload = 64'hA100000000000000 + test_number;

            expected_packet = make_packet(
                dest_x,
                dest_y,
                dest_z,
                payload
            );

            inject_packet(
                LOCAL_PORT,
                dest_x,
                dest_y,
                dest_z,
                payload
            );

            wait (out_valid[expected_output] === 1'b1);

            #1;

            if (out_data[expected_output] !== expected_packet) begin

                $display(
                    "FAIL: Direction %0d",
                    test_number
                );

                $display(
                    "Expected output port: %0d",
                    expected_output
                );

                $display(
                    "Expected packet: %h",
                    expected_packet
                );

                $display(
                    "Actual packet:   %h",
                    out_data[expected_output]
                );

                $fatal(1, "ROUTING DATA MISMATCH");

            end

            @(negedge clk);

            out_ready[expected_output] = 1'b1;

            @(posedge clk);

            #1;

            if (out_valid[expected_output] !== 1'b0) begin

                $fatal(
                    1,
                    "FAIL: Output did not consume packet"
                );

            end

            @(negedge clk);

            out_ready[expected_output] = 1'b0;

            direction_tests = direction_tests + 1;

            $display(
                "PASS: Direction %0d -> output %0d",
                test_number,
                expected_output
            );

        end

    endtask

    // --------------------------------------------------------
    // MAIN TEST SEQUENCE
    // --------------------------------------------------------

    initial begin

        // ----------------------------------------------------
        // INITIALIZATION
        // ----------------------------------------------------

        rst_n = 1'b0;

        in_valid = '0;
        in_data  = '0;

        out_ready = '0;

        direction_tests = 0;
        local_tests = 0;
        arbitration_tests = 0;
        simultaneous_tests = 0;

        repeat (4) @(posedge clk);

        @(negedge clk);

        rst_n = 1'b1;

        repeat (2) @(posedge clk);

        $display("");
        $display("========================================");
        $display(" N200 3D ROUTER VERIFICATION START");
        $display("========================================");
        $display("");

        // ----------------------------------------------------
        // TEST 1: SIX FACE DIRECTIONS
        // ----------------------------------------------------

        test_direction(0,  2,1,1,  0);
        test_direction(1,  0,1,1,  1);
        test_direction(2,  1,2,1,  2);
        test_direction(3,  1,0,1,  3);
        test_direction(4,  1,1,2,  4);
        test_direction(5,  1,1,0,  5);

        // ----------------------------------------------------
        // TEST 2: TWELVE EDGE DIRECTIONS
        // ----------------------------------------------------

        test_direction(6,  2,2,1,  6);
        test_direction(7,  2,0,1,  7);
        test_direction(8,  0,2,1,  8);
        test_direction(9,  0,0,1,  9);

        test_direction(10, 2,1,2, 10);
        test_direction(11, 2,1,0, 11);
        test_direction(12, 0,1,2, 12);
        test_direction(13, 0,1,0, 13);

        test_direction(14, 1,2,2, 14);
        test_direction(15, 1,2,0, 15);
        test_direction(16, 1,0,2, 16);
        test_direction(17, 1,0,0, 17);

        // ----------------------------------------------------
        // TEST 3: EIGHT CORNER DIRECTIONS
        // ----------------------------------------------------

        test_direction(18, 2,2,2, 18);
        test_direction(19, 2,2,0, 19);
        test_direction(20, 2,0,2, 20);
        test_direction(21, 2,0,0, 21);

        test_direction(22, 0,2,2, 22);
        test_direction(23, 0,2,0, 23);
        test_direction(24, 0,0,2, 24);
        test_direction(25, 0,0,0, 25);

        // ----------------------------------------------------
        // TEST 4: LOCAL ROUTING
        // ----------------------------------------------------

        test_direction(
            26,
            1,1,1,
            LOCAL_PORT
        );

        local_tests = 1;

        // ----------------------------------------------------
        // TEST 5: BACKPRESSURE
        // ----------------------------------------------------

        $display("");
        $display("TEST: BACKPRESSURE");

        inject_packet(
            LOCAL_PORT,
            2,1,1,
            64'hBACC000000000001
        );

        wait (out_valid[0] === 1'b1);

        #1;

        if (out_data[0][PAYLOAD_WIDTH-1:0]
            !== 64'hBACC000000000001) begin

            $fatal(1, "FAIL: Backpressure initial packet");

        end

        // Keep output blocked for several cycles.

        repeat (5) begin

            @(posedge clk);

            #1;

            if (out_valid[0] !== 1'b1) begin

                $fatal(
                    1,
                    "FAIL: Packet lost during backpressure"
                );

            end

            if (out_data[0][PAYLOAD_WIDTH-1:0]
                !== 64'hBACC000000000001) begin

                $fatal(
                    1,
                    "FAIL: Packet changed during backpressure"
                );

            end

        end

        @(negedge clk);

        out_ready[0] = 1'b1;

        @(posedge clk);

        #1;

        if (out_valid[0] !== 1'b0) begin

            $fatal(1, "FAIL: Backpressure release");

        end

        @(negedge clk);

        out_ready[0] = 1'b0;

        $display("PASS: Backpressure holds packet correctly");

        // ----------------------------------------------------
        // TEST 6: ROUND-ROBIN ARBITRATION
        // ----------------------------------------------------

        $display("");
        $display("TEST: ROUND-ROBIN ARBITRATION");

        // Both inputs target output 0.
        // The pointer for output 0 is expected to be 0
        // after the previous single-input routing tests.

        inject_packet(
            0,
            2,1,1,
            64'hAAAA000000000001
        );

        inject_packet(
            1,
            2,1,1,
            64'hBBBB000000000002
        );

        wait (out_valid[0] === 1'b1);

        #1;

        if (out_data[0][PAYLOAD_WIDTH-1:0]
            !== 64'hAAAA000000000001) begin

            $fatal(
                1,
                "FAIL: Round-robin first grant"
            );

        end

        @(negedge clk);

        out_ready[0] = 1'b1;

        @(posedge clk);

        #1;

        @(negedge clk);

        out_ready[0] = 1'b0;

        wait (out_valid[0] === 1'b1);

        #1;

        if (out_data[0][PAYLOAD_WIDTH-1:0]
            !== 64'hBBBB000000000002) begin

            $fatal(
                1,
                "FAIL: Round-robin second grant"
            );

        end

        @(negedge clk);

        out_ready[0] = 1'b1;

        @(posedge clk);

        #1;

        @(negedge clk);

        out_ready[0] = 1'b0;

        arbitration_tests = 1;

        $display(
            "PASS: Round-robin arbitration serves both inputs"
        );

        // ----------------------------------------------------
        // TEST 7: SIMULTANEOUS INDEPENDENT OUTPUTS
        // ----------------------------------------------------

        $display("");
        $display("TEST: SIMULTANEOUS INDEPENDENT OUTPUTS");

        inject_packet(
            0,
            2,1,1,
            64'h1111000000000001
        );

        inject_packet(
            1,
            1,2,1,
            64'h2222000000000002
        );

        wait (
            (out_valid[0] === 1'b1) &&
            (out_valid[2] === 1'b1)
        );

        #1;

        if (
            out_data[0][PAYLOAD_WIDTH-1:0]
            !== 64'h1111000000000001
        ) begin

            $fatal(
                1,
                "FAIL: Simultaneous output 0 data"
            );

        end

        if (
            out_data[2][PAYLOAD_WIDTH-1:0]
            !== 64'h2222000000000002
        ) begin

            $fatal(
                1,
                "FAIL: Simultaneous output 2 data"
            );

        end

        @(negedge clk);

        out_ready[0] = 1'b1;
        out_ready[2] = 1'b1;

        @(posedge clk);

        #1;

        if (
            out_valid[0] !== 1'b0 ||
            out_valid[2] !== 1'b0
        ) begin

            $fatal(
                1,
                "FAIL: Simultaneous output consumption"
            );

        end

        @(negedge clk);

        out_ready[0] = 1'b0;
        out_ready[2] = 1'b0;

        simultaneous_tests = 1;

        $display(
            "PASS: Independent outputs transfer simultaneously"
        );

        // ----------------------------------------------------
        // FINAL REPORT
        // ----------------------------------------------------

        $display("");
        $display("========================================");
        $display(" N200 3D ROUTER VERIFICATION RESULTS");
        $display("========================================");

        $display(
            "DIRECTION TESTS: %0d / 26",
            direction_tests
        );

        $display(
            "LOCAL ROUTING TESTS: %0d",
            local_tests
        );

        $display(
            "ARBITRATION TESTS: %0d",
            arbitration_tests
        );

        $display(
            "SIMULTANEOUS TESTS: %0d",
            simultaneous_tests
        );

        if (
            direction_tests == 26 &&
            local_tests == 1 &&
            arbitration_tests == 1 &&
            simultaneous_tests == 1
        ) begin

            $display("");
            $display("ALL N200 3D ROUTER TESTS PASSED");
            $display("");

        end

        else begin

            $fatal(
                1,
                "N200 3D ROUTER VERIFICATION FAILED"
            );

        end

        $finish;

    end

    // --------------------------------------------------------
    // GLOBAL TIMEOUT
    // --------------------------------------------------------

    initial begin

        #100000;

        $fatal(
            1,
            "TIMEOUT: N200 3D ROUTER TESTBENCH"
        );

    end

endmodule

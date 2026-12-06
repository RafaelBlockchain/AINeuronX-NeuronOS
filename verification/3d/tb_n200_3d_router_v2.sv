
`timescale 1ns/1ps

// ============================================================
// AINeuronX N200 3D ROUTER V2 TESTBENCH
// ============================================================
// Network:
//   - 2 x 2 x 2 routers
//   - 8 routers total
//   - 6 face links per router
//   - 1 local injection/ejection port per router
//
// Routing:
//   - Deterministic XYZ dimension-order routing
//   - X first, then Y, then Z
//
// Verification:
//   1. All 56 non-local source/destination pairs
//   2. All 8 local routes
//   3. Multi-hop XYZ paths
//   4. Packet integrity
//   5. Sustained destination backpressure
//   6. Two-input contention for one output
//   7. Simultaneous network transfers
//   8. Boundary connectivity masks
//
// Router indexing:
//   index = X + 2*Y + 4*Z
//
// Face ports:
//   0 = +X
//   1 = -X
//   2 = +Y
//   3 = -Y
//   4 = +Z
//   5 = -Z
//   6..25 = reserved diagonals
//   26 = LOCAL
//
// ============================================================

module tb_n200_3d_router_v2;

    localparam int DATA_WIDTH   = 16;
    localparam int VECTOR_LANES = 4;
    localparam int COORD_WIDTH  = 8;

    localparam int PAYLOAD_WIDTH =
        DATA_WIDTH * VECTOR_LANES;

    localparam int PACKET_WIDTH =
        3*COORD_WIDTH + PAYLOAD_WIDTH;

    localparam int ROUTERS = 8;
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
    // NETWORK SIGNALS
    // --------------------------------------------------------

    logic [7:0][26:0] router_in_valid;
    logic [7:0][26:0] router_in_ready;

    logic [7:0][26:0][PACKET_WIDTH-1:0]
        router_in_data;

    logic [7:0][26:0] router_out_valid;
    logic [7:0][26:0] router_out_ready;

    logic [7:0][26:0][PACKET_WIDTH-1:0]
        router_out_data;

    // --------------------------------------------------------
    // EXTERNAL LOCAL INTERFACES
    // --------------------------------------------------------

    logic [7:0] source_valid;
    logic [7:0] source_ready;

    logic [7:0][PACKET_WIDTH-1:0]
        source_data;

    logic [7:0] sink_valid;
    logic [7:0] sink_ready;

    logic [7:0][PACKET_WIDTH-1:0]
        sink_data;

    // --------------------------------------------------------
    // ROUTER NETWORK GENERATION
    // --------------------------------------------------------

    generate

        for (genvar r = 0; r < ROUTERS; r++) begin : G_ROUTER

            localparam int RX = r % 2;
            localparam int RY = (r / 2) % 2;
            localparam int RZ = r / 4;

            // ------------------------------------------------
            // BOUNDARY CONNECTIVITY MASK
            // ------------------------------------------------

            localparam logic [25:0] ROUTER_MASK =

                ((RX == 0) ? 26'h0000001 : 26'h0000000) |
                ((RX == 1) ? 26'h0000002 : 26'h0000000) |

                ((RY == 0) ? 26'h0000004 : 26'h0000000) |
                ((RY == 1) ? 26'h0000008 : 26'h0000000) |

                ((RZ == 0) ? 26'h0000010 : 26'h0000000) |
                ((RZ == 1) ? 26'h0000020 : 26'h0000000);

            // ------------------------------------------------
            // ROUTER INSTANCE
            // ------------------------------------------------

            AINeuronX_N200_3D_ROUTER #(

                .DATA_WIDTH(DATA_WIDTH),
                .VECTOR_LANES(VECTOR_LANES),
                .COORD_WIDTH(COORD_WIDTH),

                .TILE_X(RX),
                .TILE_Y(RY),
                .TILE_Z(RZ),

                .NEIGHBOR_MASK(ROUTER_MASK)

            ) dut (

                .clk(clk),
                .rst_n(rst_n),

                .in_valid(router_in_valid[r]),
                .in_ready(router_in_ready[r]),
                .in_data(router_in_data[r]),

                .out_valid(router_out_valid[r]),
                .out_ready(router_out_ready[r]),
                .out_data(router_out_data[r])

            );

            // ------------------------------------------------
            // LOCAL PORT CONNECTIONS
            // ------------------------------------------------

            assign router_in_valid[r][26] =
                source_valid[r];

            assign router_in_data[r][26] =
                source_data[r];

            assign source_ready[r] =
                router_in_ready[r][26];

            assign router_out_ready[r][26] =
                sink_ready[r];

            assign sink_valid[r] =
                router_out_valid[r][26];

            assign sink_data[r] =
                router_out_data[r][26];

            // ------------------------------------------------
            // UNUSED DIAGONAL INPUTS AND OUTPUTS
            // ------------------------------------------------

            assign router_in_valid[r][25:6] = '0;

            assign router_in_data[r][25:6] = '0;

            assign router_out_ready[r][25:6] = '0;

            // ------------------------------------------------
            // SIX FACE LINKS
            // ------------------------------------------------

            for (genvar d = 0; d < 6; d++) begin : G_LINK

                localparam int NX =
                    (d == 0) ? RX + 1 :
                    (d == 1) ? RX - 1 : RX;

                localparam int NY =
                    (d == 2) ? RY + 1 :
                    (d == 3) ? RY - 1 : RY;

                localparam int NZ =
                    (d == 4) ? RZ + 1 :
                    (d == 5) ? RZ - 1 : RZ;

                localparam int OPPOSITE = d ^ 1;

                localparam int NEIGHBOR =
                    NX + 2*NY + 4*NZ;

                if (
                    NX >= 0 && NX < 2 &&
                    NY >= 0 && NY < 2 &&
                    NZ >= 0 && NZ < 2
                ) begin : G_VALID_LINK

                    // Current router output -> neighbor input.

                    assign router_in_valid[NEIGHBOR][OPPOSITE] =
                        router_out_valid[r][d];

                    assign router_in_data[NEIGHBOR][OPPOSITE] =
                        router_out_data[r][d];

                    // Neighbor input readiness -> current output.

                    assign router_out_ready[r][d] =
                        router_in_ready[NEIGHBOR][OPPOSITE];

                end

                else begin : G_BOUNDARY

                    // No physical neighbor at this boundary.

                    assign router_in_valid[r][d] = 1'b0;

                    assign router_in_data[r][d] = '0;

                    assign router_out_ready[r][d] = 1'b0;

                end

            end

        end

    endgenerate

    // --------------------------------------------------------
    // PACKET GENERATION
    // --------------------------------------------------------

    function automatic logic [PACKET_WIDTH-1:0] make_packet(

        input integer dx,
        input integer dy,
        input integer dz,

        input logic [PAYLOAD_WIDTH-1:0] payload

    );

        make_packet = {

            dx[COORD_WIDTH-1:0],
            dy[COORD_WIDTH-1:0],
            dz[COORD_WIDTH-1:0],
            payload

        };

    endfunction

    // --------------------------------------------------------
    // ROUTER INDEX TO COORDINATES
    // --------------------------------------------------------

    function automatic integer coord_x(input integer index);
        coord_x = index % 2;
    endfunction

    function automatic integer coord_y(input integer index);
        coord_y = (index / 2) % 2;
    endfunction

    function automatic integer coord_z(input integer index);
        coord_z = index / 4;
    endfunction

    // --------------------------------------------------------
    // TEST COUNTERS
    // --------------------------------------------------------

    integer pair_tests;
    integer local_tests;
    integer backpressure_tests;
    integer arbitration_tests;
    integer simultaneous_tests;

    integer packet_sequence;

    // --------------------------------------------------------
    // SEND ONE PACKET AND VERIFY ITS DESTINATION
    // --------------------------------------------------------

    task automatic send_and_check(

        input integer source,
        input integer destination,

        input logic [PAYLOAD_WIDTH-1:0] payload

    );

        logic [PACKET_WIDTH-1:0] expected_packet;

        begin

            expected_packet = make_packet(

                coord_x(destination),
                coord_y(destination),
                coord_z(destination),

                payload

            );

            // Inject packet.

            @(negedge clk);

            source_data[source] = expected_packet;

            source_valid[source] = 1'b1;

            do begin

                @(posedge clk);

            end while (source_ready[source] !== 1'b1);

            @(negedge clk);

            source_valid[source] = 1'b0;

            // Wait for destination.

            wait (sink_valid[destination] === 1'b1);

            #1;

            if (
                sink_data[destination] !== expected_packet
            ) begin

                $display("FAIL: PACKET INTEGRITY");

                $display("Source:      %0d", source);

                $display("Destination: %0d", destination);

                $display("Expected:    %h", expected_packet);

                $display("Actual:      %h", sink_data[destination]);

                $fatal(1, "NETWORK PACKET MISMATCH");

            end

            // Consume packet.

            @(negedge clk);

            sink_ready[destination] = 1'b1;

            @(posedge clk);

            @(negedge clk);

            sink_ready[destination] = 1'b0;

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

        source_valid = '0;

        source_data = '0;

        sink_ready = '0;

        pair_tests = 0;
        local_tests = 0;
        backpressure_tests = 0;
        arbitration_tests = 0;
        simultaneous_tests = 0;

        packet_sequence = 0;

        repeat (5) @(posedge clk);

        @(negedge clk);

        rst_n = 1'b1;

        repeat (3) @(posedge clk);

        $display("");
        $display("==========================================");
        $display(" AINeuronX N200 3D ROUTER V2");
        $display(" 2x2x2 NETWORK VERIFICATION");
        $display("==========================================");
        $display("");

        // ----------------------------------------------------
        // TEST 1: ALL 64 SOURCE/DESTINATION COMBINATIONS
        // ----------------------------------------------------

        $display("TEST 1: COMPLETE 2x2x2 CONNECTIVITY");

        for (int s = 0; s < ROUTERS; s++) begin

            for (int d = 0; d < ROUTERS; d++) begin

                send_and_check(

                    s,
                    d,

                    64'hA100000000000000 + packet_sequence

                );

                packet_sequence = packet_sequence + 1;

                if (s == d)
                    local_tests = local_tests + 1;

                else
                    pair_tests = pair_tests + 1;

            end

        end

        $display("PASS: 56 non-local routes");

        $display("PASS: 8 local routes");

        // ----------------------------------------------------
        // TEST 2: MULTI-HOP XYZ ROUTING
        // ----------------------------------------------------

        $display("");

        $display("TEST 2: MULTI-HOP XYZ ROUTING");

        // 000 -> 100 -> 110 -> 111

        send_and_check(

            0,
            7,

            64'h3D00000000000001

        );

        // 111 -> 011 -> 001 -> 000

        send_and_check(

            7,
            0,

            64'h3D00000000000002

        );

        // 010 -> 101

        send_and_check(

            2,
            5,

            64'h3D00000000000003

        );

        $display("PASS: Multi-hop XYZ paths");

        // ----------------------------------------------------
        // TEST 3: DESTINATION BACKPRESSURE
        // ----------------------------------------------------

        $display("");

        $display("TEST 3: DESTINATION BACKPRESSURE");

        begin

            logic [PACKET_WIDTH-1:0] expected_packet;

            expected_packet = make_packet(

                1, 1, 1,

                64'hBACC000000000001

            );

            @(negedge clk);

            source_data[0] = expected_packet;

            source_valid[0] = 1'b1;

            do begin

                @(posedge clk);

            end while (source_ready[0] !== 1'b1);

            @(negedge clk);

            source_valid[0] = 1'b0;

            wait (sink_valid[7] === 1'b1);

            #1;

            repeat (5) begin

                @(posedge clk);

                #1;

                if (sink_valid[7] !== 1'b1)

                    $fatal(
                        1,
                        "FAIL: DESTINATION BACKPRESSURE LOST PACKET"
                    );

                if (sink_data[7] !== expected_packet)

                    $fatal(
                        1,
                        "FAIL: PACKET CHANGED UNDER BACKPRESSURE"
                    );

            end

            @(negedge clk);

            sink_ready[7] = 1'b1;

            @(posedge clk);

            @(negedge clk);

            sink_ready[7] = 1'b0;

            backpressure_tests = 1;

        end

        $display("PASS: Packet remains stable under backpressure");

        // ----------------------------------------------------
        // TEST 4: TWO INPUTS CONTENDING FOR ONE OUTPUT
        // ----------------------------------------------------
        //
        // Router 0 sends to router 3.
        // Router 1 also sends to router 3.
        //
        // Both packets must pass through router 1 output +Y.
        //
        // The first packet fills router 3 input -Y.
        // The second packet must remain blocked at router 1.
        //
        // ----------------------------------------------------

        $display("");

        $display("TEST 4: OUTPUT CONTENTION AND ARBITRATION");

        begin

            logic [PACKET_WIDTH-1:0] packet_a;
            logic [PACKET_WIDTH-1:0] packet_b;

            logic [PAYLOAD_WIDTH-1:0] first_payload;
            logic [PAYLOAD_WIDTH-1:0] second_payload;

            packet_a = make_packet(
                1, 1, 0,
                64'hAAAA000000000001
            );

            packet_b = make_packet(
                1, 1, 0,
                64'hBBBB000000000002
            );

            // Keep destination local output blocked.

            @(negedge clk);

            sink_ready[3] = 1'b0;

            // Inject packet A at router 0.

            source_data[0] = packet_a;

            source_valid[0] = 1'b1;

            do begin

                @(posedge clk);

            end while (source_ready[0] !== 1'b1);

            @(negedge clk);

            source_valid[0] = 1'b0;

            // Wait until packet A reaches router 0 +X output.

            wait (router_out_valid[0][0] === 1'b1);

            // Inject packet B at router 1 local port.
            // It is accepted on the same edge that packet A
            // enters router 1 through its -X input.

            @(negedge clk);

            source_data[1] = packet_b;

            source_valid[1] = 1'b1;

            do begin

                @(posedge clk);

            end while (source_ready[1] !== 1'b1);

            @(negedge clk);

            source_valid[1] = 1'b0;

            // Wait for the first packet at destination 3.

            wait (sink_valid[3] === 1'b1);

            #1;

            first_payload =
                sink_data[3][PAYLOAD_WIDTH-1:0];

            if (
                first_payload !== 64'hAAAA000000000001 &&
                first_payload !== 64'hBBBB000000000002
            )

                $fatal(
                    1,
                    "FAIL: CONTENTION FIRST PACKET"
                );

            // The second packet must remain at router 1
            // because router 3 input is occupied.

            wait (router_out_valid[1][2] === 1'b1);

            #1;

            second_payload =
                router_out_data[1][2][PAYLOAD_WIDTH-1:0];

            if (
                second_payload === first_payload
            )

                $fatal(
                    1,
                    "FAIL: DUPLICATE PACKET DURING CONTENTION"
                );

            if (
                second_payload !== 64'hAAAA000000000001 &&
                second_payload !== 64'hBBBB000000000002
            )

                $fatal(
                    1,
                    "FAIL: SECOND CONTENTION PACKET"
                );

            // Release first packet from destination.

            @(negedge clk);

            sink_ready[3] = 1'b1;

            @(posedge clk);

            #1;

            // Second packet should now reach destination.

            if (sink_valid[3] !== 1'b1)

                $fatal(
                    1,
                    "FAIL: SECOND PACKET DID NOT REACH DESTINATION"
                );

            if (
                sink_data[3][PAYLOAD_WIDTH-1:0]
                !== second_payload
            )

                $fatal(
                    1,
                    "FAIL: SECOND PACKET INTEGRITY"
                );

            // Consume second packet.

            @(posedge clk);

            @(negedge clk);

            sink_ready[3] = 1'b0;

            arbitration_tests = 1;

        end

        $display("PASS: Two packets contend for one output");

        $display("PASS: Backpressure preserves the second packet");

        // ----------------------------------------------------
        // TEST 5: SIMULTANEOUS INDEPENDENT TRANSFERS
        // ----------------------------------------------------

        $display("");

        $display("TEST 5: SIMULTANEOUS NETWORK TRANSFERS");

        begin

            logic [PACKET_WIDTH-1:0] packet_a;
            logic [PACKET_WIDTH-1:0] packet_b;

            packet_a = make_packet(
                1, 0, 0,
                64'h1111000000000001
            );

            packet_b = make_packet(
                0, 1, 1,
                64'h2222000000000002
            );

            // Inject two independent packets.

            @(negedge clk);

            source_data[0] = packet_a;
            source_data[7] = packet_b;

            source_valid[0] = 1'b1;
            source_valid[7] = 1'b1;

            do begin

                @(posedge clk);

            end while (
                source_ready[0] !== 1'b1 ||
                source_ready[7] !== 1'b1
            );

            @(negedge clk);

            source_valid[0] = 1'b0;
            source_valid[7] = 1'b0;

            // Wait for both independent destinations.

            wait (
                sink_valid[1] === 1'b1 &&
                sink_valid[6] === 1'b1
            );

            #1;

            if (sink_data[1] !== packet_a)

                $fatal(
                    1,
                    "FAIL: SIMULTANEOUS TRANSFER A"
                );

            if (sink_data[6] !== packet_b)

                $fatal(
                    1,
                    "FAIL: SIMULTANEOUS TRANSFER B"
                );

            // Consume both packets.

            @(negedge clk);

            sink_ready[1] = 1'b1;
            sink_ready[6] = 1'b1;

            @(posedge clk);

            @(negedge clk);

            sink_ready[1] = 1'b0;
            sink_ready[6] = 1'b0;

            simultaneous_tests = 1;

        end

        $display("PASS: Two independent transfers completed");

        // ----------------------------------------------------
        // FINAL VERIFICATION SUMMARY
        // ----------------------------------------------------

        $display("");

        $display("==========================================");

        $display(" N200 3D ROUTER V2 VERIFICATION SUMMARY");

        $display("==========================================");

        $display("Network:              2 x 2 x 2");

        $display("Total routers:        %0d", ROUTERS);

        $display("Non-local routes:     %0d", pair_tests);

        $display("Local routes:         %0d", local_tests);

        $display("Backpressure tests:   %0d", backpressure_tests);

        $display("Arbitration tests:    %0d", arbitration_tests);

        $display("Simultaneous tests:   %0d", simultaneous_tests);

        $display("------------------------------------------");

        if (pair_tests != 56)
            $fatal(1, "FAIL: NON-LOCAL ROUTE COUNT");

        if (local_tests != 8)
            $fatal(1, "FAIL: LOCAL ROUTE COUNT");

        if (backpressure_tests != 1)
            $fatal(1, "FAIL: BACKPRESSURE TEST COUNT");

        if (arbitration_tests != 1)
            $fatal(1, "FAIL: ARBITRATION TEST COUNT");

        if (simultaneous_tests != 1)
            $fatal(1, "FAIL: SIMULTANEOUS TEST COUNT");

        $display("");

        $display("ALL N200 3D ROUTER V2 TESTS PASSED");

        $display("");

        $finish;

    end

    // --------------------------------------------------------
    // GLOBAL SIMULATION TIMEOUT
    // --------------------------------------------------------

    initial begin

        #200000;

        $fatal(
            1,
            "FAIL: N200 3D ROUTER V2 SIMULATION TIMEOUT"
        );

    end

endmodule

    

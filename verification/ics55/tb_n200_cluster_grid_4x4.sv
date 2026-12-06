
`timescale 1ns/1ps

module tb_n200_cluster_grid_4x4;

    localparam int GRID_ROWS    = 4;
    localparam int GRID_COLS    = 4;
    localparam int ARRAY_SIZE   = 32;
    localparam int DATA_WIDTH   = 16;
    localparam int VECTOR_LANES = 4;

    localparam int VECTOR_WIDTH = DATA_WIDTH * VECTOR_LANES;
    localparam int CHANNELS_A   = GRID_ROWS * ARRAY_SIZE;
    localparam int CHANNELS_B   = GRID_COLS * ARRAY_SIZE;
    localparam int CLUSTERS     = GRID_ROWS * GRID_COLS;
    localparam int TILE_COUNT   = ARRAY_SIZE * ARRAY_SIZE;
    localparam int TOTAL_TILES  = CLUSTERS * TILE_COUNT;

    logic clk;
    logic rst_n;

    logic [CHANNELS_A-1:0] a_west_valid;
    logic [CHANNELS_A-1:0] a_west_ready;
    logic [CHANNELS_A*VECTOR_WIDTH-1:0] a_west_data;

    logic [CHANNELS_B-1:0] b_north_valid;
    logic [CHANNELS_B-1:0] b_north_ready;
    logic [CHANNELS_B*VECTOR_WIDTH-1:0] b_north_data;

    logic [CHANNELS_A-1:0] a_east_valid;
    logic [CHANNELS_A-1:0] a_east_ready;
    logic [CHANNELS_A*VECTOR_WIDTH-1:0] a_east_data;

    logic [CHANNELS_B-1:0] b_south_valid;
    logic [CHANNELS_B-1:0] b_south_ready;
    logic [CHANNELS_B*VECTOR_WIDTH-1:0] b_south_data;

    logic [TOTAL_TILES-1:0] result_valid;
    logic [TOTAL_TILES-1:0] result_ready;

    logic [TOTAL_TILES*VECTOR_WIDTH-1:0] result_data;

    logic [CHANNELS_A-1:0] a_accept_sample;
    logic [CHANNELS_B-1:0] b_accept_sample;

    logic [VECTOR_WIDTH-1:0]
        a_expected [0:CHANNELS_A-1];

    logic [VECTOR_WIDTH-1:0]
        b_expected [0:CHANNELS_B-1];

    logic [TOTAL_TILES*VECTOR_WIDTH-1:0] saved_result_data;
    logic [CHANNELS_A*VECTOR_WIDTH-1:0] saved_a_east_data;
    logic [CHANNELS_B*VECTOR_WIDTH-1:0] saved_b_south_data;

    integer channel_index;
    integer r, c, y, x, lane;
    integer cluster_index;
    integer tile_index;
    integer result_index;
    integer result_offset;
    integer cycles;
    integer verified_results;
    integer verified_lanes;
    integer verified_a;
    integer verified_b;

    logic [DATA_WIDTH-1:0] expected_value;
    logic [DATA_WIDTH-1:0] actual_value;

    AINeuronX_N200_CLUSTER_GRID_MXN #(
        .GRID_ROWS(GRID_ROWS),
        .GRID_COLS(GRID_COLS),
        .ARRAY_SIZE(ARRAY_SIZE),
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),

        .a_west_valid(a_west_valid),
        .a_west_ready(a_west_ready),
        .a_west_data(a_west_data),

        .b_north_valid(b_north_valid),
        .b_north_ready(b_north_ready),
        .b_north_data(b_north_data),

        .a_east_valid(a_east_valid),
        .a_east_ready(a_east_ready),
        .a_east_data(a_east_data),

        .b_south_valid(b_south_valid),
        .b_south_ready(b_south_ready),
        .b_south_data(b_south_data),

        .result_valid(result_valid),
        .result_ready(result_ready),
        .result_data(result_data)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin

        rst_n = 1'b0;

        a_west_valid = '0;
        b_north_valid = '0;
        a_west_data = '0;
        b_north_data = '0;

        result_ready = '0;
        a_east_ready = '0;
        b_south_ready = '0;

        a_accept_sample = '0;
        b_accept_sample = '0;

        verified_results = 0;
        verified_lanes = 0;
        verified_a = 0;
        verified_b = 0;
        cycles = 0;

        $display("==================================================");
        $display(" AINeuronX N200 - 4x4 CLUSTER GRID TEST");
        $display("==================================================");
        $display("GRID:              %0d x %0d", GRID_ROWS, GRID_COLS);
        $display("CLUSTERS:          %0d", CLUSTERS);
        $display("TILES PER CLUSTER: %0d", TILE_COUNT);
        $display("TOTAL TILES:       %0d", TOTAL_TILES);
        $display("VECTOR LANES:      %0d", VECTOR_LANES);
        $display("VECTOR WIDTH:      %0d bits", VECTOR_WIDTH);

        repeat (5) @(posedge clk);
        #1;
        rst_n = 1'b1;

        // ------------------------------------------------
        // PREPARE ALL WEST A INPUT CHANNELS
        // ------------------------------------------------

        for (channel_index = 0;
             channel_index < CHANNELS_A;
             channel_index = channel_index + 1) begin

            a_west_valid[channel_index] = 1'b1;

            a_expected[channel_index] = '0;

            for (lane = 0; lane < VECTOR_LANES; lane = lane + 1) begin

                a_expected[channel_index][lane*DATA_WIDTH +: DATA_WIDTH] =
                    ((channel_index * 13) + (lane * 7) + 101)
                    & 16'hFFFF;

                a_west_data[
                    channel_index*VECTOR_WIDTH + lane*DATA_WIDTH
                    +: DATA_WIDTH
                ] =
                    a_expected[channel_index][lane*DATA_WIDTH +: DATA_WIDTH];

            end
        end

        // ------------------------------------------------
        // PREPARE ALL NORTH B INPUT CHANNELS
        // ------------------------------------------------

        for (channel_index = 0;
             channel_index < CHANNELS_B;
             channel_index = channel_index + 1) begin

            b_north_valid[channel_index] = 1'b1;

            b_expected[channel_index] = '0;

            for (lane = 0; lane < VECTOR_LANES; lane = lane + 1) begin

                b_expected[channel_index][lane*DATA_WIDTH +: DATA_WIDTH] =
                    ((channel_index * 17) + (lane * 11) + 53)
                    & 16'hFFFF;

                b_north_data[
                    channel_index*VECTOR_WIDTH + lane*DATA_WIDTH
                    +: DATA_WIDTH
                ] =
                    b_expected[channel_index][lane*DATA_WIDTH +: DATA_WIDTH];

            end
        end

        // ------------------------------------------------
        // PHASE 1: ACCEPT ALL EXTERNAL INPUT CHANNELS
        // ------------------------------------------------

        $display("[1/5] Sending all A and B input channels...");

        cycles = 0;

        while ((|a_west_valid) || (|b_north_valid)) begin

            @(posedge clk);

            // Sample handshakes before sequential updates.
            a_accept_sample = a_west_valid & a_west_ready;
            b_accept_sample = b_north_valid & b_north_ready;

            #1;

            a_west_valid = a_west_valid & ~a_accept_sample;
            b_north_valid = b_north_valid & ~b_accept_sample;

            cycles = cycles + 1;

            if (cycles > 20000)
                $fatal(1, "TIMEOUT: external input acceptance");

        end

        $display("    All 128 A and 128 B channels accepted.");
        $display("    Input acceptance cycles: %0d", cycles);

        // ------------------------------------------------
        // PHASE 2: WAIT FOR ALL LOCAL RESULTS
        // All outputs remain blocked.
        // ------------------------------------------------

        $display("[2/5] Waiting for all 16384 tile results...");

        cycles = 0;

        while (!( &result_valid )) begin

            @(posedge clk);
            #1;

            cycles = cycles + 1;

            if (cycles > 20000)
                $fatal(1, "TIMEOUT: waiting for all tile results");

        end

        if (!( &a_east_valid ))
            $fatal(1, "A east boundary outputs incomplete");

        if (!( &b_south_valid ))
            $fatal(1, "B south boundary outputs incomplete");

        $display("    All 16384 results are valid.");
        $display("    A east and B south boundaries are valid.");
        $display("    Output retention confirmed before release.");

        // ------------------------------------------------
        // PHASE 3: VERIFY ALL 16384 TILE RESULTS
        //
        // cluster_index = r*GRID_COLS+c
        // tile_index    = y*ARRAY_SIZE+x
        // result_index  = cluster_index*TILE_COUNT+tile_index
        //
        // A channel = r*ARRAY_SIZE+y
        // B channel = c*ARRAY_SIZE+x
        //
        // Each lane performs modular 16-bit addition.
        // ------------------------------------------------

        $display("[3/5] Verifying every vector result...");

        verified_results = 0;
        verified_lanes = 0;

        for (r = 0; r < GRID_ROWS; r = r + 1) begin

            for (c = 0; c < GRID_COLS; c = c + 1) begin

                cluster_index = r * GRID_COLS + c;

                for (y = 0; y < ARRAY_SIZE; y = y + 1) begin

                    for (x = 0; x < ARRAY_SIZE; x = x + 1) begin

                        tile_index = y * ARRAY_SIZE + x;

                        result_index =
                            cluster_index*TILE_COUNT + tile_index;

                        result_offset = result_index * VECTOR_WIDTH;

                        for (lane = 0;
                             lane < VECTOR_LANES;
                             lane = lane + 1) begin

                            expected_value =
                                (
                                    a_expected[r*ARRAY_SIZE+y]
                                        [lane*DATA_WIDTH +: DATA_WIDTH]
                                    +
                                    b_expected[c*ARRAY_SIZE+x]
                                        [lane*DATA_WIDTH +: DATA_WIDTH]
                                ) & 16'hFFFF;

                            actual_value = result_data[
                                result_offset + lane*DATA_WIDTH
                                +: DATA_WIDTH
                            ];

                            if (actual_value !== expected_value) begin

                                $display("RESULT MISMATCH:");
                                $display("  Cluster: (%0d,%0d)", r, c);
                                $display("  Tile:    (%0d,%0d)", y, x);
                                $display("  Lane:    %0d", lane);
                                $display("  Expected: 0x%04h", expected_value);
                                $display("  Actual:   0x%04h", actual_value);

                                $fatal(
                                    1,
                                    "N200 4x4 result verification failed"
                                );

                            end

                            verified_lanes = verified_lanes + 1;

                        end

                        verified_results = verified_results + 1;

                    end
                end
            end
        end

        if (verified_results != TOTAL_TILES)
            $fatal(1, "Incorrect number of verified tile results");

        if (verified_lanes != TOTAL_TILES*VECTOR_LANES)
            $fatal(1, "Incorrect number of verified vector lanes");

        $display("    VERIFIED TILE RESULTS: %0d", verified_results);
        $display("    VERIFIED VECTOR LANES: %0d", verified_lanes);

        // ------------------------------------------------
        // PHASE 4: VERIFY EXTERNAL PROPAGATION
        // ------------------------------------------------

        $display("[4/5] Verifying A east and B south propagation...");

        verified_a = 0;
        verified_b = 0;

        for (channel_index = 0;
             channel_index < CHANNELS_A;
             channel_index = channel_index + 1) begin

            if (!a_east_valid[channel_index])
                $fatal(1, "A east output missing at channel %0d",
                       channel_index);

            for (lane = 0; lane < VECTOR_LANES; lane = lane + 1) begin

                actual_value = a_east_data[
                    channel_index*VECTOR_WIDTH + lane*DATA_WIDTH
                    +: DATA_WIDTH
                ];

                expected_value = a_expected[channel_index]
                    [lane*DATA_WIDTH +: DATA_WIDTH];

                if (actual_value !== expected_value)
                    $fatal(1,
                        "A propagation mismatch channel=%0d lane=%0d",
                        channel_index, lane);

            end

            verified_a = verified_a + 1;

        end

        for (channel_index = 0;
             channel_index < CHANNELS_B;
             channel_index = channel_index + 1) begin

            if (!b_south_valid[channel_index])
                $fatal(1, "B south output missing at channel %0d",
                       channel_index);

            for (lane = 0; lane < VECTOR_LANES; lane = lane + 1) begin

                actual_value = b_south_data[
                    channel_index*VECTOR_WIDTH + lane*DATA_WIDTH
                    +: DATA_WIDTH
                ];

                expected_value = b_expected[channel_index]
                    [lane*DATA_WIDTH +: DATA_WIDTH];

                if (actual_value !== expected_value)
                    $fatal(1,
                        "B propagation mismatch channel=%0d lane=%0d",
                        channel_index, lane);

            end

            verified_b = verified_b + 1;

        end

        $display("    A EAST CHANNELS VERIFIED: %0d", verified_a);
        $display("    B SOUTH CHANNELS VERIFIED: %0d", verified_b);

        // ------------------------------------------------
        // PHASE 5: BACKPRESSURE AND OUTPUT RECOVERY
        // ------------------------------------------------

        $display("[5/5] Checking backpressure and output recovery...");

        saved_result_data = result_data;
        saved_a_east_data = a_east_data;
        saved_b_south_data = b_south_data;

        // Hold all outputs blocked for five clock cycles.
        repeat (5) begin

            @(posedge clk);
            #1;

            if (result_valid !== {TOTAL_TILES{1'b1}})
                $fatal(1, "Result valid dropped under backpressure");

            if (a_east_valid !== {CHANNELS_A{1'b1}})
                $fatal(1, "A east valid dropped under backpressure");

            if (b_south_valid !== {CHANNELS_B{1'b1}})
                $fatal(1, "B south valid dropped under backpressure");

            if (result_data !== saved_result_data)
                $fatal(1, "Result data changed under backpressure");

            if (a_east_data !== saved_a_east_data)
                $fatal(1, "A east data changed under backpressure");

            if (b_south_data !== saved_b_south_data)
                $fatal(1, "B south data changed under backpressure");

        end

        $display("    PASS: All outputs retained under backpressure.");

        // Release all outputs.
        @(negedge clk);

        result_ready = '1;
        a_east_ready = '1;
        b_south_ready = '1;

        cycles = 0;

        while ((|result_valid) ||
               (|a_east_valid) ||
               (|b_south_valid)) begin

            @(posedge clk);
            #1;

            cycles = cycles + 1;

            if (cycles > 100)
                $fatal(1, "TIMEOUT: output recovery");

        end

        if (!( &a_west_ready ))
            $fatal(1, "A west inputs did not recover");

        if (!( &b_north_ready ))
            $fatal(1, "B north inputs did not recover");

        $display("    PASS: All result channels released.");
        $display("    PASS: A east boundary recovered.");
        $display("    PASS: B south boundary recovered.");
        $display("    PASS: All input channels ready again.");

        // ------------------------------------------------
        // FINAL REPORT
        // ------------------------------------------------

        $display("");
        $display("==================================================");
        $display(" ALL TESTS PASSED");
        $display("==================================================");
        $display("GRID:                 4 x 4");
        $display("CLUSTERS:             %0d", CLUSTERS);
        $display("TILES PER CLUSTER:    %0d", TILE_COUNT);
        $display("TOTAL TILES:          %0d", TOTAL_TILES);
        $display("VERIFIED RESULTS:     %0d", verified_results);
        $display("VERIFIED LANES:       %0d", verified_lanes);
        $display("A CHANNELS VERIFIED:  %0d", verified_a);
        $display("B CHANNELS VERIFIED:  %0d", verified_b);
        $display("BACKPRESSURE:         PASS");
        $display("OUTPUT RECOVERY:      PASS");
        $display("==================================================");

        $finish;

    end

endmodule

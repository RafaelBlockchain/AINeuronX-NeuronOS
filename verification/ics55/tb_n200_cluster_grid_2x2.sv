
`timescale 1ns/1ps

module tb_n200_cluster_grid_2x2;

    localparam integer ARRAY_SIZE      = 32;
    localparam integer DATA_WIDTH      = 16;
    localparam integer VECTOR_LANES    = 4;
    localparam integer VECTOR_WIDTH    = DATA_WIDTH * VECTOR_LANES;
    localparam integer TILE_COUNT      = ARRAY_SIZE * ARRAY_SIZE;
    localparam integer TOTAL_WIDTH     = TILE_COUNT * VECTOR_WIDTH;
    localparam integer GRID_WIDTH      = 2 * ARRAY_SIZE;
    localparam integer GRID_DATA_WIDTH = GRID_WIDTH * VECTOR_WIDTH;

    reg clk;
    reg rst_n;

    // =====================================================
    // EXTERNAL INPUTS
    // =====================================================

    reg [GRID_WIDTH-1:0] a_west_valid;
    wire [GRID_WIDTH-1:0] a_west_ready;
    reg [GRID_DATA_WIDTH-1:0] a_west_data;

    reg [GRID_WIDTH-1:0] b_north_valid;
    wire [GRID_WIDTH-1:0] b_north_ready;
    reg [GRID_DATA_WIDTH-1:0] b_north_data;

    // =====================================================
    // EXTERNAL OUTPUTS
    // =====================================================

    wire [GRID_WIDTH-1:0] a_east_valid;
    reg  [GRID_WIDTH-1:0] a_east_ready;
    wire [GRID_DATA_WIDTH-1:0] a_east_data;

    wire [GRID_WIDTH-1:0] b_south_valid;
    reg  [GRID_WIDTH-1:0] b_south_ready;
    wire [GRID_DATA_WIDTH-1:0] b_south_data;

    // =====================================================
    // CLUSTER RESULTS
    // =====================================================

    wire [TILE_COUNT-1:0] result_00_valid;
    reg  [TILE_COUNT-1:0] result_00_ready;
    wire [TOTAL_WIDTH-1:0] result_00_data;

    wire [TILE_COUNT-1:0] result_10_valid;
    reg  [TILE_COUNT-1:0] result_10_ready;
    wire [TOTAL_WIDTH-1:0] result_10_data;

    wire [TILE_COUNT-1:0] result_01_valid;
    reg  [TILE_COUNT-1:0] result_01_ready;
    wire [TOTAL_WIDTH-1:0] result_01_data;

    wire [TILE_COUNT-1:0] result_11_valid;
    reg  [TILE_COUNT-1:0] result_11_ready;
    wire [TOTAL_WIDTH-1:0] result_11_data;

    // =====================================================
    // EXPECTED INPUT DATA
    // =====================================================

    reg [VECTOR_WIDTH-1:0] expected_a [0:GRID_WIDTH-1];
    reg [VECTOR_WIDTH-1:0] expected_b [0:GRID_WIDTH-1];

    integer transaction_count;

    // =====================================================
    // DEVICE UNDER TEST
    // =====================================================

    AINeuronX_N200_CLUSTER_GRID_2X2 #(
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

        .result_00_valid(result_00_valid),
        .result_00_ready(result_00_ready),
        .result_00_data(result_00_data),

        .result_10_valid(result_10_valid),
        .result_10_ready(result_10_ready),
        .result_10_data(result_10_data),

        .result_01_valid(result_01_valid),
        .result_01_ready(result_01_ready),
        .result_01_data(result_01_data),

        .result_11_valid(result_11_valid),
        .result_11_ready(result_11_ready),
        .result_11_data(result_11_data)
    );

    // =====================================================
    // CLOCK
    // =====================================================

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // =====================================================
    // REFERENCE ARITHMETIC
    // Four independent modular 16-bit additions.
    // =====================================================

    function automatic [VECTOR_WIDTH-1:0] reference_add;
        input [VECTOR_WIDTH-1:0] a;
        input [VECTOR_WIDTH-1:0] b;

        reg [VECTOR_WIDTH-1:0] result;
        reg [DATA_WIDTH-1:0] lane_a;
        reg [DATA_WIDTH-1:0] lane_b;
        reg [DATA_WIDTH-1:0] lane_result;

        integer k;

        begin
            result = {VECTOR_WIDTH{1'b0}};

            for (k = 0; k < VECTOR_LANES; k = k + 1) begin

                lane_a = a[k*DATA_WIDTH +: DATA_WIDTH];
                lane_b = b[k*DATA_WIDTH +: DATA_WIDTH];

                lane_result = lane_a + lane_b;

                result[k*DATA_WIDTH +: DATA_WIDTH] =
                    lane_result;

            end

            reference_add = result;
        end
    endfunction

    // =====================================================
    // PREPARE TRANSACTION
    // =====================================================

    task automatic prepare_transaction;
        input integer tx;

        integer group_id;
        integer channel;
        integer lane;

        reg [15:0] value_a;
        reg [15:0] value_b;

        begin

            for (group_id = 0; group_id < 2; group_id = group_id + 1) begin

                for (channel = 0; channel < ARRAY_SIZE; channel = channel + 1) begin

                    expected_a[group_id*ARRAY_SIZE + channel] =
                        {VECTOR_WIDTH{1'b0}};

                    expected_b[group_id*ARRAY_SIZE + channel] =
                        {VECTOR_WIDTH{1'b0}};

                    for (lane = 0; lane < VECTOR_LANES; lane = lane + 1) begin

                        value_a = 16'h0100
                                + tx * 16'h1000
                                + group_id * 16'h2000
                                + channel * 16'h0020
                                + lane * 16'h0011;

                        value_b = 16'h0020
                                + tx * 16'h0200
                                + group_id * 16'h0800
                                + channel * 16'h0010
                                + lane * 16'h0007;

                        expected_a[group_id*ARRAY_SIZE + channel]
                            [lane*DATA_WIDTH +: DATA_WIDTH] = value_a;

                        expected_b[group_id*ARRAY_SIZE + channel]
                            [lane*DATA_WIDTH +: DATA_WIDTH] = value_b;

                    end
                end
            end
        end
    endtask

    // =====================================================
    // SEND ALL 64 A AND 64 B CHANNELS
    // =====================================================

    task automatic send_inputs;

        integer ch;
        integer timeout;
        integer a_remaining;
        integer b_remaining;

        reg [GRID_WIDTH-1:0] a_done;
        reg [GRID_WIDTH-1:0] b_done;

        reg [GRID_WIDTH-1:0] a_ready_sample;
        reg [GRID_WIDTH-1:0] b_ready_sample;

        begin

            timeout = 0;
            a_remaining = GRID_WIDTH;
            b_remaining = GRID_WIDTH;

            a_done = {GRID_WIDTH{1'b0}};
            b_done = {GRID_WIDTH{1'b0}};

            @(negedge clk);

            a_west_valid = {GRID_WIDTH{1'b1}};
            b_north_valid = {GRID_WIDTH{1'b1}};

            for (ch = 0; ch < GRID_WIDTH; ch = ch + 1) begin

                a_west_data[ch*VECTOR_WIDTH +: VECTOR_WIDTH] =
                    expected_a[ch];

                b_north_data[ch*VECTOR_WIDTH +: VECTOR_WIDTH] =
                    expected_b[ch];

            end

            while (timeout < 30000 &&
                  (a_remaining > 0 || b_remaining > 0)) begin

                @(posedge clk);

                // Sample handshake signals at the active edge.
                a_ready_sample = a_west_ready;
                b_ready_sample = b_north_ready;

                #1;

                for (ch = 0; ch < GRID_WIDTH; ch = ch + 1) begin

                    if (!a_done[ch] && a_ready_sample[ch]) begin
                        a_done[ch] = 1'b1;
                        a_west_valid[ch] = 1'b0;
                        a_remaining = a_remaining - 1;
                    end

                    if (!b_done[ch] && b_ready_sample[ch]) begin
                        b_done[ch] = 1'b1;
                        b_north_valid[ch] = 1'b0;
                        b_remaining = b_remaining - 1;
                    end

                end

                timeout = timeout + 1;

            end

            if (a_remaining != 0)
                $fatal(1, "TIMEOUT: A input channels not accepted");

            if (b_remaining != 0)
                $fatal(1, "TIMEOUT: B input channels not accepted");

            $display("PASS: All 64 A channels accepted");
            $display("PASS: All 64 B channels accepted");

        end
    endtask

    // =====================================================
    // WAIT FOR ALL 4096 LOCAL RESULTS
    // =====================================================

    task automatic wait_for_outputs;

        integer timeout;
        reg outputs_complete;

        begin

            timeout = 0;
            outputs_complete = 1'b0;

            while (timeout < 60000 && !outputs_complete) begin

                @(posedge clk);
                #1;

                outputs_complete =
                    (&result_00_valid) &&
                    (&result_10_valid) &&
                    (&result_01_valid) &&
                    (&result_11_valid) &&
                    (&a_east_valid) &&
                    (&b_south_valid);

                timeout = timeout + 1;

            end

            if (!outputs_complete)
                $fatal(1, "TIMEOUT: Cluster Grid outputs incomplete");

            $display("PASS: 4096 local results are valid");
            $display("PASS: All 64 A east outputs are valid");
            $display("PASS: All 64 B south outputs are valid");

        end
    endtask

    // =====================================================
    // CHECK ONE CLUSTER
    //
    // 0 = 00 top-left
    // 1 = 10 top-right
    // 2 = 01 bottom-left
    // 3 = 11 bottom-right
    // =====================================================

    task automatic check_cluster;
        input integer cluster_id;

        integer row;
        integer col;
        integer tile;
        integer a_group;
        integer b_group;

        reg [VECTOR_WIDTH-1:0] actual;
        reg [VECTOR_WIDTH-1:0] expected;

        begin

            a_group = (cluster_id < 2) ? 0 : 1;
            b_group = cluster_id % 2;

            for (row = 0; row < ARRAY_SIZE; row = row + 1) begin

                for (col = 0; col < ARRAY_SIZE; col = col + 1) begin

                    tile = row * ARRAY_SIZE + col;

                    expected = reference_add(
                        expected_a[a_group*ARRAY_SIZE + row],
                        expected_b[b_group*ARRAY_SIZE + col]
                    );

                    case (cluster_id)

                        0: actual =
                            result_00_data[tile*VECTOR_WIDTH +: VECTOR_WIDTH];

                        1: actual =
                            result_10_data[tile*VECTOR_WIDTH +: VECTOR_WIDTH];

                        2: actual =
                            result_01_data[tile*VECTOR_WIDTH +: VECTOR_WIDTH];

                        3: actual =
                            result_11_data[tile*VECTOR_WIDTH +: VECTOR_WIDTH];

                        default:
                            $fatal(1, "Invalid cluster ID");

                    endcase

                    if (actual !== expected) begin

                        $display("CLUSTER ERROR");
                        $display("Cluster: %0d", cluster_id);
                        $display("Tile row: %0d", row);
                        $display("Tile col: %0d", col);
                        $display("Expected: %h", expected);
                        $display("Actual:   %h", actual);

                        $fatal(1, "Cluster local result mismatch");

                    end

                end
            end

            $display("PASS: Cluster %0d - 1024 local results", cluster_id);

        end
    endtask

    // =====================================================
    // CHECK ALL FOUR CLUSTERS
    // =====================================================

    task automatic check_all_results;
        begin

            check_cluster(0);
            check_cluster(1);
            check_cluster(2);
            check_cluster(3);

            $display("PASS: All 4096 local results verified");

        end
    endtask

    // =====================================================
    // CHECK A HORIZONTAL PROPAGATION
    // =====================================================

    task automatic check_a_propagation;

        integer group_id;
        integer row;

        reg [VECTOR_WIDTH-1:0] actual;

        begin

            for (group_id = 0; group_id < 2; group_id = group_id + 1) begin

                for (row = 0; row < ARRAY_SIZE; row = row + 1) begin

                    actual = a_east_data[
                        (group_id*ARRAY_SIZE + row)*VECTOR_WIDTH
                        +: VECTOR_WIDTH
                    ];

                    if (actual !== expected_a[group_id*ARRAY_SIZE + row])
                        $fatal(1, "A propagation mismatch group=%0d row=%0d",
                               group_id, row);

                end
            end

            $display("PASS: A propagated through both cluster rows");

        end
    endtask

    // =====================================================
    // CHECK B VERTICAL PROPAGATION
    // =====================================================

    task automatic check_b_propagation;

        integer group_id;
        integer col;

        reg [VECTOR_WIDTH-1:0] actual;

        begin

            for (group_id = 0; group_id < 2; group_id = group_id + 1) begin

                for (col = 0; col < ARRAY_SIZE; col = col + 1) begin

                    actual = b_south_data[
                        (group_id*ARRAY_SIZE + col)*VECTOR_WIDTH
                        +: VECTOR_WIDTH
                    ];

                    if (actual !== expected_b[group_id*ARRAY_SIZE + col])
                        $fatal(1, "B propagation mismatch group=%0d col=%0d",
                               group_id, col);

                end
            end

            $display("PASS: B propagated through both cluster columns");

        end
    endtask

    // =====================================================
    // BACKPRESSURE RETENTION
    // =====================================================

    task automatic check_backpressure;

        reg [TOTAL_WIDTH-1:0] saved_00;
        reg [TOTAL_WIDTH-1:0] saved_10;
        reg [TOTAL_WIDTH-1:0] saved_01;
        reg [TOTAL_WIDTH-1:0] saved_11;

        reg [GRID_DATA_WIDTH-1:0] saved_a_east;
        reg [GRID_DATA_WIDTH-1:0] saved_b_south;

        integer n;

        begin

            saved_00 = result_00_data;
            saved_10 = result_10_data;
            saved_01 = result_01_data;
            saved_11 = result_11_data;

            saved_a_east = a_east_data;
            saved_b_south = b_south_data;

            for (n = 0; n < 5; n = n + 1) begin

                @(posedge clk);
                #1;

                if (result_00_valid !== {TILE_COUNT{1'b1}} ||
                    result_10_valid !== {TILE_COUNT{1'b1}} ||
                    result_01_valid !== {TILE_COUNT{1'b1}} ||
                    result_11_valid !== {TILE_COUNT{1'b1}})
                    $fatal(1, "Result valid dropped under backpressure");

                if (a_east_valid !== {GRID_WIDTH{1'b1}})
                    $fatal(1, "A east valid dropped under backpressure");

                if (b_south_valid !== {GRID_WIDTH{1'b1}})
                    $fatal(1, "B south valid dropped under backpressure");

                if (result_00_data !== saved_00 ||
                    result_10_data !== saved_10 ||
                    result_01_data !== saved_01 ||
                    result_11_data !== saved_11)
                    $fatal(1, "Local result data changed under backpressure");

                if (a_east_data !== saved_a_east)
                    $fatal(1, "A east data changed under backpressure");

                if (b_south_data !== saved_b_south)
                    $fatal(1, "B south data changed under backpressure");

            end

            $display("PASS: All cluster outputs retained under backpressure");

        end
    endtask

    // =====================================================
    // RELEASE OUTPUTS AND CHECK RECOVERY
    // =====================================================

    task automatic wait_for_recovery;

        integer timeout;
        reg recovered;

        begin

            @(negedge clk);

            result_00_ready = {TILE_COUNT{1'b1}};
            result_10_ready = {TILE_COUNT{1'b1}};
            result_01_ready = {TILE_COUNT{1'b1}};
            result_11_ready = {TILE_COUNT{1'b1}};

            a_east_ready = {GRID_WIDTH{1'b1}};
            b_south_ready = {GRID_WIDTH{1'b1}};

            timeout = 0;
            recovered = 1'b0;

            while (timeout < 60000 && !recovered) begin

                @(posedge clk);
                #1;

                recovered =
                    (result_00_valid == {TILE_COUNT{1'b0}}) &&
                    (result_10_valid == {TILE_COUNT{1'b0}}) &&
                    (result_01_valid == {TILE_COUNT{1'b0}}) &&
                    (result_11_valid == {TILE_COUNT{1'b0}}) &&
                    (a_east_valid == {GRID_WIDTH{1'b0}}) &&
                    (b_south_valid == {GRID_WIDTH{1'b0}}) &&
                    (a_west_ready == {GRID_WIDTH{1'b1}}) &&
                    (b_north_ready == {GRID_WIDTH{1'b1}});

                timeout = timeout + 1;

            end

            if (!recovered)
                $fatal(1, "TIMEOUT: Cluster Grid did not recover");

            // Confirm that the empty state remains stable.
            @(posedge clk);
            #1;

            if (result_00_valid != {TILE_COUNT{1'b0}} ||
                result_10_valid != {TILE_COUNT{1'b0}} ||
                result_01_valid != {TILE_COUNT{1'b0}} ||
                result_11_valid != {TILE_COUNT{1'b0}} ||
                a_east_valid != {GRID_WIDTH{1'b0}} ||
                b_south_valid != {GRID_WIDTH{1'b0}})
                $fatal(1, "Cluster Grid recovery was not stable");

            $display("PASS: All four clusters recovered");
            $display("PASS: All external input channels available");

        end
    endtask

    // =====================================================
    // ONE COMPLETE TRANSACTION
    // =====================================================

    task automatic run_transaction;
        input integer tx;

        begin

            $display("");
            $display("========================================");
            $display("START GRID TRANSACTION %0d", tx + 1);
            $display("========================================");

            prepare_transaction(tx);

            @(negedge clk);

            // Hold all outputs to exercise backpressure.
            result_00_ready = {TILE_COUNT{1'b0}};
            result_10_ready = {TILE_COUNT{1'b0}};
            result_01_ready = {TILE_COUNT{1'b0}};
            result_11_ready = {TILE_COUNT{1'b0}};

            a_east_ready = {GRID_WIDTH{1'b0}};
            b_south_ready = {GRID_WIDTH{1'b0}};

            send_inputs();

            wait_for_outputs();

            check_all_results();

            check_a_propagation();
            check_b_propagation();

            check_backpressure();

            wait_for_recovery();

            $display("PASS: GRID TRANSACTION %0d COMPLETED", tx + 1);
            $display("========================================");

        end
    endtask

    // =====================================================
    // MAIN TEST SEQUENCE
    // =====================================================

    initial begin

        rst_n = 1'b0;

        a_west_valid = {GRID_WIDTH{1'b0}};
        a_west_data  = {GRID_DATA_WIDTH{1'b0}};

        b_north_valid = {GRID_WIDTH{1'b0}};
        b_north_data  = {GRID_DATA_WIDTH{1'b0}};

        a_east_ready = {GRID_WIDTH{1'b0}};
        b_south_ready = {GRID_WIDTH{1'b0}};

        result_00_ready = {TILE_COUNT{1'b0}};
        result_10_ready = {TILE_COUNT{1'b0}};
        result_01_ready = {TILE_COUNT{1'b0}};
        result_11_ready = {TILE_COUNT{1'b0}};

        transaction_count = 0;

        // Initial reset.
        repeat (5) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        $display("");
        $display("========================================");
        $display("AINeuronX N200 CLUSTER GRID 2x2");
        $display("ARRAY SIZE: 32x32 PER CLUSTER");
        $display("TOTAL CLUSTERS: 4");
        $display("TOTAL TILES: 4096");
        $display("VECTOR LANES: 4");
        $display("========================================");

        // Eight consecutive transactions without reset.
        for (transaction_count = 0;
             transaction_count < 8;
             transaction_count = transaction_count + 1) begin

            run_transaction(transaction_count);

        end

        $display("");
        $display("========================================");
        $display("ALL TESTS PASSED");
        $display("TRANSACTIONS: 8");
        $display("VERIFIED RESULTS: 32768");
        $display("CLUSTERS: 4");
        $display("TILES PER CLUSTER: 1024");
        $display("========================================");

        $finish;

    end

    // =====================================================
    // GLOBAL WATCHDOG
    // =====================================================

    initial begin

        #100000000;

        $fatal(1, "GLOBAL WATCHDOG TIMEOUT");

    end

endmodule

    // =====================================================
    

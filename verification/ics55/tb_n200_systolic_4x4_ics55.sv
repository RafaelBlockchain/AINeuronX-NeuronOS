
`timescale 1ns/1ps

module tb_n200_systolic_4x4_ics55;

    localparam int DATA_WIDTH   = 16;
    localparam int VECTOR_LANES = 4;
    localparam int VECTOR_WIDTH = DATA_WIDTH * VECTOR_LANES;

    logic clk;
    logic rst_n;

    logic [3:0] a_west_valid;
    logic [3:0] a_west_ready;
    logic [4*VECTOR_WIDTH-1:0] a_west_data;

    logic [3:0] b_north_valid;
    logic [3:0] b_north_ready;
    logic [4*VECTOR_WIDTH-1:0] b_north_data;

    logic [3:0] a_east_valid;
    logic [3:0] a_east_ready;
    logic [4*VECTOR_WIDTH-1:0] a_east_data;

    logic [3:0] b_south_valid;
    logic [3:0] b_south_ready;
    logic [4*VECTOR_WIDTH-1:0] b_south_data;

    logic [15:0] result_valid;
    logic [15:0] result_ready;
    logic [16*VECTOR_WIDTH-1:0] result_data;

    logic [VECTOR_WIDTH-1:0] a_vectors [0:3];
    logic [VECTOR_WIDTH-1:0] b_vectors [0:3];
    logic [VECTOR_WIDTH-1:0] expected [0:15];

    logic [4*VECTOR_WIDTH-1:0] held_a_east;
    logic [4*VECTOR_WIDTH-1:0] held_b_south;
    logic [16*VECTOR_WIDTH-1:0] held_results;

    logic [3:0] accepted_a;
    logic [3:0] accepted_b;

    integer tests_passed;
    integer timeout_count;

    // =====================================================
    // DUT
    // =====================================================

    AINeuronX_N200_SYSTOLIC_4X4 #(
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

    // =====================================================
    // CLOCK
    // =====================================================

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // =====================================================
    // REFERENCE MODEL
    // Suma modular lane-wise de 16 bits.
    // =====================================================

    function automatic [VECTOR_WIDTH-1:0] reference_add(
        input logic [VECTOR_WIDTH-1:0] a,
        input logic [VECTOR_WIDTH-1:0] b
    );
        logic [VECTOR_WIDTH-1:0] value;
        begin
            value = '0;

            for (int lane = 0; lane < VECTOR_LANES; lane++) begin
                value[lane*DATA_WIDTH +: DATA_WIDTH] =
                    a[lane*DATA_WIDTH +: DATA_WIDTH] +
                    b[lane*DATA_WIDTH +: DATA_WIDTH];
            end

            reference_add = value;
        end
    endfunction

    // =====================================================
    // PREPARE EXPECTED RESULTS
    // result index = y * 4 + x
    // A comes from row y.
    // B comes from column x.
    // =====================================================

    task automatic calculate_expected;
        begin
            for (int y = 0; y < 4; y++) begin
                for (int x = 0; x < 4; x++) begin
                    expected[y*4+x] =
                        reference_add(a_vectors[y], b_vectors[x]);
                end
            end
        end
    endtask

    // =====================================================
    // DRIVE ALL INPUT CHANNELS
    // Each channel is accepted independently.
    // =====================================================

    task automatic send_inputs;
        begin
            @(negedge clk);

            a_west_valid = 4'b1111;
            b_north_valid = 4'b1111;

            while ((a_west_valid != 4'b0000) ||
                   (b_north_valid != 4'b0000)) begin

                @(posedge clk);

                accepted_a = a_west_valid & a_west_ready;
                accepted_b = b_north_valid & b_north_ready;

                @(negedge clk);

                a_west_valid = a_west_valid & ~accepted_a;
                b_north_valid = b_north_valid & ~accepted_b;
            end

            $display("PASS: All input channels accepted");
        end
    endtask

    // =====================================================
    // CHECK ALL 16 LOCAL RESULTS
    // =====================================================

    task automatic check_local_results;
        begin
            for (int index = 0; index < 16; index++) begin
                if (result_data[index*VECTOR_WIDTH +: VECTOR_WIDTH]
                    !== expected[index]) begin

                    $display(
                        "FAIL: Tile index %0d expected=%h actual=%h",
                        index,
                        expected[index],
                        result_data[index*VECTOR_WIDTH +: VECTOR_WIDTH]
                    );

                    $fatal(1, "Local result mismatch");
                end
            end

            $display("PASS: All 16 local tile results");
        end
    endtask

    // =====================================================
    // CHECK EAST A OUTPUTS
    // The last tile in each row forwards the row A value.
    // =====================================================

    task automatic check_a_east;
        begin
            for (int row = 0; row < 4; row++) begin
                if (a_east_data[row*VECTOR_WIDTH +: VECTOR_WIDTH]
                    !== a_vectors[row]) begin

                    $display("FAIL: A east row %0d", row);
                    $fatal(1, "A propagation mismatch");
                end
            end

            $display("PASS: A propagation across four rows");
        end
    endtask

    // =====================================================
    // CHECK SOUTH B OUTPUTS
    // The last tile in each column forwards the column B value.
    // =====================================================

    task automatic check_b_south;
        begin
            for (int col = 0; col < 4; col++) begin
                if (b_south_data[col*VECTOR_WIDTH +: VECTOR_WIDTH]
                    !== b_vectors[col]) begin

                    $display("FAIL: B south column %0d", col);
                    $fatal(1, "B propagation mismatch");
                end
            end

            $display("PASS: B propagation across four columns");
        end
    endtask

    // =====================================================
    // WAIT FOR ALL RESULTS AND BORDER OUTPUTS
    // =====================================================

    task automatic wait_for_outputs;
        begin
            timeout_count = 0;

            while ((result_valid !== 16'hFFFF) ||
                   (a_east_valid !== 4'hF) ||
                   (b_south_valid !== 4'hF)) begin

                @(posedge clk);
                timeout_count = timeout_count + 1;

                if (timeout_count >= 1000)
                    $fatal(1, "Timeout waiting for 4x4 outputs");
            end

            $display("PASS: All 16 results and border outputs valid");
        end
    endtask

    // =====================================================
    // BACKPRESSURE RETENTION TEST
    // All external receivers remain blocked.
    // =====================================================

    task automatic check_backpressure;
        begin
            held_a_east = a_east_data;
            held_b_south = b_south_data;
            held_results = result_data;

            repeat (3) begin
                @(posedge clk);
                #1;

                if (result_valid !== 16'hFFFF)
                    $fatal(1, "FAIL: Result valid lost under backpressure");

                if (a_east_valid !== 4'hF)
                    $fatal(1, "FAIL: A valid lost under backpressure");

                if (b_south_valid !== 4'hF)
                    $fatal(1, "FAIL: B valid lost under backpressure");

                if (result_data !== held_results)
                    $fatal(1, "FAIL: Result data changed under backpressure");

                if (a_east_data !== held_a_east)
                    $fatal(1, "FAIL: A east data changed under backpressure");

                if (b_south_data !== held_b_south)
                    $fatal(1, "FAIL: B south data changed under backpressure");
            end

            $display("PASS: Result and border retention under backpressure");
        end
    endtask

    // =====================================================
    // RELEASE ALL OUTPUTS AND WAIT FOR COMPLETION
    // =====================================================

    task automatic release_outputs;
        begin
            @(negedge clk);

            result_ready = 16'hFFFF;
            a_east_ready = 4'hF;
            b_south_ready = 4'hF;

            timeout_count = 0;

            while ((result_valid !== 16'h0000) ||
                   (a_east_valid !== 4'h0) ||
                   (b_south_valid !== 4'h0)) begin

                @(posedge clk);
                timeout_count = timeout_count + 1;

                if (timeout_count >= 1000)
                    $fatal(1, "Timeout releasing outputs");
            end

            @(negedge clk);

            result_ready = 16'h0000;
            a_east_ready = 4'h0;
            b_south_ready = 4'h0;
        end
    endtask

    // =====================================================
    // ONE COMPLETE TRANSACTION
    // =====================================================

    task automatic run_transaction(input integer transaction_id);
        begin
            calculate_expected();

            send_inputs();
            wait_for_outputs();

            check_local_results();
            check_a_east();
            check_b_south();
            check_backpressure();

            release_outputs();

            // Allow tile buffers to complete their release.
            repeat (2) @(posedge clk);

            if (a_west_ready !== 4'hF)
                $fatal(1, "FAIL: A input channels did not recover");

            if (b_north_ready !== 4'hF)
                $fatal(1, "FAIL: B input channels did not recover");

            tests_passed = tests_passed + 1;

            $display("PASS: Transaction %0d completed", transaction_id);
        end
    endtask

    // =====================================================
    // MAIN TEST SEQUENCE
    // =====================================================

    initial begin
        rst_n = 1'b0;

        a_west_valid = 4'h0;
        a_west_data = '0;

        b_north_valid = 4'h0;
        b_north_data = '0;

        a_east_ready = 4'h0;
        b_south_ready = 4'h0;
        result_ready = 16'h0000;

        tests_passed = 0;
        timeout_count = 0;

        $display("========================================");
        $display(" N200 SYSTOLIC 4X4 ICS55 VERIFICATION");
        $display("========================================");

        repeat (4) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        repeat (2) @(posedge clk);

        // -------------------------------------------------
        // TRANSACTION 1
        // -------------------------------------------------

        a_vectors[0] = 64'h0004_0003_0002_0001;
        a_vectors[1] = 64'h0008_0007_0006_0005;
        a_vectors[2] = 64'h000C_000B_000A_0009;
        a_vectors[3] = 64'h0010_000F_000E_000D;

        b_vectors[0] = 64'h0028_001E_0014_000A;
        b_vectors[1] = 64'h0064_0050_003C_0032;
        b_vectors[2] = 64'h00C8_00B4_00A0_008C;
        b_vectors[3] = 64'h0190_017C_0168_0154;

        for (int i = 0; i < 4; i++) begin
            a_west_data[i*VECTOR_WIDTH +: VECTOR_WIDTH] = a_vectors[i];
            b_north_data[i*VECTOR_WIDTH +: VECTOR_WIDTH] = b_vectors[i];
        end

        run_transaction(1);

        // -------------------------------------------------
        // TRANSACTION 2
        // -------------------------------------------------

        a_vectors[0] = 64'h0010_0020_0030_0040;
        a_vectors[1] = 64'h0050_0060_0070_0080;
        a_vectors[2] = 64'h0090_00A0_00B0_00C0;
        a_vectors[3] = 64'h00D0_00E0_00F0_0100;

        b_vectors[0] = 64'h0001_0002_0003_0004;
        b_vectors[1] = 64'h0100_0200_0300_0400;
        b_vectors[2] = 64'h0010_0020_0030_0040;
        b_vectors[3] = 64'h1000_2000_3000_4000;

        for (int i = 0; i < 4; i++) begin
            a_west_data[i*VECTOR_WIDTH +: VECTOR_WIDTH] = a_vectors[i];
            b_north_data[i*VECTOR_WIDTH +: VECTOR_WIDTH] = b_vectors[i];
        end

        run_transaction(2);

        $display("----------------------------------------");
        $display("ALL 4X4 TESTS PASSED: %0d", tests_passed);
        $display("----------------------------------------");

        $finish;
    end

    // =====================================================
    // GLOBAL WATCHDOG
    // =====================================================

    initial begin
        #100000;
        $fatal(1, "GLOBAL TESTBENCH WATCHDOG TIMEOUT");
    end

endmodule

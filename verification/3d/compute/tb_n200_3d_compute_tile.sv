
`timescale 1ns/1ps

module tb_n200_3d_compute_tile;

    localparam int DATA_WIDTH = 16;
    localparam int ACC_WIDTH  = 32;
    localparam int LANES      = 4;

    localparam int ROWS  = 8;
    localparam int COLS  = 8;
    localparam int K_DIM = 8;

    localparam int EXPECTED_TESTS = 76;

    logic clk;
    logic rst_n;

    // Vector interface
    logic vector_start;
    logic [1:0] vector_opcode;
    logic vector_clear_acc;

    logic [LANES*DATA_WIDTH-1:0] vector_a;
    logic [LANES*DATA_WIDTH-1:0] vector_b;

    logic [LANES*ACC_WIDTH-1:0] vector_result;
    logic vector_busy;
    logic vector_done;

    // Tensor interface
    logic tensor_load;
    logic tensor_start;

    logic [ROWS*K_DIM*DATA_WIDTH-1:0] matrix_a;
    logic [K_DIM*COLS*DATA_WIDTH-1:0] matrix_b;

    logic [ROWS*COLS*ACC_WIDTH-1:0] tensor_accumulators;
    logic [ROWS*COLS-1:0] tensor_valid;

    logic tensor_busy;
    logic tensor_done;

    integer tests_passed;
    integer tests_failed;
    integer timeout;

    integer r;
    integer c;
    integer k;

    logic signed [ACC_WIDTH-1:0] actual_vector;
    logic signed [ACC_WIDTH-1:0] actual_tensor;

    // ------------------------------------------------
    // DEVICE UNDER TEST
    // ------------------------------------------------

    AINeuronX_N200_3D_COMPUTE_TILE #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH),
        .VECTOR_LANES(LANES),
        .ROWS(ROWS),
        .COLS(COLS),
        .K_DIM(K_DIM),
        .TILE_X(0),
        .TILE_Y(0),
        .TILE_Z(0)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),

        .vector_start(vector_start),
        .vector_opcode(vector_opcode),
        .vector_clear_acc(vector_clear_acc),
        .vector_a(vector_a),
        .vector_b(vector_b),
        .vector_result(vector_result),
        .vector_busy(vector_busy),
        .vector_done(vector_done),

        .tensor_load(tensor_load),
        .tensor_start(tensor_start),
        .matrix_a(matrix_a),
        .matrix_b(matrix_b),
        .tensor_accumulators(tensor_accumulators),
        .tensor_valid(tensor_valid),
        .tensor_busy(tensor_busy),
        .tensor_done(tensor_done)
    );

    // ------------------------------------------------
    // CLOCK
    // ------------------------------------------------

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // ------------------------------------------------
    // VECTOR RESULT CHECK
    // ------------------------------------------------

    task automatic check_vector_lane(
        input integer lane,
        input integer expected,
        input [8*16-1:0] test_name
    );
        begin
            actual_vector =
                $signed(
                    vector_result[lane*ACC_WIDTH +: ACC_WIDTH]
                );

            if (actual_vector !== expected) begin
                tests_failed = tests_failed + 1;

                $display(
                    "FAIL: %0s lane %0d expected %0d got %0d",
                    test_name,
                    lane,
                    expected,
                    actual_vector
                );
            end
            else begin
                tests_passed = tests_passed + 1;

                $display(
                    "PASS: %0s lane %0d = %0d",
                    test_name,
                    lane,
                    actual_vector
                );
            end
        end
    endtask

    // ------------------------------------------------
    // VECTOR EXECUTION
    // ------------------------------------------------

    task automatic run_vector(
        input logic [1:0] opcode,
        input [8*16-1:0] test_name
    );
        integer wait_cycles;

        begin
            @(negedge clk);

            vector_opcode = opcode;
            vector_start = 1'b1;

            @(negedge clk);

            vector_start = 1'b0;

            wait_cycles = 0;

            while (
                vector_done !== 1'b1 &&
                wait_cycles < 30
            ) begin
                @(posedge clk);
                wait_cycles = wait_cycles + 1;
            end

            if (vector_done !== 1'b1) begin
                $fatal(
                    1,
                    "TIMEOUT: Vector operation %0s",
                    test_name
                );
            end

            @(negedge clk);

            $display(
                "Completed vector operation: %0s",
                test_name
            );
        end
    endtask

    // ------------------------------------------------
    // TENSOR RESULT CHECK
    // ------------------------------------------------

    task automatic check_tensor(
        input integer row,
        input integer col,
        input integer expected
    );
        integer index;

        begin
            index = row*COLS + col;

            actual_tensor =
                $signed(
                    tensor_accumulators[
                        index*ACC_WIDTH +: ACC_WIDTH
                    ]
                );

            if (actual_tensor !== expected) begin
                tests_failed = tests_failed + 1;

                $display(
                    "FAIL: Tensor [%0d][%0d] expected %0d got %0d",
                    row,
                    col,
                    expected,
                    actual_tensor
                );
            end
            else begin
                tests_passed = tests_passed + 1;

                $display(
                    "PASS: Tensor [%0d][%0d] = %0d",
                    row,
                    col,
                    actual_tensor
                );
            end
        end
    endtask

    // ------------------------------------------------
    // MAIN VERIFICATION
    // ------------------------------------------------

    initial begin : MAIN_TEST

        tests_passed = 0;
        tests_failed = 0;

        rst_n = 1'b0;

        vector_start = 1'b0;
        vector_opcode = 2'b00;
        vector_clear_acc = 1'b0;

        vector_a = '0;
        vector_b = '0;

        tensor_load = 1'b0;
        tensor_start = 1'b0;

        matrix_a = '0;
        matrix_b = '0;

        $display("");
        $display("================================================");
        $display("N200 3D COMPUTE TILE 8X8 VERIFICATION");
        $display("================================================");

        // --------------------------------------------
        // RESET
        // --------------------------------------------

        repeat (5) @(negedge clk);

        rst_n = 1'b1;

        repeat (2) @(negedge clk);

        // --------------------------------------------
        // VECTOR OPERANDS
        // --------------------------------------------

        vector_a[0*DATA_WIDTH +: DATA_WIDTH] = 16'sd10;
        vector_a[1*DATA_WIDTH +: DATA_WIDTH] = -16'sd3;
        vector_a[2*DATA_WIDTH +: DATA_WIDTH] = 16'sd100;
        vector_a[3*DATA_WIDTH +: DATA_WIDTH] = 16'sd7;

        vector_b[0*DATA_WIDTH +: DATA_WIDTH] = 16'sd5;
        vector_b[1*DATA_WIDTH +: DATA_WIDTH] = 16'sd8;
        vector_b[2*DATA_WIDTH +: DATA_WIDTH] = -16'sd20;
        vector_b[3*DATA_WIDTH +: DATA_WIDTH] = 16'sd9;

        // --------------------------------------------
        // TEST 1: VECTOR ADD
        // --------------------------------------------

        $display("");
        $display("TEST 1: VECTOR ADD");

        run_vector(2'b00, "ADD");

        check_vector_lane(0, 15, "ADD");
        check_vector_lane(1, 5, "ADD");
        check_vector_lane(2, 80, "ADD");
        check_vector_lane(3, 16, "ADD");

        // --------------------------------------------
        // TEST 2: VECTOR MUL
        // --------------------------------------------

        $display("");
        $display("TEST 2: VECTOR MUL");

        run_vector(2'b01, "MUL");

        check_vector_lane(0, 50, "MUL");
        check_vector_lane(1, -24, "MUL");
        check_vector_lane(2, -2000, "MUL");
        check_vector_lane(3, 63, "MUL");

        // --------------------------------------------
        // TEST 3: VECTOR MAC
        // --------------------------------------------

        $display("");
        $display("TEST 3: VECTOR MAC");

        @(negedge clk);
        vector_clear_acc = 1'b1;

        @(negedge clk);
        vector_clear_acc = 1'b0;

        run_vector(2'b10, "MAC");

        check_vector_lane(0, 50, "MAC");
        check_vector_lane(1, -24, "MAC");
        check_vector_lane(2, -2000, "MAC");
        check_vector_lane(3, 63, "MAC");

        // --------------------------------------------
        // TEST 4: LOAD 8X8 MATRICES
        //
        // A[r][k] = r*8+k+1
        //
        // B = Identity matrix
        //
        // Expected result:
        // C = A x B = A
        // --------------------------------------------

        $display("");
        $display("TEST 4: LOAD TENSOR MATRICES 8X8");

        for (r = 0; r < ROWS; r = r + 1) begin
            for (k = 0; k < K_DIM; k = k + 1) begin

                matrix_a[
                    (r*K_DIM+k)*DATA_WIDTH +: DATA_WIDTH
                ] = r*K_DIM+k+1;

            end
        end

        for (k = 0; k < K_DIM; k = k + 1) begin
            for (c = 0; c < COLS; c = c + 1) begin

                if (k == c) begin
                    matrix_b[
                        (k*COLS+c)*DATA_WIDTH +: DATA_WIDTH
                    ] = 16'sd1;
                end
                else begin
                    matrix_b[
                        (k*COLS+c)*DATA_WIDTH +: DATA_WIDTH
                    ] = 16'sd0;
                end

            end
        end

        @(negedge clk);
        tensor_load = 1'b1;

        @(negedge clk);
        tensor_load = 1'b0;

        // --------------------------------------------
        // TEST 5: TENSOR EXECUTION
        // --------------------------------------------

        $display("");
        $display("TEST 5: TENSOR COMPUTATION 8X8");

        tensor_start = 1'b1;

        @(negedge clk);
        tensor_start = 1'b0;

        timeout = 0;

        while (
            tensor_done !== 1'b1 &&
            timeout < 200
        ) begin
            @(posedge clk);
            timeout = timeout + 1;
        end

        if (tensor_done !== 1'b1) begin
            $fatal(1, "TENSOR EXECUTION TIMEOUT");
        end

        @(negedge clk);

        // --------------------------------------------
        // TEST 6: VERIFY ALL 64 RESULTS
        // --------------------------------------------

        $display("");
        $display("TEST 6: VERIFY ALL 64 TENSOR RESULTS");

        for (r = 0; r < ROWS; r = r + 1) begin
            for (c = 0; c < COLS; c = c + 1) begin

                check_tensor(
                    r,
                    c,
                    r*K_DIM+c+1
                );

            end
        end

        // --------------------------------------------
        // FINAL REPORT
        // --------------------------------------------

        $display("");
        $display("================================================");
        $display("COMPUTE TILE VERIFICATION SUMMARY");
        $display("================================================");

        $display("Passed: %0d", tests_passed);
        $display("Failed: %0d", tests_failed);
        $display("Expected: %0d", EXPECTED_TESTS);

        if (
            tests_failed == 0 &&
            tests_passed == EXPECTED_TESTS
        ) begin

            $display("");
            $display("RESULT: PASS");
            $display("N200 3D COMPUTE TILE VERIFIED");

            $display("================================================");

            $finish;

        end
        else begin

            $display("");
            $display("RESULT: FAIL");

            $fatal(
                1,
                "Compute Tile verification failed"
            );

        end

    end

    // ------------------------------------------------
    // GLOBAL WATCHDOG
    // ------------------------------------------------

    initial begin
        #1000000;

        $fatal(
            1,
            "GLOBAL WATCHDOG: Compute Tile timeout"
        );
    end

endmodule

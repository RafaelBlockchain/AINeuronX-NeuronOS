
`timescale 1ns/1ps

module tb_n200_tile_ics55;

    logic clk = 0;
    logic rst_n = 0;

    logic a_in_valid = 0;
    logic [63:0] a_in_data = 0;
    logic a_in_ready;
    logic a_out_valid;
    logic [63:0] a_out_data;
    logic a_out_ready = 0;

    logic b_in_valid = 0;
    logic [63:0] b_in_data = 0;
    logic b_in_ready;
    logic b_out_valid;
    logic [63:0] b_out_data;
    logic b_out_ready = 0;

    logic result_valid;
    logic [63:0] result_data;
    logic result_ready = 0;

    logic tile_busy;

    int tests_passed = 0;

    always #5 clk = ~clk;

    AINeuronX_TILE_XY #(
        .DATA_WIDTH(16),
        .VECTOR_LANES(4),
        .X_ID(0),
        .Y_ID(0)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),

        .a_in_valid(a_in_valid),
        .a_in_data(a_in_data),
        .a_in_ready(a_in_ready),
        .a_out_valid(a_out_valid),
        .a_out_data(a_out_data),
        .a_out_ready(a_out_ready),

        .b_in_valid(b_in_valid),
        .b_in_data(b_in_data),
        .b_in_ready(b_in_ready),
        .b_out_valid(b_out_valid),
        .b_out_data(b_out_data),
        .b_out_ready(b_out_ready),

        .result_valid(result_valid),
        .result_data(result_data),
        .result_ready(result_ready),

        .tile_busy(tile_busy)
    );

    // --------------------------------------------------
    // ENVIO DEL FLUJO A
    // --------------------------------------------------
    task automatic send_a(input logic [63:0] data);
        begin
            @(negedge clk);

            while (a_in_ready !== 1'b1)
                @(negedge clk);

            a_in_data = data;
            a_in_valid = 1'b1;

            @(posedge clk);

            @(negedge clk);
            a_in_valid = 1'b0;
        end
    endtask

    // --------------------------------------------------
    // ENVIO DEL FLUJO B
    // --------------------------------------------------
    task automatic send_b(input logic [63:0] data);
        begin
            @(negedge clk);

            while (b_in_ready !== 1'b1)
                @(negedge clk);

            b_in_data = data;
            b_in_valid = 1'b1;

            @(posedge clk);

            @(negedge clk);
            b_in_valid = 1'b0;
        end
    endtask

    // --------------------------------------------------
    // VERIFICACION DEL REENVIO A
    // --------------------------------------------------
    task automatic forward_a(input logic [63:0] expected);
        begin
            wait(a_out_valid === 1'b1);

            if (a_out_data !== expected)
                $fatal(1,
                    "TILE ERROR: A forwarding mismatch. Got %h expected %h",
                    a_out_data, expected);

            repeat (2) begin
                @(posedge clk);
                #1;

                if (a_out_valid !== 1'b1 ||
                    a_out_data !== expected)
                    $fatal(1,
                        "TILE ERROR: A changed under backpressure");
            end

            @(negedge clk);
            a_out_ready = 1'b1;

            @(posedge clk);

            @(negedge clk);
            a_out_ready = 1'b0;

            tests_passed++;

            $display("PASS: A forwarding and retention");
        end
    endtask

    // --------------------------------------------------
    // VERIFICACION DEL REENVIO B
    // --------------------------------------------------
    task automatic forward_b(input logic [63:0] expected);
        begin
            wait(b_out_valid === 1'b1);

            if (b_out_data !== expected)
                $fatal(1,
                    "TILE ERROR: B forwarding mismatch. Got %h expected %h",
                    b_out_data, expected);

            repeat (2) begin
                @(posedge clk);
                #1;

                if (b_out_valid !== 1'b1 ||
                    b_out_data !== expected)
                    $fatal(1,
                        "TILE ERROR: B changed under backpressure");
            end

            @(negedge clk);
            b_out_ready = 1'b1;

            @(posedge clk);

            @(negedge clk);
            b_out_ready = 1'b0;

            tests_passed++;

            $display("PASS: B forwarding and retention");
        end
    endtask

    // --------------------------------------------------
    // VERIFICACION DEL RESULTADO LOCAL Y TILE_BUSY
    // --------------------------------------------------
    task automatic check_result(input logic [63:0] expected);
        logic [63:0] held_result;

        begin
            wait(result_valid === 1'b1);

            if (result_data !== expected)
                $fatal(1,
                    "TILE ERROR: result %h expected %h",
                    result_data, expected);

            held_result = result_data;

            if (tile_busy !== 1'b1)
                $fatal(1,
                    "TILE ERROR: busy dropped while result pending");

            repeat (3) begin
                @(posedge clk);
                #1;

                if (result_valid !== 1'b1 ||
                    result_data !== held_result)
                    $fatal(1,
                        "TILE ERROR: result not retained");

                if (tile_busy !== 1'b1)
                    $fatal(1,
                        "TILE ERROR: busy dropped under result backpressure");
            end

            tests_passed++;

            $display("PASS: local result and backpressure");

            @(negedge clk);
            result_ready = 1'b1;

            @(posedge clk);

            @(negedge clk);
            result_ready = 1'b0;

            // Esperar la liberacion de los buffers A y B.
            repeat (3) @(posedge clk);
            #1;

            if (tile_busy !== 1'b0)
                $fatal(1,
                    "TILE ERROR: busy not cleared after transaction");

            tests_passed++;

            $display("PASS: tile_busy cleared after transaction");
        end
    endtask

    // --------------------------------------------------
    // SECUENCIA PRINCIPAL
    // --------------------------------------------------
    initial begin

        $display("==================================");
        $display(" N200 TILE ICS55 VERIFICATION");
        $display(" TILE BUSY OBSERVABILITY");
        $display("==================================");

        // RESET
        repeat (3) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        #1;

        if (tile_busy !== 1'b0)
            $fatal(1,
                "TILE ERROR: busy must be zero after reset");

        tests_passed++;

        $display("PASS: tile_busy zero after reset");

        // ==============================================
        // TEST 1
        // A se recibe y se reenvia antes de que llegue B.
        // ==============================================

        send_a(64'h8000_0064_000A_FFFF);

        if (tile_busy !== 1'b1)
            $fatal(1,
                "TILE ERROR: busy not asserted after A acceptance");

        tests_passed++;

        $display("PASS: tile_busy asserted after A acceptance");

        forward_a(64'h8000_0064_000A_FFFF);

        send_b(64'h8000_00C8_0014_0001);

        if (tile_busy !== 1'b1)
            $fatal(1,
                "TILE ERROR: busy not asserted after B acceptance");

        tests_passed++;

        $display("PASS: tile_busy asserted after B acceptance");

        forward_b(64'h8000_00C8_0014_0001);

        // Suma modular de cuatro lanes:
        //
        // FFFF + 0001 = 0000
        // 000A + 0014 = 001E
        // 0064 + 00C8 = 012C
        // 8000 + 8000 = 0000

        check_result(64'h0000_012C_001E_0000);

        // ==============================================
        // TEST 2
        // Segunda transaccion independiente.
        // ==============================================

        send_a(64'h0190_012C_00C8_0064);

        if (tile_busy !== 1'b1)
            $fatal(1,
                "TILE ERROR: busy not asserted in transaction 2 after A");

        tests_passed++;

        $display("PASS: tile_busy asserted in transaction 2");

        forward_a(64'h0190_012C_00C8_0064);

        send_b(64'h0028_001E_0014_000A);

        if (tile_busy !== 1'b1)
            $fatal(1,
                "TILE ERROR: busy not asserted in transaction 2 after B");

        forward_b(64'h0028_001E_0014_000A);

        // Resultado esperado:
        //
        // 0190 + 0028 = 01B8
        // 012C + 001E = 014A
        // 00C8 + 0014 = 00DC
        // 0064 + 000A = 006E

        check_result(64'h01B8_014A_00DC_006E);

        // ==============================================
        // RESULTADO FINAL
        // ==============================================

        $display("----------------------------------");
        $display("ALL TILE TESTS PASSED: %0d",
                 tests_passed);
        $display("N200 TILE BUSY: PASS");
        $display("----------------------------------");

        $finish;
    end

    // --------------------------------------------------
    // WATCHDOG
    // --------------------------------------------------
    initial begin
        #3000;
        $fatal(1, "TILE TIMEOUT");
    end

endmodule

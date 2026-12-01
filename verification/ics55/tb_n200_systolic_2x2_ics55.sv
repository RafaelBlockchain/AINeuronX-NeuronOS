
`timescale 1ns/1ps

module tb_n200_systolic_2x2_ics55;

    logic clk = 0;
    logic rst_n = 0;

    // Entradas A: dos filas
    logic [1:0] a_west_valid = 0;
    logic [1:0] a_west_ready;
    logic [127:0] a_west_data = 0;

    // Entradas B: dos columnas
    logic [1:0] b_north_valid = 0;
    logic [1:0] b_north_ready;
    logic [127:0] b_north_data = 0;

    // Salidas A: este
    logic [1:0] a_east_valid;
    logic [1:0] a_east_ready = 0;
    logic [127:0] a_east_data;

    // Salidas B: sur
    logic [1:0] b_south_valid;
    logic [1:0] b_south_ready = 0;
    logic [127:0] b_south_data;

    // Resultados de los cuatro tiles
    logic [3:0] result_valid;
    logic [3:0] result_ready = 0;
    logic [255:0] result_data;

    int tests_passed = 0;

    always #5 clk = ~clk;

    // =====================================================
    // DUT
    // =====================================================

    AINeuronX_N200_SYSTOLIC_2X2 #(
        .DATA_WIDTH(16),
        .VECTOR_LANES(4)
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
    // ENVIO DE A — FILA 0
    // =====================================================

    task automatic send_a0(input logic [63:0] data);
        begin
            @(negedge clk);
            a_west_data[0 +: 64] = data;
            a_west_valid[0] = 1'b1;

            do @(posedge clk);
            while (a_west_ready[0] !== 1'b1);

            @(negedge clk);
            a_west_valid[0] = 1'b0;
        end
    endtask

    // =====================================================
    // ENVIO DE A — FILA 1
    // =====================================================

    task automatic send_a1(input logic [63:0] data);
        begin
            @(negedge clk);
            a_west_data[64 +: 64] = data;
            a_west_valid[1] = 1'b1;

            do @(posedge clk);
            while (a_west_ready[1] !== 1'b1);

            @(negedge clk);
            a_west_valid[1] = 1'b0;
        end
    endtask

    // =====================================================
    // ENVIO DE B — COLUMNA 0
    // =====================================================

    task automatic send_b0(input logic [63:0] data);
        begin
            @(negedge clk);
            b_north_data[0 +: 64] = data;
            b_north_valid[0] = 1'b1;

            do @(posedge clk);
            while (b_north_ready[0] !== 1'b1);

            @(negedge clk);
            b_north_valid[0] = 1'b0;
        end
    endtask

    // =====================================================
    // ENVIO DE B — COLUMNA 1
    // =====================================================

    task automatic send_b1(input logic [63:0] data);
        begin
            @(negedge clk);
            b_north_data[64 +: 64] = data;
            b_north_valid[1] = 1'b1;

            do @(posedge clk);
            while (b_north_ready[1] !== 1'b1);

            @(negedge clk);
            b_north_valid[1] = 1'b0;
        end
    endtask

    // =====================================================
    // EJECUTAR UNA TRANSACCION COMPLETA
    // =====================================================

    task automatic run_transaction(
        input logic [63:0] a0,
        input logic [63:0] a1,
        input logic [63:0] b0,
        input logic [63:0] b1,

        input logic [63:0] expected_00,
        input logic [63:0] expected_10,
        input logic [63:0] expected_01,
        input logic [63:0] expected_11
    );

        begin

            // Las salidas permanecen bloqueadas
            // para comprobar la retencion de datos.
            a_east_ready  = 2'b00;
            b_south_ready = 2'b00;
            result_ready  = 4'b0000;

            // Enviar los cuatro flujos en paralelo.
            fork
                send_a0(a0);
                send_a1(a1);
                send_b0(b0);
                send_b1(b1);
            join

            // Esperar los cuatro resultados y
            // las cuatro salidas de borde.
            wait (
                result_valid === 4'b1111 &&
                a_east_valid === 2'b11 &&
                b_south_valid === 2'b11
            );

            #1;

            // -------------------------------------------------
            // RESULTADOS LOCALES
            // -------------------------------------------------

            if (result_data[0 +: 64] !== expected_00)
                $fatal(1,
                    "TILE 00 ERROR: got %h expected %h",
                    result_data[0 +: 64], expected_00);

            if (result_data[64 +: 64] !== expected_10)
                $fatal(1,
                    "TILE 10 ERROR: got %h expected %h",
                    result_data[64 +: 64], expected_10);

            if (result_data[128 +: 64] !== expected_01)
                $fatal(1,
                    "TILE 01 ERROR: got %h expected %h",
                    result_data[128 +: 64], expected_01);

            if (result_data[192 +: 64] !== expected_11)
                $fatal(1,
                    "TILE 11 ERROR: got %h expected %h",
                    result_data[192 +: 64], expected_11);

            $display("PASS: Four local tile results");

            // -------------------------------------------------
            // PROPAGACION A HACIA EL ESTE
            // -------------------------------------------------

            if (a_east_data[0 +: 64] !== a0)
                $fatal(1, "A EAST ROW 0 DATA ERROR");

            if (a_east_data[64 +: 64] !== a1)
                $fatal(1, "A EAST ROW 1 DATA ERROR");

            // -------------------------------------------------
            // PROPAGACION B HACIA EL SUR
            // -------------------------------------------------

            if (b_south_data[0 +: 64] !== b0)
                $fatal(1, "B SOUTH COLUMN 0 DATA ERROR");

            if (b_south_data[64 +: 64] !== b1)
                $fatal(1, "B SOUTH COLUMN 1 DATA ERROR");

            $display("PASS: A and B propagation");

            // -------------------------------------------------
            // RETENCION BAJO CONTRAPRESION
            // -------------------------------------------------

            repeat (3) begin
                @(posedge clk);
                #1;

                if (result_valid !== 4'b1111)
                    $fatal(1, "RESULT VALID LOST UNDER BACKPRESSURE");

                if (a_east_valid !== 2'b11)
                    $fatal(1, "A EAST VALID LOST UNDER BACKPRESSURE");

                if (b_south_valid !== 2'b11)
                    $fatal(1, "B SOUTH VALID LOST UNDER BACKPRESSURE");

                if (a_east_data[0 +: 64] !== a0 ||
                    a_east_data[64 +: 64] !== a1)
                    $fatal(1, "A EAST DATA CHANGED");

                if (b_south_data[0 +: 64] !== b0 ||
                    b_south_data[64 +: 64] !== b1)
                    $fatal(1, "B SOUTH DATA CHANGED");
            end

            $display("PASS: Backpressure retention");

            // -------------------------------------------------
            // CONSUMIR TODAS LAS SALIDAS
            // -------------------------------------------------

            @(negedge clk);

            a_east_ready  = 2'b11;
            b_south_ready = 2'b11;
            result_ready  = 4'b1111;

            @(posedge clk);

            @(negedge clk);

            a_east_ready  = 2'b00;
            b_south_ready = 2'b00;
            result_ready  = 4'b0000;

            tests_passed++;

            $display("PASS: Transaction %0d completed",
                     tests_passed);

        end
    endtask

    // =====================================================
    // SECUENCIA PRINCIPAL
    // =====================================================

    initial begin

        $display("========================================");
        $display(" N200 SYSTOLIC 2X2 ICS55 VERIFICATION");
        $display("========================================");

        // Reset inicial
        repeat (3) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        // =================================================
        // TRANSACCION 1
        // =================================================

        // A fila 0
        // A fila 1
        // B columna 0
        // B columna 1

        run_transaction(
            64'h0004_0003_0002_0001,
            64'h0008_0007_0006_0005,
            64'h0028_001E_0014_000A,
            64'h0190_012C_00C8_0064,

            64'h002C_0021_0016_000B,
            64'h0194_012F_00CA_0065,
            64'h0030_0025_001A_000F,
            64'h0198_0133_00CE_0069
        );

        // =================================================
        // TRANSACCION 2
        // =================================================

        run_transaction(
            64'h0010_0020_0030_0040,
            64'h0050_0060_0070_0080,
            64'h0001_0002_0003_0004,
            64'h0100_0200_0300_0400,

            64'h0011_0022_0033_0044,
            64'h0110_0220_0330_0440,
            64'h0051_0062_0073_0084,
            64'h0150_0260_0370_0480
        );

        // =================================================
        // RESULTADO FINAL
        // =================================================

        $display("----------------------------------------");
        $display("ALL 2X2 TESTS PASSED: %0d",
                 tests_passed);
        $display("----------------------------------------");

        $finish;
    end

    // =====================================================
    // WATCHDOG
    // =====================================================

    initial begin
        #10000;
        $fatal(1, "N200 SYSTOLIC 2X2 TIMEOUT");
    end

endmodule

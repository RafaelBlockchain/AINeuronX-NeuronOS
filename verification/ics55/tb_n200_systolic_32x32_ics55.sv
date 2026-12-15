
`timescale 1ns/1ps

module tb_n200_systolic_32x32_ics55;

    localparam integer ARRAY_SIZE   = 32;
    localparam integer DATA_WIDTH   = 16;
    localparam integer VECTOR_LANES = 4;
    localparam integer VECTOR_WIDTH = DATA_WIDTH * VECTOR_LANES;
    localparam integer TILE_COUNT   = ARRAY_SIZE * ARRAY_SIZE;
    localparam integer TOTAL_WIDTH  = TILE_COUNT * VECTOR_WIDTH;

    localparam integer REGION_SIZE  = 8;
    localparam integer REGION_COLS  =
        (ARRAY_SIZE + REGION_SIZE - 1) / REGION_SIZE;
    localparam integer REGION_ROWS  =
        (ARRAY_SIZE + REGION_SIZE - 1) / REGION_SIZE;
    localparam integer REGION_COUNT =
        REGION_COLS * REGION_ROWS;

    reg clk;
    reg rst_n;

    reg  [ARRAY_SIZE-1:0] a_west_valid;
    wire [ARRAY_SIZE-1:0] a_west_ready;
    reg  [ARRAY_SIZE*VECTOR_WIDTH-1:0] a_west_data;

    reg  [ARRAY_SIZE-1:0] b_north_valid;
    wire [ARRAY_SIZE-1:0] b_north_ready;
    reg  [ARRAY_SIZE*VECTOR_WIDTH-1:0] b_north_data;

    wire [ARRAY_SIZE-1:0] a_east_valid;
    reg  [ARRAY_SIZE-1:0] a_east_ready;
    wire [ARRAY_SIZE*VECTOR_WIDTH-1:0] a_east_data;

    wire [ARRAY_SIZE-1:0] b_south_valid;
    reg  [ARRAY_SIZE-1:0] b_south_ready;
    wire [ARRAY_SIZE*VECTOR_WIDTH-1:0] b_south_data;

    wire [TILE_COUNT-1:0] result_valid;
    reg  [TILE_COUNT-1:0] result_ready;
    wire [TOTAL_WIDTH-1:0] result_data;

    // 16 regiones independientes de 8x8 tiles.
    wire [REGION_COUNT-1:0] region_busy;

    reg [VECTOR_WIDTH-1:0] expected_a [0:ARRAY_SIZE-1];
    reg [VECTOR_WIDTH-1:0] expected_b [0:ARRAY_SIZE-1];
    reg [VECTOR_WIDTH-1:0] expected_result [0:TILE_COUNT-1];

    integer transaction_count;

    // =====================================================
    // DUT: MALLA SYSTOLIC 32x32
    // =====================================================

    AINeuronX_N200_SYSTOLIC_NXN #(
        .ARRAY_SIZE(ARRAY_SIZE),
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES),
        .REGION_SIZE(REGION_SIZE)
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
        .result_data(result_data),

        .region_busy(region_busy)
    );

    // =====================================================
    // RELOJ
    // Simulación funcional; no sustituye STA.
    // =====================================================

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // =====================================================
    // REFERENCIA ARITMÉTICA
    // Suma modular de cuatro lanes de 16 bits.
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
    // PREPARACIÓN DE DATOS
    // =====================================================

    task automatic prepare_transaction;
        input integer tx;

        integer row;
        integer col;
        integer k;
        integer tile_idx;

        reg [15:0] va;
        reg [15:0] vb;

        begin
            for (row = 0; row < ARRAY_SIZE; row = row + 1) begin
                expected_a[row] = {VECTOR_WIDTH{1'b0}};

                for (k = 0; k < VECTOR_LANES; k = k + 1) begin
                    if (tx == 0 && k == 0)
                        va = 16'hFFF0 + row;
                    else
                        va = 16'h0100
                           + tx * 16'h1000
                           + row * 16'h0100
                           + k * 16'h0011;

                    expected_a[row][k*DATA_WIDTH +: DATA_WIDTH] = va;
                end
            end

            for (col = 0; col < ARRAY_SIZE; col = col + 1) begin
                expected_b[col] = {VECTOR_WIDTH{1'b0}};

                for (k = 0; k < VECTOR_LANES; k = k + 1) begin
                    if (tx == 0 && k == 0)
                        vb = 16'h0030 + col;
                    else
                        vb = 16'h0020
                           + tx * 16'h0200
                           + col * 16'h0020
                           + k * 16'h0007;

                    expected_b[col][k*DATA_WIDTH +: DATA_WIDTH] = vb;
                end
            end

            for (row = 0; row < ARRAY_SIZE; row = row + 1) begin
                for (col = 0; col < ARRAY_SIZE; col = col + 1) begin
                    tile_idx = row * ARRAY_SIZE + col;

                    expected_result[tile_idx] =
                        reference_add(expected_a[row], expected_b[col]);
                end
            end
        end
    endtask

    // =====================================================
    // ENVÍO DE 32 CANALES A Y 32 CANALES B
    // =====================================================

    task automatic send_inputs;

        integer ch;
        integer timeout;
        integer a_remaining;
        integer b_remaining;

        reg a_done [0:ARRAY_SIZE-1];
        reg b_done [0:ARRAY_SIZE-1];

        reg [ARRAY_SIZE-1:0] a_ready_sample;
        reg [ARRAY_SIZE-1:0] b_ready_sample;

        begin
            a_remaining = ARRAY_SIZE;
            b_remaining = ARRAY_SIZE;
            timeout = 0;

            for (ch = 0; ch < ARRAY_SIZE; ch = ch + 1) begin
                a_done[ch] = 1'b0;
                b_done[ch] = 1'b0;
            end

            @(negedge clk);

            a_west_valid = {ARRAY_SIZE{1'b1}};
            b_north_valid = {ARRAY_SIZE{1'b1}};

            for (ch = 0; ch < ARRAY_SIZE; ch = ch + 1) begin
                a_west_data[ch*VECTOR_WIDTH +: VECTOR_WIDTH] =
                    expected_a[ch];

                b_north_data[ch*VECTOR_WIDTH +: VECTOR_WIDTH] =
                    expected_b[ch];
            end

            while (timeout < 20000 &&
                   (a_remaining > 0 || b_remaining > 0)) begin

                @(posedge clk);

                a_ready_sample = a_west_ready;
                b_ready_sample = b_north_ready;

                #1;

                for (ch = 0; ch < ARRAY_SIZE; ch = ch + 1) begin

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

            if (a_remaining != 0 || b_remaining != 0)
                $fatal(1, "TIMEOUT: input channels were not accepted");

            $display("PASS: All 32 A channels and 32 B channels accepted");
        end
    endtask

    // =====================================================
    // ESPERAR RESULTADOS Y SALIDAS DE BORDE
    // =====================================================

    task automatic wait_for_outputs;

        integer timeout;
        reg outputs_complete;

        begin
            timeout = 0;
            outputs_complete = 1'b0;

            while (timeout < 30000 && !outputs_complete) begin
                @(posedge clk);
                #1;

                outputs_complete =
                    (&result_valid) &&
                    (&a_east_valid) &&
                    (&b_south_valid);

                timeout = timeout + 1;
            end

            if (!outputs_complete)
                $fatal(1, "TIMEOUT: outputs did not become valid");

            $display("PASS: All 1024 results and 64 border outputs valid");
        end
    endtask

    // =====================================================
    // VERIFICAR LOS 1024 RESULTADOS LOCALES
    // =====================================================

    task automatic check_results;

        integer tile;
        reg [VECTOR_WIDTH-1:0] actual;

        begin
            for (tile = 0; tile < TILE_COUNT; tile = tile + 1) begin
                actual =
                    result_data[tile*VECTOR_WIDTH +: VECTOR_WIDTH];

                if (actual !== expected_result[tile]) begin
                    $display(
                        "ERROR: tile=%0d y=%0d x=%0d",
                        tile,
                        tile / ARRAY_SIZE,
                        tile % ARRAY_SIZE
                    );

                    $display("Expected: %h", expected_result[tile]);
                    $display("Actual:   %h", actual);

                    $fatal(1, "Local tile result mismatch");
                end
            end

            $display("PASS: All 1024 local tile results");
        end
    endtask

    // =====================================================
    // VERIFICAR PROPAGACIÓN A Y B
    // =====================================================

    task automatic check_borders;

        integer ch;
        reg [VECTOR_WIDTH-1:0] actual;

        begin
            for (ch = 0; ch < ARRAY_SIZE; ch = ch + 1) begin
                actual =
                    a_east_data[ch*VECTOR_WIDTH +: VECTOR_WIDTH];

                if (actual !== expected_a[ch])
                    $fatal(1, "A east propagation mismatch row=%0d", ch);
            end

            $display("PASS: A propagation across thirty-two rows");

            for (ch = 0; ch < ARRAY_SIZE; ch = ch + 1) begin
                actual =
                    b_south_data[ch*VECTOR_WIDTH +: VECTOR_WIDTH];

                if (actual !== expected_b[ch])
                    $fatal(1, "B south propagation mismatch col=%0d", ch);
            end

            $display("PASS: B propagation across thirty-two columns");
        end
    endtask

    // =====================================================
    // VERIFICACIÓN DE OCUPACIÓN REGIONAL
    //
    // 32x32 con REGION_SIZE=8:
    // 4 columnas x 4 filas = 16 regiones.
    //
    // Todas deben estar ocupadas cuando los 1024
    // resultados y las salidas de borde están retenidos.
    // =====================================================

    task automatic check_region_occupancy;

        begin
            if (region_busy !== {REGION_COUNT{1'b1}}) begin
                $display("Expected region_busy: %h",
                         {REGION_COUNT{1'b1}});
                $display("Actual region_busy:   %h", region_busy);

                $fatal(1, "Not all 16 regions report busy");
            end

            $display("PASS: All 16 regions report busy (16'hFFFF)");
        end
    endtask

    // =====================================================
    // CONTRAPRESIÓN
    // Retención durante cinco ciclos.
    // =====================================================

    task automatic check_backpressure;

        reg [TOTAL_WIDTH-1:0] saved_results;
        reg [ARRAY_SIZE*VECTOR_WIDTH-1:0] saved_east;
        reg [ARRAY_SIZE*VECTOR_WIDTH-1:0] saved_south;

        integer n;

        begin
            saved_results = result_data;
            saved_east = a_east_data;
            saved_south = b_south_data;

            for (n = 0; n < 5; n = n + 1) begin
                @(posedge clk);
                #1;

                if (result_valid !== {TILE_COUNT{1'b1}})
                    $fatal(1, "Result valid dropped under backpressure");

                if (a_east_valid !== {ARRAY_SIZE{1'b1}})
                    $fatal(1, "A east valid dropped under backpressure");

                if (b_south_valid !== {ARRAY_SIZE{1'b1}})
                    $fatal(1, "B south valid dropped under backpressure");

                if (result_data !== saved_results)
                    $fatal(1, "Result data changed under backpressure");

                if (a_east_data !== saved_east)
                    $fatal(1, "A east data changed under backpressure");

                if (b_south_data !== saved_south)
                    $fatal(1, "B south data changed under backpressure");

                if (region_busy !== {REGION_COUNT{1'b1}})
                    $fatal(1, "Regional occupancy changed under backpressure");
            end

            $display("PASS: Result and border retention under backpressure");
            $display("PASS: Regional occupancy retained for five cycles");
        end
    endtask

    // =====================================================
    // VACIADO COMPLETO Y RECUPERACIÓN
    // =====================================================

    task automatic wait_for_recovery;

        integer timeout;
        reg recovered;

        begin
            @(negedge clk);

            result_ready = {TILE_COUNT{1'b1}};
            a_east_ready = {ARRAY_SIZE{1'b1}};
            b_south_ready = {ARRAY_SIZE{1'b1}};

            timeout = 0;
            recovered = 1'b0;

            while (timeout < 30000 && !recovered) begin
                @(posedge clk);
                #1;

                if (result_valid == {TILE_COUNT{1'b0}} &&
                    a_east_valid == {ARRAY_SIZE{1'b0}} &&
                    b_south_valid == {ARRAY_SIZE{1'b0}} &&
                    a_west_ready == {ARRAY_SIZE{1'b1}} &&
                    b_north_ready == {ARRAY_SIZE{1'b1}} &&
                    region_busy == {REGION_COUNT{1'b0}}) begin

                    recovered = 1'b1;
                end

                timeout = timeout + 1;
            end

            if (!recovered)
                $fatal(1, "TIMEOUT: array did not recover");

            @(posedge clk);
            #1;

            if (result_valid !== {TILE_COUNT{1'b0}} ||
                a_east_valid !== {ARRAY_SIZE{1'b0}} ||
                b_south_valid !== {ARRAY_SIZE{1'b0}} ||
                a_west_ready !== {ARRAY_SIZE{1'b1}} ||
                b_north_ready !== {ARRAY_SIZE{1'b1}} ||
                region_busy !== {REGION_COUNT{1'b0}}) begin

                $fatal(1, "Array recovery was not stable");
            end

            $display("PASS: All channels recovered and buffers empty");
            $display("PASS: All 16 regions cleared (16'h0000)");
        end
    endtask

    // =====================================================
    // UNA TRANSACCIÓN COMPLETA
    // =====================================================

    task automatic run_transaction;
        input integer tx;

        begin
            $display("");
            $display("========================================");
            $display("START TRANSACTION %0d", tx + 1);
            $display("========================================");

            prepare_transaction(tx);

            @(negedge clk);

            result_ready = {TILE_COUNT{1'b0}};
            a_east_ready = {ARRAY_SIZE{1'b0}};
            b_south_ready = {ARRAY_SIZE{1'b0}};

            send_inputs();
            wait_for_outputs();

            check_results();
            check_borders();
            check_region_occupancy();
            check_backpressure();

            wait_for_recovery();

            $display("PASS: Transaction %0d completed", tx + 1);
        end
    endtask

    // =====================================================
    // PRUEBA PRINCIPAL
    // =====================================================

    initial begin

        rst_n = 1'b0;

        a_west_valid = {ARRAY_SIZE{1'b0}};
        a_west_data = {ARRAY_SIZE*VECTOR_WIDTH{1'b0}};

        b_north_valid = {ARRAY_SIZE{1'b0}};
        b_north_data = {ARRAY_SIZE*VECTOR_WIDTH{1'b0}};

        result_ready = {TILE_COUNT{1'b0}};
        a_east_ready = {ARRAY_SIZE{1'b0}};
        b_south_ready = {ARRAY_SIZE{1'b0}};

        transaction_count = 0;

        repeat (5) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        // Verificar estado inicial de las 16 regiones.
        #1;

        if (region_busy !== {REGION_COUNT{1'b0}})
            $fatal(1, "Regional occupancy is not zero after reset");

        $display("PASS: Initial regional occupancy is 16'h0000");

        // Ocho transacciones sin reset intermedio.
        for (transaction_count = 0;
             transaction_count < 8;
             transaction_count = transaction_count + 1) begin

            run_transaction(transaction_count);
        end

        $display("");
        $display("========================================");
        $display("ALL 32X32 TESTS PASSED: 8");
        $display("1024 TILES VERIFIED");
        $display("16 REGIONS VERIFIED");
        $display("REGION BUSY ASSERTION: 16'hFFFF");
        $display("REGION BUSY RECOVERY: 16'h0000");
        $display("========================================");

        $finish;
    end

    // =====================================================
    // WATCHDOG GLOBAL
    // =====================================================

    initial begin
        #1000000;
        $fatal(1, "GLOBAL WATCHDOG TIMEOUT");
    end

endmodule

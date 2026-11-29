
`timescale 1ns/1ps

module tb_n200_core_ics55;

    localparam int DW = 16;
    localparam int LANES = 4;

    logic clk = 0;
    logic rst_n = 0;

    logic valid_in;
    logic ready_in;
    logic [63:0] input_a;
    logic [63:0] input_b;

    logic valid_out;
    logic ready_out;
    logic [63:0] output_data;

    AINeuronX_N200_CORE #(
        .DATA_WIDTH(DW),
        .VECTOR_LANES(LANES)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .valid_in(valid_in),
        .ready_in(ready_in),
        .input_a(input_a),
        .input_b(input_b),
        .valid_out(valid_out),
        .ready_out(ready_out),
        .output_data(output_data)
    );

    always #5 clk = ~clk;

    task automatic send_operation(
        input logic [63:0] a,
        input logic [63:0] b
    );
        @(negedge clk);
        while (!ready_in)
            @(negedge clk);

        valid_in = 1'b1;
        input_a = a;
        input_b = b;

        @(posedge clk);
        @(negedge clk);
        valid_in = 1'b0;
    endtask

    initial begin
        valid_in = 0;
        ready_out = 0;
        input_a = 0;
        input_b = 0;

        // Reset
        repeat (3) @(negedge clk);
        rst_n = 1;

        // TEST 1: Cuatro sumas y overflow modular
        send_operation(
            64'hFFFF_7FFF_0001_1234,
            64'h0001_0001_FFFF_1111
        );

        wait(valid_out);
        #1;

        if (output_data !== 64'h0000_8000_0000_2345)
            $fatal(1, "TEST 1 FAILED: %h", output_data);

        $display("TEST 1 PASS: vector addition and overflow");

        // TEST 2: Backpressure y estabilidad
        begin
            logic [63:0] held_result;
            held_result = output_data;

            repeat (3) begin
                @(posedge clk);
                #1;
                if (!valid_out || output_data !== held_result)
                    $fatal(1, "TEST 2 FAILED: result not held");
            end
        end

        $display("TEST 2 PASS: output held under backpressure");

        // Aceptar resultado
        @(negedge clk);
        ready_out = 1;

        @(posedge clk);
        #1;

        if (valid_out !== 1'b0)
            $fatal(1, "TEST 3 FAILED: output not released");

        $display("TEST 3 PASS: output handshake");

        // TEST 4: Segunda operación
        @(negedge clk);
        ready_out = 0;

        send_operation(
            64'h0001_0002_0003_0004,
            64'h0005_0006_0007_0008
        );

        wait(valid_out);
        #1;

        if (output_data !== 64'h0006_0008_000A_000C)
            $fatal(1, "TEST 4 FAILED: %h", output_data);

        $display("TEST 4 PASS: second vector operation");

        
        // TEST 5: Transferencia continua, una operación por ciclo
        @(negedge clk);
        ready_out = 1;
        valid_in  = 1;

        input_a = 64'h0001_0002_0003_0004;
        input_b = 64'h0005_0006_0007_0008;

        @(posedge clk);
        #1;

        if (!valid_out ||
            output_data !== 64'h0006_0008_000A_000C)
            $fatal(1, "TEST 5A FAILED");

        // Segunda operación en el siguiente ciclo
        @(negedge clk);
        input_a = 64'h0010_0020_0030_0040;
        input_b = 64'h0001_0002_0003_0004;

        @(posedge clk);
        #1;

        if (!valid_out ||
            output_data !== 64'h0011_0022_0033_0044)
            $fatal(1, "TEST 5B FAILED");

        // Tercera operación consecutiva
        @(negedge clk);
        input_a = 64'h000A_000B_000C_000D;
        input_b = 64'h0001_0001_0001_0001;

        @(posedge clk);
        #1;

        if (!valid_out ||
            output_data !== 64'h000B_000C_000D_000E)
            $fatal(1, "TEST 5C FAILED");

        @(negedge clk);
        valid_in = 0;
        ready_out = 0;

        $display("TEST 5 PASS: one operation per cycle");
        
        
        $display("ALL N200 CORE TESTS PASSED");
        $finish;
    end

    initial begin
        #2000;
        $fatal(1, "TIMEOUT");
    end

endmodule

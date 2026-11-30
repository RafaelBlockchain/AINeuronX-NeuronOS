
`timescale 1ns/1ps

module tb_n200_core_ics55;

    localparam int DATA_WIDTH   = 16;
    localparam int VECTOR_LANES = 4;

    logic clk = 0;
    logic rst_n = 0;

    logic valid_in = 0;
    logic ready_in;

    logic [63:0] input_a = 0;
    logic [63:0] input_b = 0;

    logic valid_out;
    logic ready_out = 0;
    logic [63:0] output_data;

    int tests_passed = 0;

    always #5 clk = ~clk;

    AINeuronX_N200_CORE #(
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES)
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

    task automatic send_operation(
        input logic [63:0] a,
        input logic [63:0] b
    );
        begin
            @(negedge clk);
            while (ready_in !== 1'b1)
                @(negedge clk);

            input_a = a;
            input_b = b;
            valid_in = 1'b1;

            // ready_in ya está activo y se mantiene
            // hasta el flanco que acepta la operación.
            @(posedge clk);
            @(negedge clk);
            valid_in = 1'b0;
        end
    endtask

    task automatic check_and_consume(
        input logic [63:0] expected
    );
        logic [63:0] held_data;
        begin
            wait(valid_out === 1'b1);

            if (output_data !== expected)
                $fatal(1,
                    "CORE ERROR: got %h expected %h",
                    output_data, expected);

            held_data = output_data;

            // Mantener la salida bloqueada.
            repeat (3) begin
                @(posedge clk);
                #1;
                if (valid_out !== 1'b1 ||
                    output_data !== held_data)
                    $fatal(1,
                        "CORE ERROR: output not retained");
            end

            tests_passed++;
            $display("PASS: arithmetic and output retention");

            @(negedge clk);
            ready_out = 1'b1;

            @(posedge clk);
            @(negedge clk);
            ready_out = 1'b0;
        end
    endtask

    initial begin
        $display("==================================");
        $display(" N200 CORE ICS55 VERIFICATION");
        $display("==================================");

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        // Lane 0: FFFF + 0001 = 0000
        // Lane 1: 000A + 0014 = 001E
        // Lane 2: 0064 + 00C8 = 012C
        // Lane 3: 8000 + 8000 = 0000
        send_operation(
            64'h8000_0064_000A_FFFF,
            64'h8000_00C8_0014_0001
        );

        check_and_consume(
            64'h0000_012C_001E_0000
        );

        // Segunda operación: suma sin overflow.
        send_operation(
            64'h0190_012C_00C8_0064,
            64'h0028_001E_0014_000A
        );

        check_and_consume(
            64'h01B8_014A_00DC_006E
        );

        $display("----------------------------------");
        $display("ALL CORE TESTS PASSED: %0d",
                 tests_passed);
        $display("----------------------------------");

        $finish;
    end

    initial begin
        #2000;
        $fatal(1, "CORE TIMEOUT");
    end

endmodule

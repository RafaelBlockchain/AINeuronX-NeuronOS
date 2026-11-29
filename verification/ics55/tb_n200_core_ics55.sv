
`timescale 1ns/1ps

module tb_n200_tile_ics55;

    localparam int DATA_WIDTH = 16;
    localparam int VECTOR_LANES = 4;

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

    int tests_passed = 0;

    always #5 clk = ~clk;

    AINeuronX_TILE_XY #(
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES),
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
        .result_ready(result_ready)
    );

    task automatic send_a(input logic [63:0] data);
        begin
            @(negedge clk);
            while (!a_in_ready) @(negedge clk);

            a_in_data = data;
            a_in_valid = 1;

            @(posedge clk);
            while (!a_in_ready) @(posedge clk);

            @(negedge clk);
            a_in_valid = 0;
        end
    endtask

    task automatic send_b(input logic [63:0] data);
        begin
            @(negedge clk);
            while (!b_in_ready) @(negedge clk);

            b_in_data = data;
            b_in_valid = 1;

            @(posedge clk);
            while (!b_in_ready) @(posedge clk);

            @(negedge clk);
            b_in_valid = 0;
        end
    endtask

    task automatic forward_a(input logic [63:0] expected);
        begin
            wait(a_out_valid === 1'b1);

            if (a_out_data !== expected)
                $fatal(1, "ERROR: A forwarding data mismatch");

            @(negedge clk);
            a_out_ready = 1;

            @(posedge clk);
            @(negedge clk);
            a_out_ready = 0;

            tests_passed++;
            $display("PASS: A stream forwarding");
        end
    endtask

    task automatic forward_b(input logic [63:0] expected);
        begin
            wait(b_out_valid === 1'b1);

            if (b_out_data !== expected)
                $fatal(1, "ERROR: B forwarding data mismatch");

            @(negedge clk);
            b_out_ready = 1;

            @(posedge clk);
            @(negedge clk);
            b_out_ready = 0;

            tests_passed++;
            $display("PASS: B stream forwarding");
        end
    endtask

    task automatic check_result(input logic [63:0] expected);
        logic [63:0] held_result;
        begin
            wait(result_valid === 1'b1);

            if (result_data !== expected)
                $fatal(1, "ERROR: Incorrect arithmetic result. Got %h expected %h",
                       result_data, expected);

            held_result = result_data;

            repeat (3) begin
                @(posedge clk);
                #1;
                if (!result_valid || result_data !== held_result)
                    $fatal(1, "ERROR: Result not retained under backpressure");
            end

            tests_passed++;
            $display("PASS: Result correct and retained under backpressure");

            @(negedge clk);
            result_ready = 1;

            @(posedge clk);
            @(negedge clk);
            result_ready = 0;
        end
    endtask

    initial begin
        $display("======================================");
        $display(" N200 TILE ICS55 VERIFICATION");
        $display("======================================");

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1;

        // TEST 1:
        // A enters and is forwarded before B arrives.
        // This checks independent stream operation.

        send_a({16'd32768, 16'd100, 16'd10, 16'hFFFF});
        forward_a({16'd32768, 16'd100, 16'd10, 16'hFFFF});

        send_b({16'd32768, 16'd200, 16'd20, 16'd1});
        forward_b({16'd32768, 16'd200, 16'd20, 16'd1});

        // Expected lane-wise modular addition:
        // 0xFFFF + 1     = 0
        // 10 + 20        = 30
        // 100 + 200      = 300
        // 32768 + 32768  = 0

        check_result({16'd0, 16'd300, 16'd30, 16'd0});

        // TEST 2:
        // A second independent transaction.

        send_a({16'd400, 16'd300, 16'd200, 16'd100});
        forward_a({16'd400, 16'd300, 16'd200, 16'd100});

        send_b({16'd40, 16'd30, 16'd20, 16'd10});
        forward_b({16'd40, 16'd30, 16'd20, 16'd10});

        check_result({16'd440, 16'd330, 16'd220, 16'd110});

        $display("--------------------------------------");
        $display("ALL TESTS PASSED: %0d", tests_passed);
        $display("--------------------------------------");

        $finish;
    end

    initial begin
        #2000;
        $fatal(1, "TIMEOUT: Tile verification did not complete");
    end

endmodule

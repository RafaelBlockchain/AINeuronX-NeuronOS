
`timescale 1ns/1ps

module tb_dffqx1_9tsvt_functional;

    reg CK;
    reg D;
    wire Q;

    integer failures;

    DFFQX1_9TSVT dut (
        .Q(Q),
        .CK(CK),
        .D(D)
    );

    // Icarus Verilog does not drive the delayed signals generated
    // by the specify timing-check constructs in this Liberty model.
    // Drive these internal signals explicitly for functional testing.
    initial begin
        force dut.delayed_CK = CK;
        force dut.delayed_D  = D;
    end

    task check_value;
        input expected;
        input [255:0] test_name;
        begin
            #1;
            if (Q !== expected) begin
                $display(
                    "FAIL: %0s | expected=%b actual=%b time=%0t",
                    test_name, expected, Q, $time
                );
                failures = failures + 1;
            end else begin
                $display(
                    "PASS: %0s | Q=%b time=%0t",
                    test_name, Q, $time
                );
            end
        end
    endtask

    initial begin
        CK = 1'b0;
        D = 1'b0;
        failures = 0;

        force dut.notifier = 1'b0;

        #5;
        CK = 1'b1;
        check_value(1'b0, "Rising edge captures zero");

        CK = 1'b0;
        #2;
        D = 1'b1;
        #3;
        check_value(1'b0, "Output holds value on falling edge");

        CK = 1'b1;
        check_value(1'b1, "Rising edge captures one");

        CK = 1'b0;
        #2;
        D = 1'b0;
        #3;
        check_value(1'b1, "Output holds one on falling edge");

        CK = 1'b1;
        check_value(1'b0, "Rising edge captures zero after one");

        CK = 1'b0;
        #2;
        D = 1'bx;
        #3;
        CK = 1'b1;
        check_value(1'bx, "Unknown data propagates on rising edge");

        CK = 1'b0;
        #2;
        D = 1'b1;
        #3;
        CK = 1'b1;
        check_value(1'b1, "Known data restores deterministic output");

        // This is an explicit notifier test, not a real timing violation.
        force dut.notifier = 1'b0;
        #1;
        force dut.notifier = 1'b1;
        check_value(1'bx, "Injected notifier transition propagates unknown");

        release dut.notifier;

        $display("");
        $display("N200 ICS55 DFF FUNCTIONAL SIMULATION");
        $display("Total failures: %0d", failures);

        if (failures == 0) begin
            $display("FUNCTIONAL SIMULATION RESULT: PASS");
            $finish;
        end else begin
            $display("FUNCTIONAL SIMULATION RESULT: FAIL");
            $fatal(1, "DFF functional simulation failed");
        end
    end

endmodule

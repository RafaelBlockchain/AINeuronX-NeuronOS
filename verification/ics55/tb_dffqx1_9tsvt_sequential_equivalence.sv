
`timescale 1ns/1ps

module tb_dffqx1_9tsvt_sequential_equivalence;

    reg CK;
    reg D;

    wire Q_PDK;
    reg Q_RTL;

    reg previous_q;

    integer failures;
    integer cycles;
    integer checks;
    integer pattern_index;
    integer bit_index;

    reg [7:0] pattern;

    DFFQX1_9TSVT dut (
        .Q(Q_PDK),
        .CK(CK),
        .D(D)
    );

    always @(posedge CK) begin
        Q_RTL <= D;
    end

    task check_equivalence;
        input [255:0] test_name;
        begin
            #1;
            checks = checks + 1;

            if (Q_PDK !== Q_RTL) begin
                failures = failures + 1;
                $display(
                    "FAIL: %0s | PDK=%b RTL=%b time=%0t",
                    test_name,
                    Q_PDK,
                    Q_RTL,
                    $time
                );
            end
        end
    endtask

    task apply_cycle;
        input data_value;
        begin
            previous_q = Q_PDK;

            D = data_value;
            #1;

            checks = checks + 1;

            if (Q_PDK !== previous_q) begin
                failures = failures + 1;
                $display(
                    "FAIL: Output changed without clock edge | Q=%b previous=%b time=%0t",
                    Q_PDK,
                    previous_q,
                    $time
                );
            end

            CK = 1'b1;
            check_equivalence("Rising-edge sequential comparison");

            CK = 1'b0;
            #1;

            checks = checks + 1;

            if (Q_PDK !== Q_RTL) begin
                failures = failures + 1;
                $display(
                    "FAIL: Falling-edge comparison | PDK=%b RTL=%b time=%0t",
                    Q_PDK,
                    Q_RTL,
                    $time
                );
            end

            if (Q_PDK !== previous_q && Q_PDK !== data_value) begin
                failures = failures + 1;
                $display(
                    "FAIL: Unexpected PDK output transition | previous=%b input=%b output=%b",
                    previous_q,
                    data_value,
                    Q_PDK
                );
            end

            cycles = cycles + 1;
        end
    endtask

    initial begin
        CK = 1'b0;
        D = 1'b0;
        Q_RTL = 1'bx;

        failures = 0;
        cycles = 0;
        checks = 0;

        force dut.delayed_CK = CK;
        force dut.delayed_D = D;
        force dut.notifier = 1'b0;

        #2;

        $display("N200 ICS55 DFF SEQUENTIAL EQUIVALENCE");
        $display("PDK cell: DFFQX1_9TSVT");
        $display("Reference: independent positive-edge RTL register");
        $display("Test mode: differential sequential simulation");
        $display("");

        apply_cycle(1'b0);
        apply_cycle(1'b1);
        apply_cycle(1'b0);
        apply_cycle(1'b1);

        for (pattern_index = 0;
             pattern_index < 256;
             pattern_index = pattern_index + 1) begin

            pattern = pattern_index[7:0];

            for (bit_index = 0;
                 bit_index < 8;
                 bit_index = bit_index + 1) begin

                apply_cycle(pattern[bit_index]);

            end
        end

        apply_cycle(1'b0);
        apply_cycle(1'b0);
        apply_cycle(1'b1);
        apply_cycle(1'b1);

        $display("");
        $display("Sequential equivalence simulation summary");
        $display("Total clock cycles: %0d", cycles);
        $display("Total comparisons: %0d", checks);
        $display("Total failures: %0d", failures);

        if (failures == 0) begin
            $display(
                "SEQUENTIAL EQUIVALENCE SIMULATION: PASS"
            );
            $finish;
        end else begin
            $display(
                "SEQUENTIAL EQUIVALENCE SIMULATION: FAIL"
            );
            $fatal(1, "Sequential equivalence mismatch detected");
        end
    end

endmodule

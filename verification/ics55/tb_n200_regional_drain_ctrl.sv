
`timescale 1ns/1ps

module tb_n200_regional_drain_ctrl;

    logic clk;
    logic rst_n;

    logic drain_request;
    logic drain_release;

    logic adapter_idle;
    logic vector_busy;
    logic tensor_busy;

    logic issue_block;
    logic drain_active;
    logic drain_complete;

    integer tests_passed;
    integer tests_failed;

    n200_regional_drain_ctrl dut (
        .clk            (clk),
        .rst_n          (rst_n),
        .drain_request  (drain_request),
        .drain_release  (drain_release),
        .adapter_idle   (adapter_idle),
        .vector_busy    (vector_busy),
        .tensor_busy    (tensor_busy),
        .issue_block    (issue_block),
        .drain_active   (drain_active),
        .drain_complete (drain_complete)
    );

    // Clock: 100 MHz
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // ------------------------------------------------------------
    // Verification utilities
    // ------------------------------------------------------------

    task automatic check_condition(
        input logic condition,
        input string test_name
    );
        begin
            if (condition === 1'b1) begin
                tests_passed = tests_passed + 1;
                $display("[PASS] %s", test_name);
            end else begin
                tests_failed = tests_failed + 1;
                $error("[FAIL] %s", test_name);
            end
        end
    endtask

    task automatic wait_clock;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    task automatic reset_dut;
        begin
            rst_n          = 1'b0;
            drain_request  = 1'b0;
            drain_release  = 1'b0;
            adapter_idle   = 1'b1;
            vector_busy    = 1'b0;
            tensor_busy    = 1'b0;

            repeat (3) wait_clock();

            rst_n = 1'b1;
            wait_clock();
        end
    endtask

    // ------------------------------------------------------------
    // Main verification sequence
    // ------------------------------------------------------------

    initial begin

        tests_passed = 0;
        tests_failed = 0;

        rst_n          = 1'b0;
        drain_request  = 1'b0;
        drain_release  = 1'b0;
        adapter_idle   = 1'b1;
        vector_busy    = 1'b0;
        tensor_busy    = 1'b0;

        $display("");
        $display("==============================================");
        $display(" N200 REGIONAL DRAIN CONTROLLER VERIFICATION");
        $display("==============================================");

        // TEST 1: Reset
        reset_dut();

        check_condition(
            issue_block == 1'b0,
            "Reset releases issue block"
        );

        check_condition(
            drain_active == 1'b0,
            "Reset clears drain active"
        );

        check_condition(
            drain_complete == 1'b0,
            "Reset clears drain complete"
        );

        // TEST 2: Drain request
        drain_request = 1'b1;

        #1;

        check_condition(
            issue_block == 1'b1,
            "Drain request immediately blocks new issues"
        );

        check_condition(
            drain_active == 1'b1,
            "Drain request asserts drain active"
        );

        wait_clock();

        drain_request = 1'b0;

        check_condition(
            issue_block == 1'b1,
            "Issue block remains active during draining"
        );

        check_condition(
            drain_complete == 1'b1,
            "Idle node completes drain"
        );

        // TEST 3: Adapter still active
        reset_dut();

        adapter_idle = 1'b0;
        drain_request = 1'b1;

        wait_clock();
        drain_request = 1'b0;

        check_condition(
            issue_block == 1'b1,
            "Adapter activity keeps issue blocked"
        );

        check_condition(
            drain_complete == 1'b0,
            "Active adapter prevents drain completion"
        );

        adapter_idle = 1'b1;
        wait_clock();

        check_condition(
            drain_complete == 1'b1,
            "Drain completes after adapter becomes idle"
        );

        // TEST 4: Vector operation in flight
        reset_dut();

        vector_busy = 1'b1;
        drain_request = 1'b1;

        wait_clock();
        drain_request = 1'b0;

        check_condition(
            issue_block == 1'b1,
            "Vector drain blocks new commands"
        );

        check_condition(
            drain_complete == 1'b0,
            "Vector busy prevents drain completion"
        );

        vector_busy = 1'b0;
        wait_clock();

        check_condition(
            drain_complete == 1'b1,
            "Vector completion permits drain completion"
        );

        // TEST 5: Tensor operation in flight
        reset_dut();

        tensor_busy = 1'b1;
        drain_request = 1'b1;

        wait_clock();
        drain_request = 1'b0;

        check_condition(
            drain_complete == 1'b0,
            "Tensor busy prevents drain completion"
        );

        tensor_busy = 1'b0;
        wait_clock();

        check_condition(
            drain_complete == 1'b1,
            "Tensor completion permits drain completion"
        );

        // TEST 6: Vector and tensor simultaneously active
        reset_dut();

        vector_busy = 1'b1;
        tensor_busy = 1'b1;
        drain_request = 1'b1;

        wait_clock();
        drain_request = 1'b0;

        check_condition(
            drain_complete == 1'b0,
            "Simultaneous vector and tensor activity blocks completion"
        );

        vector_busy = 1'b0;
        wait_clock();

        check_condition(
            drain_complete == 1'b0,
            "Tensor activity still prevents completion"
        );

        tensor_busy = 1'b0;
        wait_clock();

        check_condition(
            drain_complete == 1'b1,
            "All compute engines idle completes drain"
        );

        // TEST 7: Explicit release
        drain_release = 1'b1;

        wait_clock();

        drain_release = 1'b0;

        check_condition(
            issue_block == 1'b0,
            "Explicit release restores command acceptance"
        );

        check_condition(
            drain_active == 1'b0,
            "Explicit release clears drain active"
        );

        check_condition(
            drain_complete == 1'b0,
            "Explicit release clears drain complete"
        );

        // TEST 8: Drain must not complete prematurely
        reset_dut();

        adapter_idle = 1'b0;
        vector_busy  = 1'b1;
        tensor_busy  = 1'b1;

        drain_request = 1'b1;

        wait_clock();
        drain_request = 1'b0;

        repeat (3) begin
            wait_clock();

            check_condition(
                drain_complete == 1'b0,
                "Drain remains incomplete while work is active"
            );
        end

        // Finish adapter first
        adapter_idle = 1'b1;
        wait_clock();

        check_condition(
            drain_complete == 1'b0,
            "Busy engines prevent completion after adapter becomes idle"
        );

        // Finish vector
        vector_busy = 1'b0;
        wait_clock();

        check_condition(
            drain_complete == 1'b0,
            "Tensor busy still prevents completion"
        );

        // Finish tensor
        tensor_busy = 1'b0;
        wait_clock();

        check_condition(
            drain_complete == 1'b1,
            "Drain completes only after all activity ends"
        );

        // TEST 9: Reset during draining
        reset_dut();

        adapter_idle = 1'b0;
        drain_request = 1'b1;

        wait_clock();
        drain_request = 1'b0;

        check_condition(
            issue_block == 1'b1,
            "Drain is active before asynchronous reset"
        );

        #2 rst_n = 1'b0;
        #1;

        check_condition(
            issue_block == 1'b0,
            "Asynchronous reset clears issue block"
        );

        check_condition(
            drain_active == 1'b0,
            "Asynchronous reset clears drain active"
        );

        check_condition(
            drain_complete == 1'b0,
            "Asynchronous reset clears completion"
        );

        // Restore reset state
        adapter_idle = 1'b1;
        vector_busy = 1'b0;
        tensor_busy = 1'b0;

        repeat (2) wait_clock();

        rst_n = 1'b1;
        wait_clock();

        // TEST 10: New drain after release
        drain_request = 1'b1;
        wait_clock();
        drain_request = 1'b0;

        check_condition(
            drain_complete == 1'b1,
            "New drain succeeds after reset"
        );

        drain_release = 1'b1;
        wait_clock();
        drain_release = 1'b0;

        check_condition(
            issue_block == 1'b0,
            "Second drain cycle releases correctly"
        );

        // --------------------------------------------------------
        // Final report
        // --------------------------------------------------------

        $display("");
        $display("==============================================");
        $display(" N200 REGIONAL DRAIN VERIFICATION SUMMARY");
        $display("==============================================");

        $display("Tests passed : %0d", tests_passed);
        $display("Tests failed : %0d", tests_failed);

        if (tests_failed == 0) begin
            $display("RESULT: PASS");
        end else begin
            $display("RESULT: FAIL");
            $fatal(1, "N200 Regional Drain verification failed");
        end

        $display("==============================================");
        $display("");

        $finish;
    end

    // ------------------------------------------------------------
    // Global timeout protection
    // ------------------------------------------------------------

    initial begin
        #100000;
        $fatal(1, "TIMEOUT: N200 Regional Drain testbench");
    end

endmodule

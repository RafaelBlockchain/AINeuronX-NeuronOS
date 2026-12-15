
`timescale 1ns/1ps

module tb_n200_logical_execution_scheduler;

    localparam int N_UNITS = 4;
    localparam int COUNTER_WIDTH = 4;

    logic clk;
    logic rst_n;

    logic [N_UNITS-1:0] instr_barrier;
    logic [N_UNITS*5-1:0] instr_barrier_scope;
    logic [N_UNITS*COUNTER_WIDTH-1:0] outstanding_count;
    logic [32*N_UNITS-1:0] unit_group_config;

    logic [N_UNITS-1:0] issue_enable;
    logic [N_UNITS-1:0] core_stall;
    logic [N_UNITS-1:0] illegal_instr;
    logic [N_UNITS-1:0] barrier_arrived;
    logic [N_UNITS-1:0] barrier_waiting;

    integer test_count;
    integer error_count;
    integer i;

    n200_logical_execution_scheduler #(
        .N_UNITS(N_UNITS),
        .COUNTER_WIDTH(COUNTER_WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .instr_barrier(instr_barrier),
        .instr_barrier_scope(instr_barrier_scope),
        .outstanding_count(outstanding_count),
        .unit_group_config(unit_group_config),
        .issue_enable(issue_enable),
        .core_stall(core_stall),
        .illegal_instr(illegal_instr),
        .barrier_arrived(barrier_arrived),
        .barrier_waiting(barrier_waiting)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic check(
        input logic condition,
        input string test_name
    );
        begin
            test_count = test_count + 1;

            if (condition !== 1'b1) begin
                error_count = error_count + 1;
                $error("FAIL: %s", test_name);
            end else begin
                $display("PASS: %s", test_name);
            end
        end
    endtask

    task automatic drive_barrier(
        input integer unit_id,
        input logic [4:0] group_id
    );
        begin
            @(negedge clk);

            instr_barrier = '0;
            instr_barrier[unit_id] = 1'b1;

            instr_barrier_scope[
                unit_id*5 +: 5
            ] = group_id;

            @(posedge clk);
            #1;

            @(negedge clk);
            instr_barrier[unit_id] = 1'b0;
        end
    endtask

    task automatic wait_for_release(
        input integer unit_id,
        input integer max_cycles
    );
        integer timeout;
        begin
            timeout = 0;

            while (
                issue_enable[unit_id] !== 1'b1 &&
                timeout < max_cycles
            ) begin
                @(posedge clk);
                #1;
                timeout = timeout + 1;
            end
        end
    endtask

    task automatic wait_for_illegal(
        input integer unit_id,
        input integer max_cycles
    );
        integer timeout;
        begin
            timeout = 0;

            while (
                illegal_instr[unit_id] !== 1'b1 &&
                timeout < max_cycles
            ) begin
                @(posedge clk);
                #1;
                timeout = timeout + 1;
            end
        end
    endtask

    initial begin
        test_count = 0;
        error_count = 0;

        rst_n = 1'b0;
        instr_barrier = '0;
        instr_barrier_scope = '0;
        outstanding_count = '0;
        unit_group_config = '0;

        // Group 0 contains logical units 0 and 1.
        unit_group_config[0 +: N_UNITS] = 4'b0011;

        repeat (4) @(posedge clk);
        #1;

        rst_n = 1'b1;

        repeat (2) @(posedge clk);
        #1;

        // -------------------------------------------------
        // TEST 1: Reset and initial execution permissions.
        // -------------------------------------------------

        check(
            issue_enable == 4'b1111,
            "All logical units enabled after reset"
        );

        check(
            core_stall == 4'b0000,
            "No logical unit stalled after reset"
        );

        check(
            barrier_waiting == 4'b0000,
            "No logical unit waiting after reset"
        );

        // -------------------------------------------------
        // TEST 2: Unit 0 accepts BARRIER and enters DRAIN.
        // -------------------------------------------------

        outstanding_count[0 +: COUNTER_WIDTH] = 4'd5;

        drive_barrier(0, 5'd0);

        check(
            issue_enable[0] == 1'b0,
            "Unit 0 stops issuing after BARRIER"
        );

        check(
            core_stall[0] == 1'b1,
            "Unit 0 enters stalled state"
        );

        check(
            barrier_waiting[0] == 1'b0,
            "Unit 0 is draining, not yet waiting"
        );

        check(
            barrier_arrived[0] == 1'b0,
            "Unit 0 cannot arrive with outstanding operations"
        );

        // -------------------------------------------------
        // TEST 3: Drain completion and barrier arrival.
        // -------------------------------------------------

        @(negedge clk);
        outstanding_count[0 +: COUNTER_WIDTH] = '0;

        @(posedge clk);
        #1;

        check(
            barrier_arrived[0] == 1'b1,
            "Unit 0 generates arrival after drain completion"
        );

        check(
            barrier_waiting[0] == 1'b1,
            "Unit 0 enters barrier wait state"
        );

        check(
            issue_enable[0] == 1'b0,
            "Unit 0 remains blocked while waiting"
        );

        // Allow global controller to capture the arrival.
        @(posedge clk);
        #1;

        check(
            barrier_waiting[0] == 1'b1,
            "Unit 0 remains waiting for group participant"
        );

        // -------------------------------------------------
        // TEST 4: Unit 1 joins group 0.
        // -------------------------------------------------

        outstanding_count[1*COUNTER_WIDTH +: COUNTER_WIDTH] = 4'd2;
        drive_barrier(1, 5'd0);

        check(
            issue_enable[1] == 1'b0,
            "Unit 1 stops issuing after BARRIER"
        );

        check(
            barrier_waiting[1] == 1'b0,
            "Unit 1 enters drain before waiting"
        );

        @(negedge clk);
        outstanding_count[1*COUNTER_WIDTH +: COUNTER_WIDTH] = '0;

        @(posedge clk);
        #1;

        check(
            barrier_arrived[1] == 1'b1,
            "Unit 1 generates arrival after drain"
        );

        check(
            barrier_waiting[1] == 1'b1,
            "Unit 1 enters barrier wait state"
        );

        // Allow global controller to register group completion.
        repeat (3) begin
            @(posedge clk);
            #1;
        end

        // -------------------------------------------------
        // TEST 5: Group release.
        // -------------------------------------------------

        check(
            issue_enable[0] == 1'b1,
            "Unit 0 resumes after group release"
        );

        check(
            issue_enable[1] == 1'b1,
            "Unit 1 resumes after group release"
        );

        check(
            barrier_waiting[0] == 1'b0,
            "Unit 0 exits barrier wait"
        );

        check(
            barrier_waiting[1] == 1'b0,
            "Unit 1 exits barrier wait"
        );

        check(
            core_stall[0] == 1'b0 &&
            core_stall[1] == 1'b0,
            "Both group members resume execution"
        );

        // -------------------------------------------------
        // TEST 6: Unconfigured group rejection.
        // Unit 2 requests group 1, which is empty.
        // -------------------------------------------------

        drive_barrier(2, 5'd1);

        check(
            core_stall[2] == 1'b1,
            "Unit 2 stalls while processing illegal group"
        );

        @(posedge clk);
        #1;

        wait_for_illegal(2, 5);

        check(
            illegal_instr[2] == 1'b1,
            "Unconfigured group generates illegal instruction"
        );

        @(posedge clk);
        #1;

        check(
            issue_enable[2] == 1'b1,
            "Unit 2 recovers after illegal group rejection"
        );

        check(
            core_stall[2] == 1'b0,
            "Unit 2 stall clears after illegal instruction"
        );

        // -------------------------------------------------
        // TEST 7: Unauthorized group member rejection.
        // Unit 2 requests group 0, but only units 0 and 1
        // belong to that group.
        // -------------------------------------------------

        drive_barrier(2, 5'd0);

        @(posedge clk);
        #1;

        wait_for_illegal(2, 5);

        check(
            illegal_instr[2] == 1'b1,
            "Non-member unit is rejected by group controller"
        );

        @(posedge clk);
        #1;

        check(
            issue_enable[2] == 1'b1,
            "Non-member unit recovers after rejection"
        );

        // -------------------------------------------------
        // TEST 8: Pending operation prevents arrival.
        // -------------------------------------------------

        outstanding_count[0 +: COUNTER_WIDTH] = 4'd3;

        drive_barrier(0, 5'd0);

        repeat (3) begin
            @(posedge clk);
            #1;
        end

        check(
            barrier_waiting[0] == 1'b0,
            "Unit 0 does not enter WAIT with pending operations"
        );

        check(
            barrier_arrived[0] == 1'b0,
            "Unit 0 does not report arrival before drain"
        );

        check(
            issue_enable[0] == 1'b0,
            "Unit 0 remains blocked during drain"
        );

        // Complete outstanding operations.
        @(negedge clk);
        outstanding_count[0 +: COUNTER_WIDTH] = '0;

        @(posedge clk);
        #1;

        check(
            barrier_arrived[0] == 1'b1,
            "Unit 0 arrives after outstanding count reaches zero"
        );

        check(
            barrier_waiting[0] == 1'b1,
            "Unit 0 enters WAIT after drain completion"
        );

        // -------------------------------------------------
        // TEST 9: Reset recovery from a pending barrier.
        // -------------------------------------------------

        @(negedge clk);
        rst_n = 1'b0;

        repeat (2) @(posedge clk);
        #1;

        check(
            issue_enable == 4'b1111,
            "Reset restores all logical units to RUN"
        );

        check(
            core_stall == 4'b0000,
            "Reset clears all logical unit stalls"
        );

        check(
            barrier_waiting == 4'b0000,
            "Reset clears all barrier waiting states"
        );

        check(
            illegal_instr == 4'b0000,
            "Reset clears illegal instruction outputs"
        );

        @(negedge clk);
        rst_n = 1'b1;

        repeat (2) @(posedge clk);
        #1;

        // -------------------------------------------------
        // FINAL RESULT.
        // -------------------------------------------------

        $display("-----------------------------------------");
        $display("N200 LOGICAL EXECUTION SCHEDULER TEST");
        $display("Tests executed : %0d", test_count);
        $display("Tests failed   : %0d", error_count);
        $display("-----------------------------------------");

        if (error_count == 0) begin
            $display(
                "N200 LOGICAL EXECUTION SCHEDULER: PASS"
            );
            $finish;
        end else begin
            $fatal(
                1,
                "N200 LOGICAL EXECUTION SCHEDULER: FAIL"
            );
        end
    end

    initial begin
        #100000;

        $fatal(
            1,
            "TIMEOUT: N200 logical execution scheduler test"
        );
    end

endmodule


`timescale 1ns/1ps

module tb_n200_barrier_control;

    localparam int N_TILES = 4;

    localparam logic [4:0] GROUP_0 = 5'd0;
    localparam logic [4:0] GROUP_1 = 5'd1;

    logic clk = 1'b0;
    logic rst_n = 1'b0;

    logic [N_TILES-1:0] instr_barrier = '0;
    logic [N_TILES*5-1:0] instr_barrier_scope = '0;

    logic [32*N_TILES-1:0] tile_group_config = '0;

    logic [N_TILES-1:0] core_stall;
    logic [N_TILES-1:0] illegal_instr;

    logic [N_TILES-1:0] issue_valid = '0;
    logic [N_TILES-1:0] issue_accept;

    integer accepted_total = 0;
    integer blocked_cycles = 0;

    integer tile;
    integer cycle_count;

    assign issue_accept = issue_valid & ~core_stall;

    // =====================================================
    // DUT: N200 BARRIER SUBSYSTEM
    // =====================================================

    n200_barrier_subsystem #(
        .N_TILES(N_TILES)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),

        .instr_barrier(instr_barrier),
        .instr_barrier_scope(instr_barrier_scope),

        .tile_group_config(tile_group_config),

        .core_stall(core_stall),
        .illegal_instr(illegal_instr)
    );

    always #5 clk = ~clk;

    // =====================================================
    // ACCEPTANCE MONITOR
    // =====================================================

    always @(posedge clk) begin
        if (rst_n) begin

            for (integer i = 0; i < N_TILES; i = i + 1) begin

                if (issue_accept[i])
                    accepted_total <= accepted_total + 1;

                if (core_stall[i] && issue_accept[i])
                    $fatal(
                        1,
                        "BARRIER VIOLATION: tile %0d accepted an operation while stalled",
                        i
                    );

            end

        end
    end

    // =====================================================
    // CLOCK HELPERS
    // =====================================================

    task automatic cycle;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    // =====================================================
    // ISSUE BARRIER INSTRUCTION
    // =====================================================

    task automatic issue_barrier(
        input integer tile_index,
        input logic [4:0] scope
    );
        begin

            @(negedge clk);

            instr_barrier = '0;
            instr_barrier_scope = '0;

            instr_barrier[tile_index] = 1'b1;

            instr_barrier_scope[
                tile_index*5 +: 5
            ] = scope;

            @(negedge clk);

            instr_barrier = '0;
            instr_barrier_scope = '0;

            repeat (2)
                cycle();

        end
    endtask

    // =====================================================
    // TEST: BLOCK NEW EMISSIONS
    // =====================================================

    task automatic test_emission_blocking;

        integer n;
        integer accepted_before;

        begin

            $display("");
            $display("TEST 1: BARRIER EMISSION BLOCKING");

            accepted_before = accepted_total;

            if (core_stall[0] !== 1'b1)
                $fatal(1, "Tile 0 must be stalled");

            @(negedge clk);

            issue_valid = 4'b0001;

            for (n = 0; n < 5; n = n + 1) begin

                cycle();

                if (issue_accept[0] !== 1'b0)
                    $fatal(
                        1,
                        "Tile 0 accepted an operation during BARRIER"
                    );

                if (core_stall[0] !== 1'b1)
                    $fatal(
                        1,
                        "Tile 0 lost BARRIER stall prematurely"
                    );

                blocked_cycles = blocked_cycles + 1;

            end

            @(negedge clk);
            issue_valid = '0;

            if (accepted_total != accepted_before)
                $fatal(
                    1,
                    "Operation acceptance counter changed during BARRIER"
                );

            $display(
                "PASS: New emissions blocked for five cycles"
            );

        end
    endtask

    // =====================================================
    // TEST: GROUP COMPLETION
    // =====================================================

    task automatic test_group_completion;

        begin

            $display("");
            $display("TEST 2: GROUP COMPLETION");

            issue_barrier(1, GROUP_0);

            if (core_stall[3:0] !== 4'b0000)
                $fatal(
                    1,
                    "Group 0 did not release all participants"
                );

            if (illegal_instr !== '0)
                $fatal(
                    1,
                    "Unexpected illegal instruction"
                );

            $display(
                "PASS: Group 0 released both participants"
            );

        end
    endtask

    // =====================================================
    // TEST: EMISSION RECOVERY
    // =====================================================

    task automatic test_emission_recovery;

        integer accepted_before;

        begin

            $display("");
            $display("TEST 3: EMISSION RECOVERY");

            accepted_before = accepted_total;

            @(negedge clk);
            issue_valid = 4'b0001;

            cycle();

            if (issue_accept[0] !== 1'b1)
                $fatal(
                    1,
                    "Tile 0 did not resume emissions after BARRIER"
                );

            @(negedge clk);
            issue_valid = '0;

            if (accepted_total <= accepted_before)
                $fatal(
                    1,
                    "No operation accepted after BARRIER release"
                );

            $display(
                "PASS: Tile 0 resumed operation acceptance"
            );

        end
    endtask

    // =====================================================
    // TEST: REGIONAL INDEPENDENCE
    // =====================================================

    task automatic test_regional_independence;

        begin

            $display("");
            $display("TEST 4: REGIONAL INDEPENDENCE");

            issue_barrier(2, GROUP_1);

            if (core_stall !== 4'b0100)
                $fatal(
                    1,
                    "Group 1 arrival incorrectly affected other tiles"
                );

            if (illegal_instr !== '0)
                $fatal(
                    1,
                    "Unexpected illegal instruction in group 1"
                );

            issue_barrier(3, GROUP_1);

            if (core_stall !== 4'b0000)
                $fatal(
                    1,
                    "Group 1 did not release independently"
                );

            $display(
                "PASS: Group 1 operated independently"
            );

        end
    endtask

    // =====================================================
    // TEST: INVALID GROUP
    // =====================================================

    task automatic test_invalid_group;

        begin

            $display("");
            $display("TEST 5: INVALID GROUP REJECTION");

            issue_barrier(0, 5'd7);

            if (illegal_instr[0] !== 1'b1)
                $fatal(
                    1,
                    "Unconfigured group was not rejected"
                );

            if (core_stall[0] !== 1'b0)
                $fatal(
                    1,
                    "Tile 0 remained stalled after illegal BARRIER"
                );

            $display(
                "PASS: Invalid group correctly rejected"
            );

        end
    endtask

    // =====================================================
    // TEST: RESET RECOVERY
    // =====================================================

    task automatic test_reset_recovery;

        begin

            $display("");
            $display("TEST 6: RESET RECOVERY");

            @(negedge clk);
            rst_n = 1'b0;

            instr_barrier = '0;
            instr_barrier_scope = '0;
            issue_valid = '0;

            repeat (3)
                cycle();

            if (core_stall !== '0)
                $fatal(
                    1,
                    "Core stall not cleared after reset"
                );

            if (illegal_instr !== '0)
                $fatal(
                    1,
                    "Illegal instruction not cleared after reset"
                );

            @(negedge clk);
            rst_n = 1'b1;

            repeat (2)
                cycle();

            if (core_stall !== '0 ||
                illegal_instr !== '0)
                $fatal(
                    1,
                    "Invalid subsystem state after reset release"
                );

            $display(
                "PASS: Reset recovery completed"
            );

        end
    endtask

    // =====================================================
    // MAIN TEST SEQUENCE
    // =====================================================

    initial begin

        $display("");
        $display("============================================");
        $display(" N200 BARRIER CONTROL VERIFICATION");
        $display("============================================");

        accepted_total = 0;
        blocked_cycles = 0;

        rst_n = 1'b0;

        instr_barrier = '0;
        instr_barrier_scope = '0;
        issue_valid = '0;

        // Configure two independent groups.

        tile_group_config[
            0*N_TILES +: N_TILES
        ] = 4'b0011;

        tile_group_config[
            1*N_TILES +: N_TILES
        ] = 4'b1100;

        repeat (3)
            cycle();

        @(negedge clk);
        rst_n = 1'b1;

        repeat (2)
            cycle();

        if (core_stall !== '0 ||
            illegal_instr !== '0)
            $fatal(
                1,
                "Invalid initial subsystem state"
            );

        $display("PASS: Initial reset state");

        // Tile 0 enters group 0 barrier.

        issue_barrier(0, GROUP_0);

        if (core_stall !== 4'b0001)
            $fatal(
                1,
                "Tile 0 did not enter WAIT_BARRIER"
            );

        $display(
            "PASS: Tile 0 entered WAIT_BARRIER"
        );

        // New emissions must remain blocked.

        test_emission_blocking();

        // Tile 1 completes group 0.

        test_group_completion();

        // Verify normal operation resumes.

        test_emission_recovery();

        // Verify independent regional operation.

        test_regional_independence();

        // Verify illegal group handling.

        test_invalid_group();

        // Verify reset recovery.

        test_reset_recovery();

        // ==============================================
        // FINAL REPORT
        // ==============================================

        $display("");
        $display("============================================");
        $display(" N200 BARRIER CONTROL: ALL TESTS PASSED");
        $display("============================================");

        $display(
            "Accepted operations: %0d",
            accepted_total
        );

        $display(
            "Blocked emission cycles: %0d",
            blocked_cycles
        );

        $display("Groups verified: 2");
        $display("Tiles verified: 4");
        $display("Illegal group rejection: PASS");
        $display("Reset recovery: PASS");

        $display("============================================");

        $finish;

    end

    // =====================================================
    // GLOBAL WATCHDOG
    // =====================================================

    initial begin

        #100000;

        $fatal(
            1,
            "N200 BARRIER CONTROL GLOBAL WATCHDOG TIMEOUT"
        );

    end

endmodule

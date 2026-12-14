
`timescale 1ns/1ps

module tb_n200_barrier_subsystem;

    localparam int N_TILES = 4;

    logic clk = 1'b0;
    logic rst_n = 1'b0;

    logic [N_TILES-1:0] instr_barrier = '0;
    logic [N_TILES*5-1:0] instr_barrier_scope = '0;
    logic [32*N_TILES-1:0] tile_group_config = '0;

    logic [N_TILES-1:0] core_stall;
    logic [N_TILES-1:0] illegal_instr;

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

    task automatic issue_barrier(
        input integer tile_index,
        input logic [4:0] scope
    );
        begin
            @(negedge clk);

            instr_barrier = '0;
            instr_barrier_scope = '0;

            instr_barrier[tile_index] = 1'b1;
            instr_barrier_scope[tile_index*5 +: 5] = scope;

            @(negedge clk);

            instr_barrier = '0;
            instr_barrier_scope = '0;

            // Two cycles are sufficient to capture the result,
            // including the one-cycle illegal_instr pulse.
            repeat (2) begin
                @(posedge clk);
                #1;
            end
        end
    endtask

    initial begin

        // Group 0: tiles 0 and 1.
        tile_group_config[0*N_TILES +: N_TILES] = 4'b0011;

        // Group 1: tiles 2 and 3.
        tile_group_config[1*N_TILES +: N_TILES] = 4'b1100;

        repeat (2) begin
            @(posedge clk);
        end

        #1;
        rst_n = 1'b1;

        repeat (2) begin
            @(posedge clk);
        end

        #1;

        if (core_stall !== 4'b0000 ||
            illegal_instr !== 4'b0000)
            $fatal(1, "Invalid subsystem reset state");

        // Tile 0 arrives at group 0.
        issue_barrier(0, 5'd0);

        if (core_stall !== 4'b0001)
            $fatal(1, "Tile 0 did not stall at group 0 barrier");

        // Tile 2 arrives at group 1.
        issue_barrier(2, 5'd1);

        if (core_stall !== 4'b0101)
            $fatal(1, "Independent group 1 arrival failed");

        // Tile 3 completes group 1.
        issue_barrier(3, 5'd1);

        if (core_stall !== 4'b0001)
            $fatal(1, "Group 1 did not release independently");

        if (illegal_instr !== 4'b0000)
            $fatal(1, "Unexpected illegal instruction in group 1");

        // Tile 1 completes group 0.
        issue_barrier(1, 5'd0);

        if (core_stall !== 4'b0000)
            $fatal(1, "Group 0 did not release all participants");

        // Unconfigured group must raise illegal_instr.
        issue_barrier(0, 5'd7);

        if (illegal_instr !== 4'b0001)
            $fatal(1, "Unconfigured group was not rejected");

        if (core_stall !== 4'b0000)
            $fatal(1, "Tile remained stalled after unconfigured group error");

        // Tile 2 is not a member of group 0.
        issue_barrier(2, 5'd0);

        if (illegal_instr !== 4'b0100)
            $fatal(1, "Non-member tile was not rejected");

        if (core_stall !== 4'b0000)
            $fatal(1, "Non-member tile remained stalled");

        // Create a pending barrier in group 0.
        issue_barrier(0, 5'd0);

        if (core_stall !== 4'b0001)
            $fatal(1, "Pending group 0 barrier was not retained");

        // Change group membership while the barrier is pending.
        @(negedge clk);
        tile_group_config[0*N_TILES +: N_TILES] = 4'b0101;

        repeat (2) begin
            @(posedge clk);
            #1;
        end

        // Only tile 0 was waiting at the barrier.
        if (illegal_instr !== 4'b0001)
            $fatal(1, "Waiting tile did not receive membership-change exception");

        if (core_stall !== 4'b0000)
            $fatal(1, "Tile did not exit after membership change");

        // Verify that illegal_instr clears after one cycle.
        @(negedge clk);
        @(posedge clk);
        #1;

        if (illegal_instr !== 4'b0000)
            $fatal(1, "Illegal instruction output did not clear");

        if (core_stall !== 4'b0000)
            $fatal(1, "Subsystem did not return to idle");

        $display("N200 BARRIER SUBSYSTEM INTEGRATION: PASS");
        $finish;

    end

endmodule

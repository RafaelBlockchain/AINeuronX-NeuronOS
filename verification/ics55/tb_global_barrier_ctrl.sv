
`timescale 1ns/1ps

module tb_global_barrier_ctrl;
    localparam int N_TILES = 4;

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic [N_TILES-1:0] barrier_arrive = '0;
    logic [N_TILES*5-1:0] barrier_scope = '0;
    logic [32*N_TILES-1:0] tile_group_config = '0;
    logic [N_TILES-1:0] barrier_release;
    logic [N_TILES-1:0] barrier_illegal;

    global_barrier_ctrl #(
        .N_TILES(N_TILES)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .barrier_arrive(barrier_arrive),
        .barrier_scope(barrier_scope),
        .tile_group_config(tile_group_config),
        .barrier_release(barrier_release),
        .barrier_illegal(barrier_illegal)
    );

    always #5 clk = ~clk;

    task automatic cycle;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    task automatic clear_inputs;
        begin
            barrier_arrive = '0;
            barrier_scope = '0;
        end
    endtask

    initial begin
        tile_group_config[0*N_TILES +: N_TILES] = 4'b0011;
        tile_group_config[1*N_TILES +: N_TILES] = 4'b1100;

        repeat (2) cycle();
        rst_n = 1'b1;
        cycle();

        if (barrier_release !== 4'b0000 || barrier_illegal !== 4'b0000)
            $fatal(1, "Reset release/illegal outputs must be zero");

        // Group 0 must wait for both configured participants.
        @(negedge clk);
        barrier_arrive = 4'b0001;
        barrier_scope[0 +: 5] = 5'd0;
        cycle();
        if (barrier_release !== 4'b0000 || barrier_illegal !== 4'b0000)
            $fatal(1, "Group 0 released before all members arrived");

        // Group 1 completes independently while group 0 remains pending.
        @(negedge clk);
        clear_inputs();
        barrier_arrive = 4'b0100;
        barrier_scope[2*5 +: 5] = 5'd1;
        cycle();
        if (barrier_release !== 4'b0000 || barrier_illegal !== 4'b0000)
            $fatal(1, "Group 1 released before all members arrived");

        @(negedge clk);
        clear_inputs();
        barrier_arrive = 4'b1000;
        barrier_scope[3*5 +: 5] = 5'd1;
        cycle();
        if (barrier_release !== 4'b1100 || barrier_illegal !== 4'b0000)
            $fatal(1, "Group 1 did not release independently");

        // Completing group 0 must release only its own participants.
        @(negedge clk);
        clear_inputs();
        barrier_arrive = 4'b0010;
        barrier_scope[1*5 +: 5] = 5'd0;
        cycle();
        if (barrier_release !== 4'b0011 || barrier_illegal !== 4'b0000)
            $fatal(1, "Group 0 did not release its configured members");

        // An unconfigured group must raise an illegal indication.
        @(negedge clk);
        clear_inputs();
        barrier_arrive = 4'b0001;
        barrier_scope[0 +: 5] = 5'd7;
        cycle();
        if (barrier_illegal !== 4'b0001)
            $fatal(1, "Unconfigured group did not raise barrier_illegal");

        // A tile outside the selected group must be rejected.
        @(negedge clk);
        clear_inputs();
        barrier_arrive = 4'b0100;
        barrier_scope[2*5 +: 5] = 5'd0;
        cycle();
        if (barrier_illegal !== 4'b0100)
            $fatal(1, "Non-member tile was not rejected");

        // Membership must remain stable while a barrier is pending.
        @(negedge clk);
        clear_inputs();
        barrier_arrive = 4'b0001;
        barrier_scope[0 +: 5] = 5'd0;
        cycle();
        if (barrier_illegal !== 4'b0000)
            $fatal(1, "Unexpected illegal indication on first valid arrival");

        @(negedge clk);
        clear_inputs();
        tile_group_config[0*N_TILES +: N_TILES] = 4'b0101;
        cycle();
        if (barrier_illegal !== 4'b0011 || barrier_release !== 4'b0000)
            $fatal(1, "Pending group membership change was not rejected");

        @(negedge clk);
        clear_inputs();
        cycle();
        if (barrier_illegal !== 4'b0000 || barrier_release !== 4'b0000)
            $fatal(1, "Illegal indication must be a one-cycle pulse");

        $display("N200 GLOBAL BARRIER CONTROLLER: PASS");
        $finish;
    end
endmodule

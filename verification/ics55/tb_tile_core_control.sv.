`timescale 1ns/1ps

module tb_tile_core_control;

    logic clk = 1'b0;
    logic rst_n = 1'b0;

    logic instr_barrier = 1'b0;
    logic [4:0] instr_barrier_scope = 5'b0;

    logic barrier_release = 1'b0;
    logic barrier_illegal = 1'b0;

    logic barrier_arrive;
    logic [4:0] barrier_scope;

    logic core_stall;
    logic illegal_instr;

    tile_core_control dut (
        .clk(clk),
        .rst_n(rst_n),
        .instr_barrier(instr_barrier),
        .instr_barrier_scope(instr_barrier_scope),
        .barrier_release(barrier_release),
        .barrier_illegal(barrier_illegal),
        .barrier_arrive(barrier_arrive),
        .barrier_scope(barrier_scope),
        .core_stall(core_stall),
        .illegal_instr(illegal_instr)
    );

    always #5 clk = ~clk;

    task automatic cycle;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    initial begin

        // Reset validation.
        repeat (2) cycle();
        rst_n = 1'b1;
        cycle();

        if (
            barrier_arrive !== 1'b0 ||
            barrier_scope !== 5'b0 ||
            core_stall !== 1'b0 ||
            illegal_instr !== 1'b0
        )
            $fatal(1, "Invalid reset state");

        // Accept a BARRIER instruction and capture its scope.
        @(negedge clk);
        instr_barrier = 1'b1;
        instr_barrier_scope = 5'd5;

        cycle();

        if (
            barrier_arrive !== 1'b1 ||
            barrier_scope !== 5'd5 ||
            core_stall !== 1'b1 ||
            illegal_instr !== 1'b0
        )
            $fatal(1, "BARRIER acceptance or scope capture failed");

        // Scope must remain stable while waiting.
        @(negedge clk);
        instr_barrier = 1'b0;
        instr_barrier_scope = 5'd12;

        cycle();

        if (
            barrier_arrive !== 1'b0 ||
            barrier_scope !== 5'd5 ||
            core_stall !== 1'b1
        )
            $fatal(1, "BARRIER scope was not retained while waiting");

        // Release the barrier.
        @(negedge clk);
        barrier_release = 1'b1;

        cycle();

        if (
            core_stall !== 1'b0 ||
            illegal_instr !== 1'b0
        )
            $fatal(1, "BARRIER release failed");

        @(negedge clk);
        barrier_release = 1'b0;
        cycle();

        if (core_stall !== 1'b0)
            $fatal(1, "Core remained stalled after release");

        // Accept another BARRIER.
        @(negedge clk);
        instr_barrier = 1'b1;
        instr_barrier_scope = 5'd7;

        cycle();

        if (
            barrier_arrive !== 1'b1 ||
            barrier_scope !== 5'd7 ||
            core_stall !== 1'b1
        )
            $fatal(1, "Second BARRIER acceptance failed");

        @(negedge clk);
        instr_barrier = 1'b0;
        cycle();

        // Dynamic topology error must terminate the wait.
        @(negedge clk);
        barrier_illegal = 1'b1;

        cycle();

        if (
            illegal_instr !== 1'b1 ||
            core_stall !== 1'b0
        )
            $fatal(1, "Dynamic BARRIER error handling failed");

        // Illegal indication must be a one-cycle pulse.
        @(negedge clk);
        barrier_illegal = 1'b0;

        cycle();

        if (
            illegal_instr !== 1'b0 ||
            core_stall !== 1'b0
        )
            $fatal(1, "Dynamic illegal indication was not cleared");

        // Illegal condition must take priority over release.
        @(negedge clk);
        instr_barrier = 1'b1;
        instr_barrier_scope = 5'd3;

        cycle();

        @(negedge clk);
        instr_barrier = 1'b0;
        barrier_illegal = 1'b1;
        barrier_release = 1'b1;

        cycle();

        if (
            illegal_instr !== 1'b1 ||
            core_stall !== 1'b0
        )
            $fatal(1, "BARRIER illegal priority over release failed");

        @(negedge clk);
        barrier_illegal = 1'b0;
        barrier_release = 1'b0;

        cycle();

        if (
            illegal_instr !== 1'b0 ||
            core_stall !== 1'b0
        )
            $fatal(1, "Final state did not return to RUN");

        $display("N200 TILE CORE CONTROL: PASS");
        $finish;

    end

endmodule

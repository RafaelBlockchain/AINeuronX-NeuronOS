
module n200_barrier_subsystem #(
    parameter int N_TILES = 16
)(
    input  logic clk,
    input  logic rst_n,

    input  logic [N_TILES-1:0] instr_barrier,
    input  logic [N_TILES*5-1:0] instr_barrier_scope,

    input  logic [32*N_TILES-1:0] tile_group_config,

    output logic [N_TILES-1:0] core_stall,
    output logic [N_TILES-1:0] illegal_instr
);

    logic [N_TILES-1:0] barrier_arrive;
    logic [N_TILES*5-1:0] barrier_scope;

    logic [N_TILES-1:0] barrier_release;
    logic [N_TILES-1:0] barrier_illegal;

    genvar tile;

    generate
        for (tile = 0; tile < N_TILES; tile = tile + 1) begin : gen_tile_control

            tile_core_control u_tile_core_control (
                .clk(clk),
                .rst_n(rst_n),

                .instr_barrier(instr_barrier[tile]),
                .instr_barrier_scope(
                    instr_barrier_scope[tile*5 +: 5]
                ),

                .barrier_release(barrier_release[tile]),
                .barrier_illegal(barrier_illegal[tile]),

                .barrier_arrive(barrier_arrive[tile]),
                .barrier_scope(barrier_scope[tile*5 +: 5]),

                .core_stall(core_stall[tile]),
                .illegal_instr(illegal_instr[tile])
            );

        end
    endgenerate

    global_barrier_ctrl #(
        .N_TILES(N_TILES)
    ) u_global_barrier_ctrl (
        .clk(clk),
        .rst_n(rst_n),

        .barrier_arrive(barrier_arrive),
        .barrier_scope(barrier_scope),
        .tile_group_config(tile_group_config),

        .barrier_release(barrier_release),
        .barrier_illegal(barrier_illegal)
    );

    initial begin
        if (N_TILES < 1) begin
            $fatal(1, "N200 BARRIER subsystem requires at least one tile");
        end
    end

endmodule

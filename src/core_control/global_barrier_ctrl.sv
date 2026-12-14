
module global_barrier_ctrl #(
    parameter int N_TILES = 16
)(
    input  logic clk,
    input  logic rst_n,

    input  logic [N_TILES-1:0] barrier_arrive,

    input  logic [N_TILES*5-1:0] barrier_scope,

    input  logic [32*N_TILES-1:0] tile_group_config,

    output logic [N_TILES-1:0] barrier_release,

    output logic [N_TILES-1:0] barrier_illegal
);

    localparam int N_GROUPS = 32;
    localparam int SCOPE_WIDTH = 5;

    logic [N_TILES-1:0] group_members [0:N_GROUPS-1];
    logic [N_TILES-1:0] group_target [0:N_GROUPS-1];
    logic [N_TILES-1:0] arrival_by_group [0:N_GROUPS-1];
    logic [N_TILES-1:0] arrived_mask [0:N_GROUPS-1];
    logic [N_TILES-1:0] active_members [0:N_GROUPS-1];
    logic [N_TILES-1:0] group_next_arrived [0:N_GROUPS-1];

    logic [N_GROUPS-1:0] group_pending;
    logic [N_GROUPS-1:0] group_complete;
    logic [N_GROUPS-1:0] group_config_changed;

    logic [N_TILES-1:0] barrier_release_next;
    logic [N_TILES-1:0] barrier_illegal_next;

    integer comb_g;
    integer comb_t;
    integer seq_g;

    always_comb begin
        barrier_release_next = '0;
        barrier_illegal_next = '0;

        for (comb_g = 0; comb_g < N_GROUPS; comb_g = comb_g + 1) begin
            group_members[comb_g] =
                tile_group_config[comb_g*N_TILES +: N_TILES];

            group_target[comb_g] =
                group_pending[comb_g]
                    ? active_members[comb_g]
                    : group_members[comb_g];

            arrival_by_group[comb_g] = '0;

            group_config_changed[comb_g] =
                group_pending[comb_g] &&
                (group_members[comb_g] != active_members[comb_g]);

            for (comb_t = 0; comb_t < N_TILES; comb_t = comb_t + 1) begin
                if (
                    barrier_arrive[comb_t] &&
                    barrier_scope[comb_t*SCOPE_WIDTH +: SCOPE_WIDTH] ==
                        comb_g[SCOPE_WIDTH-1:0]
                ) begin
                    if (
                        !group_config_changed[comb_g] &&
                        group_target[comb_g][comb_t]
                    ) begin
                        arrival_by_group[comb_g][comb_t] = 1'b1;
                    end else begin
                        barrier_illegal_next[comb_t] = 1'b1;
                    end
                end
            end

            group_next_arrived[comb_g] =
                arrived_mask[comb_g] |
                arrival_by_group[comb_g];

            group_complete[comb_g] =
                !group_config_changed[comb_g] &&
                (|group_target[comb_g]) &&
                (
                    (group_next_arrived[comb_g] &
                     group_target[comb_g]) == group_target[comb_g]
                );

            if (group_config_changed[comb_g]) begin
                barrier_illegal_next =
                    barrier_illegal_next |
                    active_members[comb_g];
            end

            if (group_complete[comb_g]) begin
                barrier_release_next =
                    barrier_release_next |
                    group_target[comb_g];
            end
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            group_pending <= '0;

            barrier_release <= '0;
            barrier_illegal <= '0;

            for (seq_g = 0; seq_g < N_GROUPS; seq_g = seq_g + 1) begin
                arrived_mask[seq_g] <= '0;
                active_members[seq_g] <= '0;
            end
        end else begin
            barrier_release <= barrier_release_next;
            barrier_illegal <= barrier_illegal_next;

            for (seq_g = 0; seq_g < N_GROUPS; seq_g = seq_g + 1) begin
                if (
                    group_config_changed[seq_g] ||
                    group_complete[seq_g]
                ) begin
                    arrived_mask[seq_g] <= '0;
                    active_members[seq_g] <= '0;
                    group_pending[seq_g] <= 1'b0;
                end else if (|arrival_by_group[seq_g]) begin
                    arrived_mask[seq_g] <= group_next_arrived[seq_g];

                    if (!group_pending[seq_g]) begin
                        active_members[seq_g] <= group_members[seq_g];
                    end

                    group_pending[seq_g] <= 1'b1;
                end
            end
        end
    end

    initial begin
        if (N_TILES < 1) begin
            $fatal(1, "N200 BARRIER requires at least one tile");
        end
    end

endmodule

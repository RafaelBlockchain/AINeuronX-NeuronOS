
module n200_logical_execution_scheduler #(
    parameter int N_UNITS = 16,
    parameter int COUNTER_WIDTH = 16
)(
    input  logic clk,
    input  logic rst_n,

    input  logic [N_UNITS-1:0] instr_barrier,
    input  logic [N_UNITS*5-1:0] instr_barrier_scope,

    input  logic [N_UNITS*COUNTER_WIDTH-1:0] outstanding_count,

    input  logic [32*N_UNITS-1:0] unit_group_config,

    output logic [N_UNITS-1:0] issue_enable,
    output logic [N_UNITS-1:0] core_stall,
    output logic [N_UNITS-1:0] illegal_instr,

    output logic [N_UNITS-1:0] barrier_arrived,
    output logic [N_UNITS-1:0] barrier_waiting
);

    localparam int SCOPE_WIDTH = 5;

    typedef enum logic [1:0] {
        UNIT_RUN,
        UNIT_DRAIN,
        UNIT_WAIT
    } unit_state_t;

    unit_state_t unit_state [0:N_UNITS-1];

    logic [N_UNITS*5-1:0] saved_scope;
    logic [N_UNITS-1:0] barrier_release;
    logic [N_UNITS-1:0] barrier_illegal;

    logic [N_UNITS-1:0] barrier_arrive_pulse;

    genvar unit;

    generate
        for (unit = 0; unit < N_UNITS; unit = unit + 1) begin : GEN_LOGICAL_UNIT

            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    unit_state[unit] <= UNIT_RUN;
                    saved_scope[unit*SCOPE_WIDTH +: SCOPE_WIDTH] <= '0;
                    barrier_arrive_pulse[unit] <= 1'b0;
                    illegal_instr[unit] <= 1'b0;
                end else begin
                    barrier_arrive_pulse[unit] <= 1'b0;
                    illegal_instr[unit] <= 1'b0;

                    case (unit_state[unit])

                        UNIT_RUN: begin
                            if (instr_barrier[unit]) begin
                                saved_scope[unit*SCOPE_WIDTH +: SCOPE_WIDTH]
                                    <= instr_barrier_scope[
                                        unit*SCOPE_WIDTH +: SCOPE_WIDTH
                                    ];

                                unit_state[unit] <= UNIT_DRAIN;
                            end
                        end

                        UNIT_DRAIN: begin
                            if (
                                outstanding_count[
                                    unit*COUNTER_WIDTH +: COUNTER_WIDTH
                                ] == '0
                            ) begin
                                barrier_arrive_pulse[unit] <= 1'b1;
                                unit_state[unit] <= UNIT_WAIT;
                            end
                        end

                        UNIT_WAIT: begin
                            if (barrier_illegal[unit]) begin
                                illegal_instr[unit] <= 1'b1;
                                unit_state[unit] <= UNIT_RUN;
                            end else if (barrier_release[unit]) begin
                                unit_state[unit] <= UNIT_RUN;
                            end
                        end

                        default: begin
                            unit_state[unit] <= UNIT_RUN;
                            barrier_arrive_pulse[unit] <= 1'b0;
                            illegal_instr[unit] <= 1'b0;
                        end

                    endcase
                end
            end

            assign issue_enable[unit] =
                (unit_state[unit] == UNIT_RUN);

            assign core_stall[unit] =
                (unit_state[unit] != UNIT_RUN);

            assign barrier_arrived[unit] =
                barrier_arrive_pulse[unit];

            assign barrier_waiting[unit] =
                (unit_state[unit] == UNIT_WAIT);

        end
    endgenerate

    global_barrier_ctrl #(
        .N_TILES(N_UNITS)
    ) u_global_barrier_ctrl (
        .clk(clk),
        .rst_n(rst_n),

        .barrier_arrive(barrier_arrive_pulse),
        .barrier_scope(saved_scope),
        .tile_group_config(unit_group_config),

        .barrier_release(barrier_release),
        .barrier_illegal(barrier_illegal)
    );

    initial begin
        if (N_UNITS < 1) begin
            $fatal(1, "N200 scheduler requires at least one logical unit");
        end

        if (COUNTER_WIDTH < 1) begin
            $fatal(1, "N200 scheduler requires a positive counter width");
        end
    end

endmodule

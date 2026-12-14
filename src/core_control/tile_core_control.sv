
module tile_core_control (
    input  logic clk,
    input  logic rst_n,

    input  logic       instr_barrier,
    input  logic [4:0] instr_barrier_scope,

    input  logic barrier_release,
    input  logic barrier_illegal,

    output logic       barrier_arrive,
    output logic [4:0] barrier_scope,

    output logic core_stall,
    output logic illegal_instr
);

    typedef enum logic [1:0] {
        RUN,
        WAIT_BARRIER
    } state_t;

    state_t state;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state          <= RUN;
            barrier_arrive <= 1'b0;
            barrier_scope  <= 5'b0;
            core_stall     <= 1'b0;
            illegal_instr  <= 1'b0;
        end else begin
            barrier_arrive <= 1'b0;
            illegal_instr  <= 1'b0;

            case (state)

                RUN: begin
                    core_stall <= 1'b0;

                    if (instr_barrier) begin
                        barrier_scope  <= instr_barrier_scope;
                        barrier_arrive <= 1'b1;
                        core_stall     <= 1'b1;
                        state          <= WAIT_BARRIER;
                    end
                end

                WAIT_BARRIER: begin
                    core_stall <= 1'b1;

                    if (barrier_illegal) begin
                        illegal_instr <= 1'b1;
                        core_stall    <= 1'b0;
                        state         <= RUN;
                    end else if (barrier_release) begin
                        core_stall <= 1'b0;
                        state      <= RUN;
                    end
                end

                default: begin
                    state          <= RUN;
                    barrier_arrive <= 1'b0;
                    core_stall     <= 1'b0;
                    illegal_instr  <= 1'b0;
                end

            endcase
        end
    end

endmodule

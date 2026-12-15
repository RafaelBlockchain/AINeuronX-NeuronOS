`default_nettype none

module n200_regional_drain_ctrl (
    input  logic clk,
    input  logic rst_n,

    // Regional drain control
    input  logic drain_request,
    input  logic drain_release,

    // Compute-node activity tracking
    input  logic adapter_idle,
    input  logic vector_busy,
    input  logic tensor_busy,

    // Drain control outputs
    output logic issue_block,
    output logic drain_active,
    output logic drain_complete
);

    // ------------------------------------------------------------
    // State encoding
    // ------------------------------------------------------------

    typedef enum logic [1:0] {
        RUN      = 2'b00,
        DRAINING = 2'b01,
        DRAINED  = 2'b10
    } drain_state_t;

    drain_state_t state;
    drain_state_t next_state;

    // ------------------------------------------------------------
    // Drain completion condition
    // ------------------------------------------------------------

    logic all_compute_idle;

    assign all_compute_idle =
        adapter_idle &&
        !vector_busy &&
        !tensor_busy;

    // ------------------------------------------------------------
    // State transition logic
    // ------------------------------------------------------------

    always_comb begin
        next_state = state;

        case (state)

            RUN: begin
                if (drain_request) begin
                    next_state = DRAINING;
                end
            end

            DRAINING: begin
                if (all_compute_idle) begin
                    next_state = DRAINED;
                end
            end

            DRAINED: begin
                if (drain_release) begin
                    next_state = RUN;
                end
            end

            default: begin
                next_state = RUN;
            end

        endcase
    end

    // ------------------------------------------------------------
    // Sequential state register
    // ------------------------------------------------------------

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= RUN;
        end else begin
            state <= next_state;
        end
    end

    // ------------------------------------------------------------
    // Output control
    // ------------------------------------------------------------

    always_comb begin

        // Block new command acceptance immediately when a drain
        // request is asserted or while a drain is in progress.
        issue_block =
            (state != RUN) ||
            drain_request;

        // Drain remains active until explicit release.
        drain_active =
            (state != RUN) ||
            drain_request;

        // Completion is asserted only after all tracked activity
        // has drained successfully.
        drain_complete =
            (state == DRAINED);

    end

endmodule

`default_nettype wire

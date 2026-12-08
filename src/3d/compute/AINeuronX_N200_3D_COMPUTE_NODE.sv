
`timescale 1ns/1ps

module AINeuronX_N200_3D_COMPUTE_NODE #(
    parameter int COORD_WIDTH = 8,

    parameter int TILE_X = 0,
    parameter int TILE_Y = 0,
    parameter int TILE_Z = 0,

    parameter logic [5:0] CARDINAL_MASK = 6'b111111
)(
    input logic clk,
    input logic rst_n,

    // ------------------------------------------------
    // SIX CARDINAL NETWORK INPUTS
    // ------------------------------------------------

    input logic [5:0] network_in_valid,
    output logic [5:0] network_in_ready,

    input logic [5:0][
        (3*COORD_WIDTH + 160)-1:0
    ] network_in_data,

    // ------------------------------------------------
    // SIX CARDINAL NETWORK OUTPUTS
    // ------------------------------------------------

    output logic [5:0] network_out_valid,
    input logic [5:0] network_out_ready,

    output logic [5:0][
        (3*COORD_WIDTH + 160)-1:0
    ] network_out_data,

    // ------------------------------------------------
    // RESULT INTERFACE
    // ------------------------------------------------

    output logic result_valid,
    input logic result_ready,
    output logic [127:0] result_data,

    // ------------------------------------------------
    // DIAGNOSTICS
    // ------------------------------------------------

    output logic [6:0] route_error
);

    localparam int DATA_WIDTH = 16;
    localparam int ACC_WIDTH = 32;
    localparam int VECTOR_LANES = 4;

    localparam int PAYLOAD_WIDTH = 160;
    localparam int PACKET_WIDTH =
        (3 * COORD_WIDTH) + PAYLOAD_WIDTH;

    localparam logic [1:0] OP_ADD   = 2'b00;
    localparam logic [1:0] OP_MUL   = 2'b01;
    localparam logic [1:0] OP_MAC   = 2'b10;
    localparam logic [1:0] OP_CLEAR = 2'b11;

    localparam logic [5:0] RESPONSE_MARKER = 6'b101010;

    // ------------------------------------------------
    // ROUTER INTERFACE
    // ------------------------------------------------

    logic [6:0] router_in_valid;
    logic [6:0] router_in_ready;

    logic [6:0][PACKET_WIDTH-1:0] router_in_data;

    logic [6:0] router_out_valid;
    logic [6:0] router_out_ready;

    logic [6:0][PACKET_WIDTH-1:0] router_out_data;

    // ------------------------------------------------
    // COMPUTE CONTROL
    // ------------------------------------------------

    typedef enum logic [2:0] {
        IDLE,
        COMPUTE_START,
        COMPUTE_WAIT,
        CLEAR_ACCUMULATOR,
        INJECT_RESPONSE
    } state_t;

    state_t state;

    logic [PAYLOAD_WIDTH-1:0] command_payload;

    logic [PACKET_WIDTH-1:0] response_packet;

    logic [1:0] vector_opcode;
    logic vector_start;
    logic vector_clear_acc;

    logic [63:0] vector_a;
    logic [63:0] vector_b;

    logic [127:0] vector_result;

    logic vector_busy;
    logic vector_done;

    logic response_marker;

    // ------------------------------------------------
    // TENSOR INTERFACE (RESERVED)
    // ------------------------------------------------

    // Tensor execution is not part of this network
    // command protocol yet.

    // ------------------------------------------------
    // COMMAND DECODING
    // ------------------------------------------------

    assign vector_opcode = command_payload[159:158];

    assign vector_a = command_payload[157:94];

    assign vector_b = command_payload[93:30];

    assign vector_start = (state == COMPUTE_START);

    assign vector_clear_acc =
        (state == CLEAR_ACCUMULATOR);

    // ------------------------------------------------
    // RESPONSE IDENTIFICATION
    // ------------------------------------------------

    assign response_marker =
        (router_out_data[6][159:158] == OP_CLEAR) &&
        (router_out_data[6][5:0] == RESPONSE_MARKER);

    assign result_valid =
        router_out_valid[6] && response_marker;

    assign result_data =
        router_out_data[6][157:30];

    // ------------------------------------------------
    // ROUTER INPUT CONNECTIONS
    // ------------------------------------------------

    assign router_in_valid[5:0] = network_in_valid;
    assign router_in_data[5:0] = network_in_data;

    assign network_in_ready = router_in_ready[5:0];

    // LOCAL input is reserved for response injection.

    assign router_in_valid[6] =
        (state == INJECT_RESPONSE);

    assign router_in_data[6] = response_packet;

    // ------------------------------------------------
    // ROUTER OUTPUT CONNECTIONS
    // ------------------------------------------------

    assign network_out_valid = router_out_valid[5:0];
    assign network_out_data = router_out_data[5:0];

    assign router_out_ready[5:0] = network_out_ready;

    // LOCAL output:
    // - Requests are accepted when the compute node is idle.
    // - Responses are accepted according to result_ready.

    always @* begin

        if (response_marker)
            router_out_ready[6] = result_ready;
        else
            router_out_ready[6] = (state == IDLE);

    end

    // ------------------------------------------------
    // CARDINAL ROUTER
    // ------------------------------------------------

    AINeuronX_N200_3D_CARDINAL_ROUTER #(
        .DATA_WIDTH(16),
        .VECTOR_LANES(10),
        .COORD_WIDTH(COORD_WIDTH),

        .TILE_X(TILE_X),
        .TILE_Y(TILE_Y),
        .TILE_Z(TILE_Z),

        .CARDINAL_MASK(CARDINAL_MASK)
    ) u_router (
        .clk(clk),
        .rst_n(rst_n),

        .in_valid(router_in_valid),
        .in_ready(router_in_ready),
        .in_data(router_in_data),

        .out_valid(router_out_valid),
        .out_ready(router_out_ready),
        .out_data(router_out_data),

        .route_error(route_error)
    );

    // ------------------------------------------------
    // N200 COMPUTE TILE
    // ------------------------------------------------

    AINeuronX_N200_3D_COMPUTE_TILE #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH),
        .VECTOR_LANES(VECTOR_LANES/2),

        .ROWS(8),
        .COLS(8),
        .K_DIM(8),

        .TILE_X(TILE_X),
        .TILE_Y(TILE_Y),
        .TILE_Z(TILE_Z)
    ) u_compute_tile (
        .clk(clk),
        .rst_n(rst_n),

        .vector_start(vector_start),
        .vector_opcode(vector_opcode),
        .vector_clear_acc(vector_clear_acc),

        .vector_a(vector_a),
        .vector_b(vector_b),

        .vector_result(vector_result),
        .vector_busy(vector_busy),
        .vector_done(vector_done),

        .tensor_load(1'b0),
        .tensor_start(1'b0),

        .matrix_a('0),
        .matrix_b('0),

        .tensor_accumulators(),
        .tensor_valid(),

        .tensor_busy(),
        .tensor_done()
    );

    // ------------------------------------------------
    // COMMAND AND RESPONSE CONTROLLER
    // ------------------------------------------------

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            state <= IDLE;

            command_payload <= '0;
            response_packet <= '0;

        end
        else begin

            case (state)

                // ------------------------------------
                // ACCEPT A REQUEST AT LOCAL PORT
                // ------------------------------------

                IDLE: begin

                    if (
                        router_out_valid[6] &&
                        router_out_ready[6] &&
                        !response_marker
                    ) begin

                        command_payload <=
                            router_out_data[6][159:0];

                        if (
                            router_out_data[6][159:158]
                            == OP_CLEAR
                        )
                            state <= CLEAR_ACCUMULATOR;
                        else
                            state <= COMPUTE_START;

                    end

                end

                // ------------------------------------
                // START VECTOR OPERATION
                // ------------------------------------

                COMPUTE_START: begin
                    state <= COMPUTE_WAIT;
                end

                // ------------------------------------
                // WAIT FOR COMPUTE COMPLETION
                // ------------------------------------

                COMPUTE_WAIT: begin

                    if (vector_done) begin

                        response_packet <= {
                            command_payload[29:22],
                            command_payload[21:14],
                            command_payload[13:6],

                            OP_CLEAR,
                            vector_result,
                            24'b0,
                            RESPONSE_MARKER
                        };

                        state <= INJECT_RESPONSE;

                    end

                end

                // ------------------------------------
                // CLEAR MAC ACCUMULATOR
                // ------------------------------------

                CLEAR_ACCUMULATOR: begin

                    response_packet <= {
                        command_payload[29:22],
                        command_payload[21:14],
                        command_payload[13:6],

                        OP_CLEAR,
                        128'b0,
                        24'b0,
                        RESPONSE_MARKER
                    };

                    state <= INJECT_RESPONSE;

                end

                // ------------------------------------
                // INJECT RESPONSE INTO LOCAL ROUTER
                // ------------------------------------

                INJECT_RESPONSE: begin

                    if (router_in_ready[6]) begin
                        state <= IDLE;
                    end

                end

                default: begin
                    state <= IDLE;
                end

            endcase

        end

    end

`ifndef SYNTHESIS
    initial begin

        if (COORD_WIDTH != 8)
            $fatal(1, "N200 protocol requires COORD_WIDTH=8");

        if (TILE_X < 0 || TILE_X > 255 ||
            TILE_Y < 0 || TILE_Y > 255 ||
            TILE_Z < 0 || TILE_Z > 255)
            $fatal(1, "Invalid compute node coordinates");

    end
`endif

endmodule

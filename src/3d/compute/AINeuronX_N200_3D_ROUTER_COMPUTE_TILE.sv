
`timescale 1ns/1ps

module AINeuronX_N200_3D_ROUTER_COMPUTE_TILE #(
    parameter int COORD_WIDTH = 8,

    parameter int ROUTER_DATA_WIDTH = 16,
    parameter int ROUTER_VECTOR_LANES = 9,

    parameter int TILE_X = 1,
    parameter int TILE_Y = 1,
    parameter int TILE_Z = 1,

    parameter logic [5:0] CARDINAL_MASK = 6'b111111
)(
    input logic clk,
    input logic rst_n,

    // ------------------------------------------------
    // CARDINAL NETWORK INPUTS
    // 0=+X, 1=-X, 2=+Y, 3=-Y, 4=+Z, 5=-Z
    // ------------------------------------------------

    input logic [5:0] network_in_valid,
    output logic [5:0] network_in_ready,

    input logic [5:0][
        (3*COORD_WIDTH +
         ROUTER_DATA_WIDTH*ROUTER_VECTOR_LANES)-1:0
    ] network_in_data,

    // ------------------------------------------------
    // CARDINAL NETWORK OUTPUTS
    // ------------------------------------------------

    output logic [5:0] network_out_valid,
    input logic [5:0] network_out_ready,

    output logic [5:0][
        (3*COORD_WIDTH +
         ROUTER_DATA_WIDTH*ROUTER_VECTOR_LANES)-1:0
    ] network_out_data,

    // ------------------------------------------------
    // COMPUTE RESULT INTERFACE
    // ------------------------------------------------

    output logic result_valid,
    input logic result_ready,

    output logic [4*32-1:0] result_data,

    // Router diagnostics
    output logic [6:0] route_error
);

    // =================================================
    // PACKET FORMAT
    //
    // Router payload: 144 bits
    //
    // payload[143:142] = OPCODE
    // payload[141:78]  = VECTOR A (4 x 16 bits)
    // payload[77:14]   = VECTOR B (4 x 16 bits)
    // payload[13:0]    = RESERVED
    //
    // Packet:
    // {DEST_X, DEST_Y, DEST_Z, PAYLOAD}
    // =================================================

    localparam int COMPUTE_DATA_WIDTH = 16;
    localparam int COMPUTE_ACC_WIDTH  = 32;
    localparam int COMPUTE_LANES      = 4;

    localparam int COMPUTE_ROWS  = 8;
    localparam int COMPUTE_COLS  = 8;
    localparam int COMPUTE_K_DIM = 8;

    localparam int PAYLOAD_WIDTH =
        ROUTER_DATA_WIDTH * ROUTER_VECTOR_LANES;

    localparam int PACKET_WIDTH =
        3*COORD_WIDTH + PAYLOAD_WIDTH;

    localparam logic [1:0] OP_ADD   = 2'b00;
    localparam logic [1:0] OP_MUL   = 2'b01;
    localparam logic [1:0] OP_MAC   = 2'b10;
    localparam logic [1:0] OP_CLEAR = 2'b11;

    // =================================================
    // ROUTER INTERNAL INTERFACE
    // =================================================

    logic [6:0] router_in_valid;
    logic [6:0] router_in_ready;

    logic [6:0][PACKET_WIDTH-1:0] router_in_data;

    logic [6:0] router_out_valid;
    logic [6:0] router_out_ready;

    logic [6:0][PACKET_WIDTH-1:0] router_out_data;

    // =================================================
    // COMPUTE CONTROL
    // =================================================

    typedef enum logic [2:0] {
        IDLE,
        START,
        WAIT_RESULT,
        CLEAR_ACCUMULATOR,
        RESPONSE
    } state_t;

    state_t state;

    logic [PAYLOAD_WIDTH-1:0] command_payload;

    logic compute_packet_ready;

    logic vector_start;
    logic vector_clear_acc;

    logic [1:0] vector_opcode;

    logic [COMPUTE_LANES*COMPUTE_DATA_WIDTH-1:0]
        vector_a;

    logic [COMPUTE_LANES*COMPUTE_DATA_WIDTH-1:0]
        vector_b;

    logic [COMPUTE_LANES*COMPUTE_ACC_WIDTH-1:0]
        vector_result;

    logic vector_busy;
    logic vector_done;

    logic [COMPUTE_ROWS*COMPUTE_K_DIM*
          COMPUTE_DATA_WIDTH-1:0] unused_matrix_a;

    logic [COMPUTE_K_DIM*COMPUTE_COLS*
          COMPUTE_DATA_WIDTH-1:0] unused_matrix_b;

    logic [COMPUTE_ROWS*COMPUTE_COLS*
          COMPUTE_ACC_WIDTH-1:0] unused_tensor_accumulators;

    logic [COMPUTE_ROWS*COMPUTE_COLS-1:0]
        unused_tensor_valid;

    logic unused_tensor_busy;
    logic unused_tensor_done;

    // =================================================
    // ROUTER INPUT CONNECTIONS
    // =================================================

    // Six cardinal inputs are connected to the network.
    assign router_in_valid[5:0] = network_in_valid;
    assign router_in_data[5:0]  = network_in_data;

    assign network_in_ready = router_in_ready[5:0];

    // The external local injection port is unused here.
    assign router_in_valid[6] = 1'b0;
    assign router_in_data[6]  = '0;

    // =================================================
    // ROUTER OUTPUT CONNECTIONS
    // =================================================

    assign network_out_valid = router_out_valid[5:0];
    assign network_out_data  = router_out_data[5:0];

    assign router_out_ready[5:0] = network_out_ready;

    // LOCAL output feeds the Compute Tile command adapter.
    assign router_out_ready[6] = compute_packet_ready;

    assign compute_packet_ready = (state == IDLE);

    // =================================================
    // COMMAND DECODING
    // =================================================

    assign vector_opcode = command_payload[143:142];

    assign vector_a = command_payload[141:78];

    assign vector_b = command_payload[77:14];

    assign vector_start =
        (state == START);

    assign vector_clear_acc =
        (state == CLEAR_ACCUMULATOR);

    assign result_valid =
        (state == RESPONSE);

    // =================================================
    // CARDINAL ROUTER
    // =================================================

    AINeuronX_N200_3D_CARDINAL_ROUTER #(
        .DATA_WIDTH(ROUTER_DATA_WIDTH),
        .VECTOR_LANES(ROUTER_VECTOR_LANES),
        .COORD_WIDTH(COORD_WIDTH),

        .TILE_X(TILE_X),
        .TILE_Y(TILE_Y),
        .TILE_Z(TILE_Z),

        .CARDINAL_MASK(CARDINAL_MASK)
    ) u_cardinal_router (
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

    // =================================================
    // N200 COMPUTE TILE
    // =================================================

    AINeuronX_N200_3D_COMPUTE_TILE #(
        .DATA_WIDTH(COMPUTE_DATA_WIDTH),
        .ACC_WIDTH(COMPUTE_ACC_WIDTH),
        .VECTOR_LANES(COMPUTE_LANES),

        .ROWS(COMPUTE_ROWS),
        .COLS(COMPUTE_COLS),
        .K_DIM(COMPUTE_K_DIM),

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

        // Tensor interface is not controlled by this
        // first network command adapter.
        .tensor_load(1'b0),
        .tensor_start(1'b0),

        .matrix_a(unused_matrix_a),
        .matrix_b(unused_matrix_b),

        .tensor_accumulators(unused_tensor_accumulators),
        .tensor_valid(unused_tensor_valid),

        .tensor_busy(unused_tensor_busy),
        .tensor_done(unused_tensor_done)
    );

    // =================================================
    // COMMAND ADAPTER FSM
    // =================================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            state <= IDLE;

            command_payload <= '0;
            result_data <= '0;

        end
        else begin

            case (state)

                // -------------------------------------
                // Wait for a packet delivered to LOCAL.
                // -------------------------------------

                IDLE: begin

                    if (
                        router_out_valid[6] &&
                        compute_packet_ready
                    ) begin

                        command_payload <=
                            router_out_data[6][PAYLOAD_WIDTH-1:0];

                        if (
                            router_out_data[6][
                                PAYLOAD_WIDTH-1 -: 2
                            ] == OP_CLEAR
                        ) begin

                            state <= CLEAR_ACCUMULATOR;

                        end
                        else begin

                            state <= START;

                        end

                    end

                end

                // -------------------------------------
                // Start vector operation.
                // -------------------------------------

                START: begin
                    state <= WAIT_RESULT;
                end

                // -------------------------------------
                // Wait for Compute Tile completion.
                // -------------------------------------

                WAIT_RESULT: begin

                    if (vector_done) begin

                        result_data <= vector_result;

                        state <= RESPONSE;

                    end

                end

                // -------------------------------------
                // Clear MAC accumulator.
                // -------------------------------------

                CLEAR_ACCUMULATOR: begin

                    result_data <= '0;

                    state <= RESPONSE;

                end

                // -------------------------------------
                // Hold result until consumer accepts it.
                // -------------------------------------

                RESPONSE: begin

                    if (result_ready) begin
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

        if (PAYLOAD_WIDTH != 144)
            $fatal(1, "Integration protocol requires 144-bit payload");

        if (COMPUTE_DATA_WIDTH != 16 ||
            COMPUTE_ACC_WIDTH != 32 ||
            COMPUTE_LANES != 4)
            $fatal(1, "Invalid N200 vector configuration");

        if (TILE_X < 0 || TILE_Y < 0 || TILE_Z < 0)
            $fatal(1, "Invalid tile coordinates");

    end
`endif

endmodule

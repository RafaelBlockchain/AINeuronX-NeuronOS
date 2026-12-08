
`timescale 1ns/1ps

// ============================================================
// AINeuronX N200 3D COMPUTE NODE
//
// One cardinal router + one N200 Compute Tile.
//
// Router payload: 160 bits
// Router lanes:   10 x 16 bits
//
// Compute vector unit:
//   4 lanes x 16 bits
//   4 results x 32 bits = 128 bits
//
// Packet:
//   {DEST_X, DEST_Y, DEST_Z, PAYLOAD}
//
// Command payload:
//   [159:158] = OPCODE
//   [157:94]  = VECTOR A
//   [93:30]   = VECTOR B
//   [29:22]   = SOURCE X
//   [21:14]   = SOURCE Y
//   [13:6]    = SOURCE Z
//   [5:0]     = RESERVED (must be zero)
//
// Response payload:
//   [159:158] = OP_CLEAR (response identifier)
//   [157:30]  = RESULT (4 x 32 bits)
//   [29:6]    = RESERVED
//   [5:0]     = RESPONSE_MARKER
//
// Cardinal ports:
//   0 = +X
//   1 = -X
//   2 = +Y
//   3 = -Y
//   4 = +Z
//   5 = -Z
//   6 = LOCAL
//
// ============================================================

module AINeuronX_N200_3D_COMPUTE_NODE #(
    parameter int COORD_WIDTH = 8,

    parameter int TILE_X = 0,
    parameter int TILE_Y = 0,
    parameter int TILE_Z = 0,

    parameter logic [5:0] CARDINAL_MASK = 6'b111111
)(
    input logic clk,
    input logic rst_n,

    // SIX CARDINAL NETWORK INPUTS

    input logic [5:0] network_in_valid,
    output logic [5:0] network_in_ready,

    input logic [5:0][
        (3*COORD_WIDTH + 160)-1:0
    ] network_in_data,

    // SIX CARDINAL NETWORK OUTPUTS

    output logic [5:0] network_out_valid,
    input logic [5:0] network_out_ready,

    output logic [5:0][
        (3*COORD_WIDTH + 160)-1:0
    ] network_out_data,

    // RESULT INTERFACE

    output logic result_valid,
    input logic result_ready,

    output logic [127:0] result_data,

    // ROUTER DIAGNOSTICS

    output logic [6:0] route_error
);

    // ========================================================
    // CONFIGURATION
    // ========================================================

    localparam int DATA_WIDTH = 16;
    localparam int ACC_WIDTH = 32;

    localparam int COMPUTE_LANES = 4;
    localparam int ROUTER_LANES = 10;

    localparam int PAYLOAD_WIDTH = 160;

    localparam int PACKET_WIDTH =
        (3 * COORD_WIDTH) + PAYLOAD_WIDTH;

    localparam logic [1:0] OP_ADD   = 2'b00;
    localparam logic [1:0] OP_MUL   = 2'b01;
    localparam logic [1:0] OP_MAC   = 2'b10;
    localparam logic [1:0] OP_CLEAR = 2'b11;

    localparam logic [5:0] RESPONSE_MARKER = 6'b101010;

    // ========================================================
    // ROUTER INTERFACE
    // ========================================================

    logic [6:0] router_in_valid;
    logic [6:0] router_in_ready;

    logic [6:0][PACKET_WIDTH-1:0] router_in_data;

    logic [6:0] router_out_valid;
    logic [6:0] router_out_ready;

    logic [6:0][PACKET_WIDTH-1:0] router_out_data;

    // ========================================================
    // COMMAND ADAPTER
    // ========================================================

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
    logic local_response_valid;

    // ========================================================
    // RESULT SKID BUFFER
    // ========================================================

    // Decouples local result delivery from router buffering.
    // A response can be retained here while the router
    // accepts and forwards subsequent packets.

    logic result_pending;
    logic [127:0] result_data_reg;

    // ========================================================
    // TENSOR INTERFACE
    // ========================================================

    // Tensor interface is preserved for a future network
    // command protocol. It is not activated in this stage.

    logic [1023:0] unused_matrix_a;
    logic [1023:0] unused_matrix_b;

    logic [2047:0] unused_tensor_accumulators;
    logic [63:0] unused_tensor_valid;

    logic unused_tensor_busy;
    logic unused_tensor_done;

    assign unused_matrix_a = '0;
    assign unused_matrix_b = '0;

    // ========================================================
    // COMMAND DECODING
    // ========================================================

    assign vector_opcode = command_payload[159:158];

    assign vector_a = command_payload[157:94];

    assign vector_b = command_payload[93:30];

    assign vector_start =
        (state == COMPUTE_START);

    assign vector_clear_acc =
        (state == CLEAR_ACCUMULATOR);

    // ========================================================
    // RESPONSE IDENTIFICATION
    // ========================================================

    // Response packets use OP_CLEAR plus the reserved marker.
    // Command packets must keep payload[5:0] equal to zero.

    assign response_marker =
        (router_out_data[6][159:158] == OP_CLEAR) &&
        (router_out_data[6][5:0] == RESPONSE_MARKER);

    assign local_response_valid =
        router_out_valid[6] && response_marker;

    // Result interface is driven by the independent buffer.

    assign result_valid = result_pending;

    assign result_data = result_data_reg;

    // ========================================================
    // ROUTER INPUT CONNECTIONS
    // ========================================================

    // Six cardinal inputs connect directly to the network.

    assign router_in_valid[5:0] = network_in_valid;

    assign router_in_data[5:0] = network_in_data;

    assign network_in_ready = router_in_ready[5:0];

    // LOCAL input is used exclusively for response injection.

    assign router_in_valid[6] =
        (state == INJECT_RESPONSE);

    assign router_in_data[6] = response_packet;

    // ========================================================
    // ROUTER OUTPUT CONNECTIONS
    // ========================================================

    assign network_out_valid = router_out_valid[5:0];

    assign network_out_data = router_out_data[5:0];

    assign router_out_ready[5:0] = network_out_ready;

    // LOCAL output:
    //
    // Incoming command:
    //   accepted only when compute node is IDLE.
    //
    // Incoming response:
    //   accepted when the result buffer is empty,
    //   or when its current result is being consumed.
    //
    // This permits simultaneous result consumption
    // and capture of a new response.

    assign router_out_ready[6] =
        response_marker
            ? (!result_pending || result_ready)
            : (state == IDLE);

    // ========================================================
    // CARDINAL ROUTER
    // ========================================================

    AINeuronX_N200_3D_CARDINAL_ROUTER #(
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(ROUTER_LANES),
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

    // ========================================================
    // N200 COMPUTE TILE
    // ========================================================

    AINeuronX_N200_3D_COMPUTE_TILE #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH),

        .VECTOR_LANES(COMPUTE_LANES),

        .ROWS(8),
        .COLS(8),
        .K_DIM(8),

        .TILE_X(TILE_X),
        .TILE_Y(TILE_Y),
        .TILE_Z(TILE_Z)
    ) u_compute_tile (
        .clk(clk),
        .rst_n(rst_n),

        // Vector interface
        .vector_start(vector_start),
        .vector_opcode(vector_opcode),
        .vector_clear_acc(vector_clear_acc),

        .vector_a(vector_a),
        .vector_b(vector_b),

        .vector_result(vector_result),
        .vector_busy(vector_busy),
        .vector_done(vector_done),

        // Tensor interface reserved for a later stage
        .tensor_load(1'b0),
        .tensor_start(1'b0),

        .matrix_a(unused_matrix_a),
        .matrix_b(unused_matrix_b),

        .tensor_accumulators(unused_tensor_accumulators),
        .tensor_valid(unused_tensor_valid),

        .tensor_busy(unused_tensor_busy),
        .tensor_done(unused_tensor_done)
    );

    // ========================================================
    // RESULT BUFFER CONTROLLER
    // ========================================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            result_pending <= 1'b0;
            result_data_reg <= '0;

        end
        else begin

            // Capture a response when the buffer is empty
            // or when its previous result is consumed.

            if (
                local_response_valid &&
                router_out_ready[6]
            ) begin

                result_pending <= 1'b1;

                result_data_reg <=
                    router_out_data[6][157:30];

            end
            else if (
                result_pending &&
                result_ready
            ) begin

                result_pending <= 1'b0;

            end

        end

    end

    // ========================================================
    // COMMAND AND RESPONSE CONTROLLER
    // ========================================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            state <= IDLE;

            command_payload <= '0;

            response_packet <= '0;

        end
        else begin

            case (state)

                // --------------------------------------------
                // IDLE
                // Accept a command delivered to LOCAL.
                // --------------------------------------------

                IDLE: begin

                    if (
                        router_out_valid[6] &&
                        router_out_ready[6] &&
                        !response_marker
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

                            state <= COMPUTE_START;

                        end

                    end

                end

                // --------------------------------------------
                // COMPUTE_START
                // Start one vector operation.
                // --------------------------------------------

                COMPUTE_START: begin

                    state <= COMPUTE_WAIT;

                end

                // --------------------------------------------
                // COMPUTE_WAIT
                // Wait for vector unit completion.
                // --------------------------------------------

                COMPUTE_WAIT: begin

                    if (vector_done) begin

                        response_packet <= {

                            // Destination = original source.
                            command_payload[29:22],
                            command_payload[21:14],
                            command_payload[13:6],

                            // Response opcode.
                            OP_CLEAR,

                            // 128-bit computation result.
                            vector_result,

                            // Reserved response field.
                            24'b0,

                            // Response identification marker.
                            RESPONSE_MARKER

                        };

                        state <= INJECT_RESPONSE;

                    end

                end

                // --------------------------------------------
                // CLEAR_ACCUMULATOR
                // Clear vector MAC accumulator.
                // --------------------------------------------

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

                // --------------------------------------------
                // INJECT_RESPONSE
                // Inject response into LOCAL router input.
                // --------------------------------------------

                INJECT_RESPONSE: begin

                    if (router_in_ready[6]) begin

                        state <= IDLE;

                    end

                end

                // --------------------------------------------
                // DEFAULT
                // --------------------------------------------

                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

    // ========================================================
    // CONFIGURATION CHECKS
    // ========================================================

`ifndef SYNTHESIS

    initial begin

        if (COORD_WIDTH != 8)
            $fatal(1, "N200 protocol requires COORD_WIDTH=8");

        if (PAYLOAD_WIDTH != 160)
            $fatal(1, "N200 protocol requires 160-bit payload");

        if (ROUTER_LANES != 10)
            $fatal(1, "Router requires ten 16-bit lanes");

        if (COMPUTE_LANES != 4)
            $fatal(1, "Compute Tile requires four vector lanes");

        if (
            TILE_X < 0 || TILE_X > 255 ||
            TILE_Y < 0 || TILE_Y > 255 ||
            TILE_Z < 0 || TILE_Z > 255
        )
            $fatal(1, "Invalid compute node coordinates");

    end

`endif

endmodule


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
// Regional Drain:
//   - Blocks new packets addressed to this node.
//   - Allows transit traffic to continue.
//   - Allows previously buffered local commands to execute.
//   - Waits for adapter, vector and tensor activity to finish.
//
// ============================================================

module AINeuronX_N200_3D_COMPUTE_NODE #(
    parameter int COORD_WIDTH = 8,

    parameter int TILE_X = 0,
    parameter int TILE_Y = 0,
    parameter int TILE_Z = 0,

    parameter logic [5:0] CARDINAL_MASK = 6'b111111,

    // Backward-compatible default.
    // Existing mesh instances remain operational until
    // Regional Drain is explicitly enabled.
    parameter bit ENABLE_REGIONAL_DRAIN = 1'b0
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

    output logic [6:0] route_error,

    // REGIONAL DRAIN INTERFACE

    input logic drain_request,
    input logic drain_release,

    output logic drain_active,
    output logic drain_complete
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

    localparam logic [COORD_WIDTH-1:0] NODE_X = TILE_X;
    localparam logic [COORD_WIDTH-1:0] NODE_Y = TILE_Y;
    localparam logic [COORD_WIDTH-1:0] NODE_Z = TILE_Z;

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
    // REGIONAL DRAIN CONTROL
    // ========================================================

    logic drain_request_effective;
    logic drain_release_effective;

    logic regional_issue_block;

    logic adapter_idle;
    logic pending_local_command;

    logic [5:0] block_incoming_local;

    // Tensor activity signals.
    // Declared before the Regional Drain controller instance.

    logic unused_tensor_busy;
    logic unused_tensor_done;

    // Drain inputs are disabled by default.
    // This preserves compatibility with existing instances
    // that do not yet connect the Regional Drain interface.

    assign drain_request_effective =
        ENABLE_REGIONAL_DRAIN
            ? drain_request
            : 1'b0;

    assign drain_release_effective =
        ENABLE_REGIONAL_DRAIN
            ? drain_release
            : 1'b0;

    // A command is pending only when a valid non-response
    // packet is already present at the local router output.

    assign pending_local_command =
        router_out_valid[6] && !response_marker;

    // The adapter is idle only when its FSM is IDLE
    // and no local command is waiting to be accepted.

    assign adapter_idle =
        (state == IDLE) &&
        !pending_local_command;

    // Block only packets addressed to this Compute Node.
    // Packets addressed to other nodes remain routable.

    // Generate one statically indexed comparison per
    // cardinal input. This avoids variable indexing of
    // packed multidimensional arrays in Icarus Verilog.

    generate
        for (genvar i = 0; i < 6; i++) begin : gen_regional_drain_input_filter

            assign block_incoming_local[i] =
                regional_issue_block &&
                (network_in_data[i][PACKET_WIDTH-1 -: COORD_WIDTH] == NODE_X) &&
                (network_in_data[i][PACKET_WIDTH-COORD_WIDTH-1 -: COORD_WIDTH] == NODE_Y) &&
                (network_in_data[i][PAYLOAD_WIDTH+COORD_WIDTH-1 -: COORD_WIDTH] == NODE_Z);

        end
    endgenerate

    // Regional Drain controller.
    // This controller is instantiated in every Compute Node.

    n200_regional_drain_ctrl u_regional_drain_ctrl (

        .clk(clk),
        .rst_n(rst_n),

        .drain_request(drain_request_effective),
        .drain_release(drain_release_effective),

        .adapter_idle(adapter_idle),
        .vector_busy(vector_busy),
        .tensor_busy(unused_tensor_busy),

        .issue_block(regional_issue_block),
        .drain_active(drain_active),
        .drain_complete(drain_complete)

    );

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

    // Six cardinal inputs connect to the network.
    //
    // During Regional Drain, only packets addressed to this
    // node are blocked. Transit packets remain enabled.

    assign router_in_valid[5:0] =
        network_in_valid & ~block_incoming_local;

    assign router_in_data[5:0] = network_in_data;

    assign network_in_ready =
        router_in_ready[5:0] & ~block_incoming_local;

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
    // Incoming response:
    //   accepted when the result buffer is empty,
    //   or when its current result is being consumed.
    //
    // Incoming command:
    //   accepted when the adapter is IDLE.
    //
    // During Regional Drain, a command already buffered
    // locally is still accepted and executed.
    //
    // New packets addressed to this node are blocked at
    // the cardinal inputs, not at the local output.

    assign router_out_ready[6] =
        response_marker
            ? (!result_pending || result_ready)
            : (
                (state == IDLE) &&
                (!regional_issue_block || pending_local_command)
              );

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

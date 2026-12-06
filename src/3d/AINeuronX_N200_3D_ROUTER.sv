
`timescale 1ns/1ps

// ============================================================
// AINeuronX N200 3D ROUTER
// ============================================================
// 26-neighbor 3D routing architecture.
//
// Ports:
//   0  = +X
//   1  = -X
//   2  = +Y
//   3  = -Y
//   4  = +Z
//   5  = -Z
//
//   6..17  = 12 edge directions
//   18..25 = 8 corner directions
//   26     = LOCAL
//
// Packet format:
//   { DEST_X, DEST_Y, DEST_Z, PAYLOAD }
//
// Default payload:
//   DATA_WIDTH * VECTOR_LANES = 64 bits
//
// Flow control:
//   valid / ready
//
// Buffering:
//   One packet per input port
//
// Arbitration:
//   Independent round-robin per output port
//
// ============================================================

module AINeuronX_N200_3D_ROUTER #(
    parameter int DATA_WIDTH   = 16,
    parameter int VECTOR_LANES = 4,
    parameter int COORD_WIDTH  = 8,

    parameter int TILE_X = 0,
    parameter int TILE_Y = 0,
    parameter int TILE_Z = 0
)(
    input logic clk,
    input logic rst_n,

    // --------------------------------------------------------
    // INPUT CHANNELS
    // --------------------------------------------------------

    input  logic [26:0] in_valid,
    output logic [26:0] in_ready,

    input  logic [
        26:0
    ][
        (3*COORD_WIDTH + DATA_WIDTH*VECTOR_LANES)-1:0
    ] in_data,

    // --------------------------------------------------------
    // OUTPUT CHANNELS
    // --------------------------------------------------------

    output logic [26:0] out_valid,
    input  logic [26:0] out_ready,

    output logic [
        26:0
    ][
        (3*COORD_WIDTH + DATA_WIDTH*VECTOR_LANES)-1:0
    ] out_data

);

    // --------------------------------------------------------
    // PARAMETERS
    // --------------------------------------------------------

    localparam int PAYLOAD_WIDTH =
        DATA_WIDTH * VECTOR_LANES;

    localparam int PACKET_WIDTH =
        (3 * COORD_WIDTH) + PAYLOAD_WIDTH;

    localparam int PORTS = 27;

    localparam int LOCAL_PORT = 26;

    // --------------------------------------------------------
    // INPUT BUFFERS
    // --------------------------------------------------------

    logic [PORTS-1:0] buffer_valid;

    logic [PORTS-1:0][PACKET_WIDTH-1:0]
        buffer_data;

    logic [PORTS-1:0][4:0]
        route_sel;

    // --------------------------------------------------------
    // ARBITRATION
    // --------------------------------------------------------

    logic [PORTS-1:0][4:0]
        rr_pointer;

    logic [PORTS-1:0]
        buffer_pop;

    logic [PORTS-1:0]
        grant_valid;

    logic [PORTS-1:0][4:0]
        grant_input;

    // --------------------------------------------------------
    // DESTINATION ROUTING FUNCTION
    // --------------------------------------------------------

    function automatic integer route_index(
        input integer dx,
        input integer dy,
        input integer dz
    );

        begin

            // LOCAL DESTINATION

            if ((dx == 0) &&
                (dy == 0) &&
                (dz == 0)) begin

                route_index = LOCAL_PORT;

            end

            // CORNER ROUTING: 8 DIRECTIONS

            else if ((dx != 0) &&
                     (dy != 0) &&
                     (dz != 0)) begin

                case ({
                    (dx > 0),
                    (dy > 0),
                    (dz > 0)
                })

                    3'b000: route_index = 25;
                    3'b001: route_index = 24;
                    3'b010: route_index = 23;
                    3'b011: route_index = 22;
                    3'b100: route_index = 21;
                    3'b101: route_index = 20;
                    3'b110: route_index = 19;
                    3'b111: route_index = 18;

                    default: route_index = LOCAL_PORT;

                endcase

            end

            // EDGE ROUTING: X/Y

            else if ((dx != 0) && (dy != 0)) begin

                if ((dx > 0) && (dy > 0))
                    route_index = 6;
                else if ((dx > 0) && (dy < 0))
                    route_index = 7;
                else if ((dx < 0) && (dy > 0))
                    route_index = 8;
                else
                    route_index = 9;

            end

            // EDGE ROUTING: X/Z

            else if ((dx != 0) && (dz != 0)) begin

                if ((dx > 0) && (dz > 0))
                    route_index = 10;
                else if ((dx > 0) && (dz < 0))
                    route_index = 11;
                else if ((dx < 0) && (dz > 0))
                    route_index = 12;
                else
                    route_index = 13;

            end

            // EDGE ROUTING: Y/Z

            else if ((dy != 0) && (dz != 0)) begin

                if ((dy > 0) && (dz > 0))
                    route_index = 14;
                else if ((dy > 0) && (dz < 0))
                    route_index = 15;
                else if ((dy < 0) && (dz > 0))
                    route_index = 16;
                else
                    route_index = 17;

            end

            // FACE ROUTING: X

            else if (dx != 0) begin

                route_index = (dx > 0) ? 0 : 1;

            end

            // FACE ROUTING: Y

            else if (dy != 0) begin

                route_index = (dy > 0) ? 2 : 3;

            end

            // FACE ROUTING: Z

            else if (dz != 0) begin

                route_index = (dz > 0) ? 4 : 5;

            end

            else begin

                route_index = LOCAL_PORT;

            end

        end

    endfunction

    // --------------------------------------------------------
    // ROUTING AND OUTPUT ARBITRATION
    // --------------------------------------------------------

    integer dx;
    integer dy;
    integer dz;

    integer candidate;

    logic found;

    always_comb begin

        // DEFAULT OUTPUTS

        out_valid = '0;
        out_data  = '0;

        in_ready  = '0;

        buffer_pop = '0;

        grant_valid = '0;
        grant_input = '0;

        // ----------------------------------------------------
        // CALCULATE ROUTE FOR EVERY BUFFERED INPUT
        // ----------------------------------------------------

        for (int i = 0; i < PORTS; i++) begin

            dx = 0;
            dy = 0;
            dz = 0;

            if (buffer_data[i][PACKET_WIDTH-1 -: COORD_WIDTH]
                > TILE_X)
                dx = 1;

            else if (
                buffer_data[i][PACKET_WIDTH-1 -: COORD_WIDTH]
                < TILE_X
            )
                dx = -1;

            if (
                buffer_data[i][PACKET_WIDTH-COORD_WIDTH-1 -: COORD_WIDTH]
                > TILE_Y
            )
                dy = 1;

            else if (
                buffer_data[i][PACKET_WIDTH-COORD_WIDTH-1 -: COORD_WIDTH]
                < TILE_Y
            )
                dy = -1;

            if (
                buffer_data[i][PAYLOAD_WIDTH+COORD_WIDTH-1 -: COORD_WIDTH]
                > TILE_Z
            )
                dz = 1;

            else if (
                buffer_data[i][PAYLOAD_WIDTH+COORD_WIDTH-1 -: COORD_WIDTH]
                < TILE_Z
            )
                dz = -1;

            route_sel[i] = route_index(dx, dy, dz);

        end

        // ----------------------------------------------------
        // INDEPENDENT ROUND-ROBIN ARBITRATION
        // ----------------------------------------------------

        for (int o = 0; o < PORTS; o++) begin

            found = 1'b0;

            for (int offset = 0;
                 offset < PORTS;
                 offset++) begin

                candidate =
                    rr_pointer[o] + offset;

                if (candidate >= PORTS)
                    candidate = candidate - PORTS;

                if (!found &&
                    buffer_valid[candidate] &&
                    route_sel[candidate] == o) begin

                    found = 1'b1;

                    grant_valid[o] = 1'b1;

                    grant_input[o] = candidate;

                    out_valid[o] = 1'b1;

                    out_data[o] =
                        buffer_data[candidate];

                end

            end

        end

        // ----------------------------------------------------
        // BUFFER CONSUMPTION AND BACKPRESSURE
        // ----------------------------------------------------

        for (int o = 0; o < PORTS; o++) begin

            if (grant_valid[o] && out_ready[o]) begin

                buffer_pop[grant_input[o]] = 1'b1;

            end

        end

        // An occupied input buffer can accept a replacement
        // in the same cycle in which its packet is consumed.

        for (int i = 0; i < PORTS; i++) begin

            in_ready[i] =
                !buffer_valid[i] || buffer_pop[i];

        end

    end

    // --------------------------------------------------------
    // SEQUENTIAL BUFFER MANAGEMENT
    // --------------------------------------------------------

    always_ff @(posedge clk) begin

        if (!rst_n) begin

            buffer_valid <= '0;

            buffer_data <= '0;

            rr_pointer <= '0;

        end

        else begin

            // INPUT BUFFER UPDATE

            for (int i = 0; i < PORTS; i++) begin

                if (in_ready[i]) begin

                    if (in_valid[i]) begin

                        buffer_valid[i] <= 1'b1;

                        buffer_data[i] <= in_data[i];

                    end

                    else begin

                        buffer_valid[i] <= 1'b0;

                    end

                end

            end

            // ROUND-ROBIN POINTER UPDATE

            for (int o = 0; o < PORTS; o++) begin

                if (grant_valid[o] && out_ready[o]) begin

                    if (grant_input[o] == PORTS-1)

                        rr_pointer[o] <= '0;

                    else

                        rr_pointer[o] <=
                            grant_input[o] + 1'b1;

                end

            end

        end

    end

endmodule

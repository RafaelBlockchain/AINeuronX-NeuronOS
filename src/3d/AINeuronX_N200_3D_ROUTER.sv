
`timescale 1ns/1ps

// ============================================================
// AINeuronX N200 3D ROUTER V2
// ============================================================
// Architecture:
//   - 26 directional ports + 1 local port
//   - Deterministic XYZ dimension-order routing
//   - Configurable neighbor connectivity
//   - One-entry input buffers
//   - Independent round-robin output arbitration
//   - Valid/ready flow control
//   - Backpressure support
//
// Routing policy:
//   X dimension first
//   Y dimension second
//   Z dimension third
//
// Physical face ports:
//   0 = +X
//   1 = -X
//   2 = +Y
//   3 = -Y
//   4 = +Z
//   5 = -Z
//
// Reserved diagonal ports:
//   6..25
//
//   Diagonal links are retained in the interface but are
//   not selected by the XYZ routing algorithm.
//
// Port 26:
//   LOCAL
//
// Packet format:
//   { DEST_X, DEST_Y, DEST_Z, PAYLOAD }
//
// ============================================================

module AINeuronX_N200_3D_ROUTER #(
    parameter int DATA_WIDTH   = 16,
    parameter int VECTOR_LANES = 4,
    parameter int COORD_WIDTH  = 8,

    parameter int TILE_X = 0,
    parameter int TILE_Y = 0,
    parameter int TILE_Z = 0,

    // Bit mapping:
    // 0 +X, 1 -X, 2 +Y, 3 -Y, 4 +Z, 5 -Z
    // 6..25 reserved for diagonal directions.
    //
    // Default enables all 26 directional ports.
    // Boundary routers must override this mask.
    parameter logic [25:0] NEIGHBOR_MASK = 26'h03FFFFFF
)(
    input logic clk,
    input logic rst_n,

    // --------------------------------------------------------
    // INPUT CHANNELS
    // --------------------------------------------------------

    input  logic [26:0] in_valid,
    output logic [26:0] in_ready,

    input logic [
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

    localparam logic [COORD_WIDTH-1:0] LOCAL_X = TILE_X;
    localparam logic [COORD_WIDTH-1:0] LOCAL_Y = TILE_Y;
    localparam logic [COORD_WIDTH-1:0] LOCAL_Z = TILE_Z;

    // --------------------------------------------------------
    // INPUT BUFFERS
    // --------------------------------------------------------

    logic [PORTS-1:0] buffer_valid;

    logic [PORTS-1:0][PACKET_WIDTH-1:0]
        buffer_data;

    // --------------------------------------------------------
    // ROUTING CONTROL
    // --------------------------------------------------------

    logic [PORTS-1:0][4:0] route_sel;
    logic [PORTS-1:0] route_valid;

    // --------------------------------------------------------
    // ARBITRATION CONTROL
    // --------------------------------------------------------

    logic [PORTS-1:0][4:0] rr_pointer;

    logic [PORTS-1:0] buffer_pop;

    logic [PORTS-1:0] grant_valid;

    logic [PORTS-1:0][4:0] grant_input;

    integer candidate;
    logic found;

    // --------------------------------------------------------
    // XYZ ROUTING FUNCTION
    // --------------------------------------------------------
    // Returns:
    //   0..5  = face output
    //   26    = local output
    //
    // Fixed dimension order guarantees that routes do not
    // move backwards to an already completed dimension.
    //
    // This policy assumes a regular, non-wrapping mesh.
    // --------------------------------------------------------

    function automatic logic [4:0] route_xyz(
        input logic [COORD_WIDTH-1:0] dest_x,
        input logic [COORD_WIDTH-1:0] dest_y,
        input logic [COORD_WIDTH-1:0] dest_z
    );

        begin

            if (dest_x > LOCAL_X)
                route_xyz = 5'd0;

            else if (dest_x < LOCAL_X)
                route_xyz = 5'd1;

            else if (dest_y > LOCAL_Y)
                route_xyz = 5'd2;

            else if (dest_y < LOCAL_Y)
                route_xyz = 5'd3;

            else if (dest_z > LOCAL_Z)
                route_xyz = 5'd4;

            else if (dest_z < LOCAL_Z)
                route_xyz = 5'd5;

            else
                route_xyz = 5'd26;

        end

    endfunction

    // --------------------------------------------------------
    // COMBINATIONAL ROUTING AND ARBITRATION
    // --------------------------------------------------------

    always_comb begin

        // DEFAULT VALUES

        out_valid = '0;
        out_data = '0;

        in_ready = '0;

        buffer_pop = '0;

        grant_valid = '0;
        grant_input = '0;

        route_sel = '0;
        route_valid = '0;

        // ----------------------------------------------------
        // DESTINATION EXTRACTION AND ROUTE CALCULATION
        // ----------------------------------------------------

        for (int i = 0; i < PORTS; i++) begin

            route_sel[i] = route_xyz(
                buffer_data[i][PACKET_WIDTH-1 -: COORD_WIDTH],

                buffer_data[i][
                    PACKET_WIDTH-COORD_WIDTH-1
                    -: COORD_WIDTH
                ],

                buffer_data[i][
                    PAYLOAD_WIDTH+COORD_WIDTH-1
                    -: COORD_WIDTH
                ]
            );

            // Local destination is always available.
            if (route_sel[i] == LOCAL_PORT) begin

                route_valid[i] = 1'b1;

            end

            // Directional output must exist.
            else if (
                route_sel[i] < 6 &&
                NEIGHBOR_MASK[route_sel[i]]
            ) begin

                route_valid[i] = 1'b1;

            end

        end

        // ----------------------------------------------------
        // INDEPENDENT ROUND-ROBIN ARBITRATION
        // ----------------------------------------------------

        for (int o = 0; o < PORTS; o++) begin

            found = 1'b0;

            for (
                int offset = 0;
                offset < PORTS;
                offset++
            ) begin

                candidate = rr_pointer[o] + offset;

                if (candidate >= PORTS)
                    candidate = candidate - PORTS;

                if (
                    !found &&
                    buffer_valid[candidate] &&
                    route_valid[candidate] &&
                    route_sel[candidate] == o
                ) begin

                    found = 1'b1;

                    grant_valid[o] = 1'b1;

                    grant_input[o] = candidate;

                    out_valid[o] = 1'b1;

                    out_data[o] = buffer_data[candidate];

                end

            end

        end

        // ----------------------------------------------------
        // BUFFER CONSUMPTION
        // ----------------------------------------------------

        for (int o = 0; o < PORTS; o++) begin

            if (grant_valid[o] && out_ready[o]) begin

                buffer_pop[grant_input[o]] = 1'b1;

            end

        end

        // ----------------------------------------------------
        // INPUT BACKPRESSURE
        // ----------------------------------------------------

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

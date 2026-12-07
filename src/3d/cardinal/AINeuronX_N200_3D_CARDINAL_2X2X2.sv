
`timescale 1ns/1ps

// ============================================================
// AINeuronX N200 3D CARDINAL MESH 2x2x2
// ============================================================
//
// Eight independent cardinal routers.
//
// Router ID:
//   ID = X + 2*Y + 4*Z
//
// Cardinal port mapping:
//   0 = +X
//   1 = -X
//   2 = +Y
//   3 = -Y
//   4 = +Z
//   5 = -Z
//   6 = LOCAL
//
// CARDINAL_MASK mapping:
//   bit 0 = +X
//   bit 1 = -X
//   bit 2 = +Y
//   bit 3 = -Y
//   bit 4 = +Z
//   bit 5 = -Z
//
// Topology:
//   8 routers
//   12 bidirectional physical links
//   6 cardinal ports per router
//   1 local port per router
//   No diagonal connections
//
// Packet:
//   {DEST_X, DEST_Y, DEST_Z, PAYLOAD}
// ============================================================

module AINeuronX_N200_3D_CARDINAL_2X2X2 #(
    parameter int DATA_WIDTH   = 16,
    parameter int VECTOR_LANES = 4,
    parameter int COORD_WIDTH  = 8
)(
    input logic clk,
    input logic rst_n,

    // --------------------------------------------------------
    // LOCAL INJECTION: one interface per router
    // --------------------------------------------------------

    input logic [7:0] local_in_valid,
    output logic [7:0] local_in_ready,

    input logic [7:0][
        (3*COORD_WIDTH + DATA_WIDTH*VECTOR_LANES)-1:0
    ] local_in_data,

    // --------------------------------------------------------
    // LOCAL EJECTION: one interface per router
    // --------------------------------------------------------

    output logic [7:0] local_out_valid,
    input logic [7:0] local_out_ready,

    output logic [7:0][
        (3*COORD_WIDTH + DATA_WIDTH*VECTOR_LANES)-1:0
    ] local_out_data
);

    localparam int PAYLOAD_WIDTH =
        DATA_WIDTH * VECTOR_LANES;

    localparam int PACKET_WIDTH =
        (3 * COORD_WIDTH) + PAYLOAD_WIDTH;

    localparam int ROUTERS = 8;
    localparam int PORTS   = 7;

    // --------------------------------------------------------
    // INTERNAL ROUTER INTERFACES
    // --------------------------------------------------------

    logic [7:0][6:0] router_in_valid;
    logic [7:0][6:0] router_in_ready;

    logic [7:0][6:0][PACKET_WIDTH-1:0]
        router_in_data;

    logic [7:0][6:0] router_out_valid;
    logic [7:0][6:0] router_out_ready;

    logic [7:0][6:0][PACKET_WIDTH-1:0]
        router_out_data;

    // Internal route-error monitoring.
    // One 7-bit error vector per router.

    logic [7:0][6:0] router_route_error;

    // --------------------------------------------------------
    // ROUTER GENERATION
    // --------------------------------------------------------

    genvar R;

    generate

        for (R = 0; R < ROUTERS; R = R + 1) begin : GEN_ROUTER

            localparam int X = R % 2;
            localparam int Y = (R / 2) % 2;
            localparam int Z = R / 4;

            // ------------------------------------------------
            // CORRECT CARDINAL MASK
            //
            // Router parameter bit mapping:
            // [0] +X
            // [1] -X
            // [2] +Y
            // [3] -Y
            // [4] +Z
            // [5] -Z
            //
            // A direction is enabled only when a neighbor
            // exists in that direction.
            // ------------------------------------------------

            localparam logic [5:0] CARDINAL_MASK = {
                (Z < 1),  // bit 5: -Z
                (Z > 0),  // bit 4: +Z
                (Y < 1),  // bit 3: -Y
                (Y > 0),  // bit 2: +Y
                (X < 1),  // bit 1: -X
                (X > 0)   // bit 0: +X
            };

            AINeuronX_N200_3D_CARDINAL_ROUTER #(
                .DATA_WIDTH(DATA_WIDTH),
                .VECTOR_LANES(VECTOR_LANES),
                .COORD_WIDTH(COORD_WIDTH),

                .TILE_X(X),
                .TILE_Y(Y),
                .TILE_Z(Z),

                .CARDINAL_MASK(CARDINAL_MASK)
            ) router_inst (

                .clk(clk),
                .rst_n(rst_n),

                .in_valid(router_in_valid[R]),
                .in_ready(router_in_ready[R]),
                .in_data(router_in_data[R]),

                .out_valid(router_out_valid[R]),
                .out_ready(router_out_ready[R]),
                .out_data(router_out_data[R]),

                .route_error(router_route_error[R])
            );

            // ------------------------------------------------
            // LOCAL PORT: PORT 6
            // ------------------------------------------------

            assign router_in_valid[R][6] =
                local_in_valid[R];

            assign router_in_data[R][6] =
                local_in_data[R];

            assign local_in_ready[R] =
                router_in_ready[R][6];

            assign local_out_valid[R] =
                router_out_valid[R][6];

            assign local_out_data[R] =
                router_out_data[R][6];

            assign router_out_ready[R][6] =
                local_out_ready[R];

            // ------------------------------------------------
            // +X PORT: PORT 0
            // ------------------------------------------------

            if (X == 0) begin : GEN_POS_X_LINK

                assign router_in_valid[R][0] =
                    router_out_valid[R+1][1];

                assign router_in_data[R][0] =
                    router_out_data[R+1][1];

                assign router_out_ready[R][0] =
                    router_in_ready[R+1][1];

            end
            else begin : GEN_POS_X_BOUNDARY

                assign router_in_valid[R][0] = 1'b0;
                assign router_in_data[R][0]  = '0;
                assign router_out_ready[R][0] = 1'b0;

            end

            // ------------------------------------------------
            // -X PORT: PORT 1
            // ------------------------------------------------

            if (X == 1) begin : GEN_NEG_X_LINK

                assign router_in_valid[R][1] =
                    router_out_valid[R-1][0];

                assign router_in_data[R][1] =
                    router_out_data[R-1][0];

                assign router_out_ready[R][1] =
                    router_in_ready[R-1][0];

            end
            else begin : GEN_NEG_X_BOUNDARY

                assign router_in_valid[R][1] = 1'b0;
                assign router_in_data[R][1]  = '0;
                assign router_out_ready[R][1] = 1'b0;

            end

            // ------------------------------------------------
            // +Y PORT: PORT 2
            // ------------------------------------------------

            if (Y == 0) begin : GEN_POS_Y_LINK

                assign router_in_valid[R][2] =
                    router_out_valid[R+2][3];

                assign router_in_data[R][2] =
                    router_out_data[R+2][3];

                assign router_out_ready[R][2] =
                    router_in_ready[R+2][3];

            end
            else begin : GEN_POS_Y_BOUNDARY

                assign router_in_valid[R][2] = 1'b0;
                assign router_in_data[R][2]  = '0;
                assign router_out_ready[R][2] = 1'b0;

            end

            // ------------------------------------------------
            // -Y PORT: PORT 3
            // ------------------------------------------------

            if (Y == 1) begin : GEN_NEG_Y_LINK

                assign router_in_valid[R][3] =
                    router_out_valid[R-2][2];

                assign router_in_data[R][3] =
                    router_out_data[R-2][2];

                assign router_out_ready[R][3] =
                    router_in_ready[R-2][2];

            end
            else begin : GEN_NEG_Y_BOUNDARY

                assign router_in_valid[R][3] = 1'b0;
                assign router_in_data[R][3]  = '0;
                assign router_out_ready[R][3] = 1'b0;

            end

            // ------------------------------------------------
            // +Z PORT: PORT 4
            // ------------------------------------------------

            if (Z == 0) begin : GEN_POS_Z_LINK

                assign router_in_valid[R][4] =
                    router_out_valid[R+4][5];

                assign router_in_data[R][4] =
                    router_out_data[R+4][5];

                assign router_out_ready[R][4] =
                    router_in_ready[R+4][5];

            end
            else begin : GEN_POS_Z_BOUNDARY

                assign router_in_valid[R][4] = 1'b0;
                assign router_in_data[R][4]  = '0;
                assign router_out_ready[R][4] = 1'b0;

            end

            // ------------------------------------------------
            // -Z PORT: PORT 5
            // ------------------------------------------------

            if (Z == 1) begin : GEN_NEG_Z_LINK

                assign router_in_valid[R][5] =
                    router_out_valid[R-4][4];

                assign router_in_data[R][5] =
                    router_out_data[R-4][4];

                assign router_out_ready[R][5] =
                    router_in_ready[R-4][4];

            end
            else begin : GEN_NEG_Z_BOUNDARY

                assign router_in_valid[R][5] = 1'b0;
                assign router_in_data[R][5]  = '0;
                assign router_out_ready[R][5] = 1'b0;

            end

        end

    endgenerate

endmodule

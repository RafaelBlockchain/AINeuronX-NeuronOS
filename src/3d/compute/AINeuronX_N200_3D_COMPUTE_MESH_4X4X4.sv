
`timescale 1ns/1ps

// ============================================================
// AINeuronX N200 3D COMPUTE MESH 4X4X4
//
// 64 independent N200 Compute Nodes.
//
// Topology:
//   Dimensions:       4 x 4 x 4
//   Compute nodes:    64
//   Cardinal ports:   6 per node
//   Local port:       Internal to each Compute Node
//   Physical links:   144 bidirectional links
//   Routing:          XYZ dimension-order routing
//
// Each Compute Node contains:
//   - One N200 Cardinal Router
//   - One N200 Compute Tile
//   - One 8x8 systolic tensor array
//   - One four-lane vector unit
//
// Network:
//   +X, -X, +Y, -Y, +Z, -Z
//   No diagonal connections.
//
// HOST INTERFACE:
//   The X=0 face exposes 16 command injection channels.
//   Each channel corresponds to one source node:
//
//       HOST_ID = Y + (4 * Z)
//
//   Host source coordinates must be:
//
//       SOURCE_X = 0
//       SOURCE_Y = HOST_ID % 4
//       SOURCE_Z = HOST_ID / 4
//
//   Commands can target any of the 64 compute nodes.
//   Responses return to the original source node.
//
// Packet format:
//   {DEST_X, DEST_Y, DEST_Z, PAYLOAD}
//
//   COORD_WIDTH = 8
//   PAYLOAD_WIDTH = 160
//   PACKET_WIDTH = 184
//
// This module does not modify or instantiate the legacy
// 88-bit cardinal mesh. It connects the validated
// 184-bit Compute Node interfaces directly.
// ============================================================

module AINeuronX_N200_3D_COMPUTE_MESH_4X4X4 #(
    parameter int COORD_WIDTH = 8
)(
    input logic clk,
    input logic rst_n,

    // --------------------------------------------------------
    // HOST COMMAND INJECTION
    //
    // 16 channels on the X=0 face.
    // HOST_ID = Y + (4 * Z)
    // --------------------------------------------------------

    input logic [15:0] host_in_valid,
    output logic [15:0] host_in_ready,

    input logic [15:0][
        (3*COORD_WIDTH + 160)-1:0
    ] host_in_data,

    // --------------------------------------------------------
    // HOST COMPUTE RESULTS
    //
    // Responses return to the originating X=0 node.
    // --------------------------------------------------------

    output logic [15:0] host_result_valid,
    input logic [15:0] host_result_ready,

    output logic [15:0][127:0] host_result_data,

    // --------------------------------------------------------
    // NODE ROUTING DIAGNOSTICS
    //
    // One seven-bit route_error signal per compute node.
    // --------------------------------------------------------

    output logic [63:0][6:0] node_route_error
);

    // ========================================================
    // MESH CONFIGURATION
    // ========================================================

    localparam int MESH_X = 4;
    localparam int MESH_Y = 4;
    localparam int MESH_Z = 4;

    localparam int NODE_COUNT =
        MESH_X * MESH_Y * MESH_Z;

    localparam int HOST_CHANNELS =
        MESH_Y * MESH_Z;

    localparam int PAYLOAD_WIDTH = 160;

    localparam int PACKET_WIDTH =
        (3 * COORD_WIDTH) + PAYLOAD_WIDTH;

    // Cardinal port indices:
    //
    // 0 = +X
    // 1 = -X
    // 2 = +Y
    // 3 = -Y
    // 4 = +Z
    // 5 = -Z
    //
    // LOCAL = 6 (internal to each node)

    // ========================================================
    // INTERNAL NODE NETWORK SIGNALS
    // ========================================================

    logic [63:0][5:0] node_net_in_valid;
    logic [63:0][5:0] node_net_in_ready;

    logic [63:0][5:0][PACKET_WIDTH-1:0]
        node_net_in_data;

    logic [63:0][5:0] node_net_out_valid;
    logic [63:0][5:0] node_net_out_ready;

    logic [63:0][5:0][PACKET_WIDTH-1:0]
        node_net_out_data;

    // ========================================================
    // INTERNAL NODE RESULT SIGNALS
    // ========================================================

    logic [63:0] node_result_valid;
    logic [63:0] node_result_ready;

    logic [63:0][127:0] node_result_data;

    // ========================================================
    // COMPUTE NODE GENERATION
    // ========================================================

    generate

        for (
            genvar n = 0;
            n < NODE_COUNT;
            n = n + 1
        ) begin : GEN_COMPUTE_NODE

            // ------------------------------------------------
            // NODE COORDINATES
            // ------------------------------------------------

            localparam int NODE_X = n % MESH_X;

            localparam int NODE_Y =
                (n / MESH_X) % MESH_Y;

            localparam int NODE_Z =
                n / (MESH_X * MESH_Y);

            localparam int NODE_ID = n;

            // Host channel corresponding to this node
            // when NODE_X == 0.

            localparam int HOST_ID =
                NODE_Y + (MESH_Y * NODE_Z);

            // ------------------------------------------------
            // CARDINAL CONNECTION MASK
            //
            // bit 0 = +X
            // bit 1 = -X
            // bit 2 = +Y
            // bit 3 = -Y
            // bit 4 = +Z
            // bit 5 = -Z
            // ------------------------------------------------

            localparam logic [5:0] CARDINAL_MASK = {
                (NODE_Z > 0),             // -Z
                (NODE_Z < MESH_Z - 1),    // +Z
                (NODE_Y > 0),             // -Y
                (NODE_Y < MESH_Y - 1),    // +Y
                (NODE_X > 0),             // -X
                (NODE_X < MESH_X - 1)     // +X
            };

            // ------------------------------------------------
            // COMPUTE NODE INSTANCE
            // ------------------------------------------------

            AINeuronX_N200_3D_COMPUTE_NODE #(
                .COORD_WIDTH(COORD_WIDTH),

                .TILE_X(NODE_X),
                .TILE_Y(NODE_Y),
                .TILE_Z(NODE_Z),

                .CARDINAL_MASK(CARDINAL_MASK)
            ) u_compute_node (

                .clk(clk),
                .rst_n(rst_n),

                // Six cardinal network inputs
                .network_in_valid(
                    node_net_in_valid[NODE_ID]
                ),

                .network_in_ready(
                    node_net_in_ready[NODE_ID]
                ),

                .network_in_data(
                    node_net_in_data[NODE_ID]
                ),

                // Six cardinal network outputs
                .network_out_valid(
                    node_net_out_valid[NODE_ID]
                ),

                .network_out_ready(
                    node_net_out_ready[NODE_ID]
                ),

                .network_out_data(
                    node_net_out_data[NODE_ID]
                ),

                // Compute result interface
                .result_valid(
                    node_result_valid[NODE_ID]
                ),

                .result_ready(
                    node_result_ready[NODE_ID]
                ),

                .result_data(
                    node_result_data[NODE_ID]
                ),

                // Router diagnostics
                .route_error(
                    node_route_error[NODE_ID]
                )
            );

            // =================================================
            // X AXIS CONNECTIONS
            //
            // +X output port 0
            // connects to neighbor -X input port 1.
            // =================================================

            if (NODE_X < MESH_X - 1) begin : GEN_X_LINK

                // +X direction

                assign node_net_in_valid[NODE_ID + 1][1] =
                    node_net_out_valid[NODE_ID][0];

                assign node_net_in_data[NODE_ID + 1][1] =
                    node_net_out_data[NODE_ID][0];

                assign node_net_out_ready[NODE_ID][0] =
                    node_net_in_ready[NODE_ID + 1][1];

                // -X direction

                assign node_net_in_valid[NODE_ID][0] =
                    node_net_out_valid[NODE_ID + 1][1];

                assign node_net_in_data[NODE_ID][0] =
                    node_net_out_data[NODE_ID + 1][1];

                assign node_net_out_ready[NODE_ID + 1][1] =
                    node_net_in_ready[NODE_ID][0];

            end
            else begin : GEN_X_POSITIVE_BOUNDARY

                // No neighbor in +X direction.

                assign node_net_in_valid[NODE_ID][0] = 1'b0;

                assign node_net_in_data[NODE_ID][0] = '0;

                assign node_net_out_ready[NODE_ID][0] = 1'b0;

            end

            // ------------------------------------------------
            // X NEGATIVE BOUNDARY / HOST INJECTION
            // ------------------------------------------------

            if (NODE_X == 0) begin : GEN_HOST_INTERFACE

                // Host injects commands through the -X input.

                assign node_net_in_valid[NODE_ID][1] =
                    host_in_valid[HOST_ID];

                assign node_net_in_data[NODE_ID][1] =
                    host_in_data[HOST_ID];

                assign host_in_ready[HOST_ID] =
                    node_net_in_ready[NODE_ID][1];

                // Host receives results from this source node.

                assign host_result_valid[HOST_ID] =
                    node_result_valid[NODE_ID];

                assign host_result_data[HOST_ID] =
                    node_result_data[NODE_ID];

                assign node_result_ready[NODE_ID] =
                    host_result_ready[HOST_ID];

                // No physical link outside the -X boundary.

                assign node_net_out_ready[NODE_ID][1] =
                    1'b0;

            end

            // =================================================
            // Y AXIS CONNECTIONS
            //
            // +Y output port 2
            // connects to neighbor -Y input port 3.
            // =================================================

            if (NODE_Y < MESH_Y - 1) begin : GEN_Y_LINK

                // +Y direction

                assign node_net_in_valid[NODE_ID + MESH_X][3] =
                    node_net_out_valid[NODE_ID][2];

                assign node_net_in_data[NODE_ID + MESH_X][3] =
                    node_net_out_data[NODE_ID][2];

                assign node_net_out_ready[NODE_ID][2] =
                    node_net_in_ready[NODE_ID + MESH_X][3];

                // -Y direction

                assign node_net_in_valid[NODE_ID][2] =
                    node_net_out_valid[NODE_ID + MESH_X][3];

                assign node_net_in_data[NODE_ID][2] =
                    node_net_out_data[NODE_ID + MESH_X][3];

                assign node_net_out_ready[NODE_ID + MESH_X][3] =
                    node_net_in_ready[NODE_ID][2];

            end
            else begin : GEN_Y_POSITIVE_BOUNDARY

                // No neighbor in +Y direction.

                assign node_net_in_valid[NODE_ID][2] = 1'b0;

                assign node_net_in_data[NODE_ID][2] = '0;

                assign node_net_out_ready[NODE_ID][2] = 1'b0;

            end

            // ------------------------------------------------
            // Y NEGATIVE BOUNDARY
            // ------------------------------------------------

            if (NODE_Y == 0) begin : GEN_Y_NEGATIVE_BOUNDARY

                assign node_net_in_valid[NODE_ID][3] = 1'b0;

                assign node_net_in_data[NODE_ID][3] = '0;

                assign node_net_out_ready[NODE_ID][3] = 1'b0;

            end

            // =================================================
            // Z AXIS CONNECTIONS
            //
            // +Z output port 4
            // connects to neighbor -Z input port 5.
            // =================================================

            if (NODE_Z < MESH_Z - 1) begin : GEN_Z_LINK

                // +Z direction

                assign node_net_in_valid[
                    NODE_ID + (MESH_X * MESH_Y)
                ][5] =
                    node_net_out_valid[NODE_ID][4];

                assign node_net_in_data[
                    NODE_ID + (MESH_X * MESH_Y)
                ][5] =
                    node_net_out_data[NODE_ID][4];

                assign node_net_out_ready[NODE_ID][4] =
                    node_net_in_ready[
                        NODE_ID + (MESH_X * MESH_Y)
                    ][5];

                // -Z direction

                assign node_net_in_valid[NODE_ID][4] =
                    node_net_out_valid[
                        NODE_ID + (MESH_X * MESH_Y)
                    ][5];

                assign node_net_in_data[NODE_ID][4] =
                    node_net_out_data[
                        NODE_ID + (MESH_X * MESH_Y)
                    ][5];

                assign node_net_out_ready[
                    NODE_ID + (MESH_X * MESH_Y)
                ][5] =
                    node_net_in_ready[NODE_ID][4];

            end
            else begin : GEN_Z_POSITIVE_BOUNDARY

                // No neighbor in +Z direction.

                assign node_net_in_valid[NODE_ID][4] = 1'b0;

                assign node_net_in_data[NODE_ID][4] = '0;

                assign node_net_out_ready[NODE_ID][4] = 1'b0;

            end

            // ------------------------------------------------
            // Z NEGATIVE BOUNDARY
            // ------------------------------------------------

            if (NODE_Z == 0) begin : GEN_Z_NEGATIVE_BOUNDARY

                assign node_net_in_valid[NODE_ID][5] = 1'b0;

                assign node_net_in_data[NODE_ID][5] = '0;

                assign node_net_out_ready[NODE_ID][5] = 1'b0;

            end

            // =================================================
            // NON-HOST NODE RESULT HANDLING
            // =================================================

            if (NODE_X != 0) begin : GEN_NON_HOST_RESULT

                // This initial host interface accepts commands
                // only from the X=0 face.
                //
                // Responses are therefore expected to terminate
                // only at nodes on that face.
                //
                // Keep unexpected non-host results blocked.

                assign node_result_ready[NODE_ID] = 1'b0;

            end

        end

    endgenerate

    // ========================================================
    // CONFIGURATION CHECKS
    // ========================================================

`ifndef SYNTHESIS

    initial begin

        if (COORD_WIDTH != 8)
            $fatal(
                1,
                "N200 Compute Mesh requires COORD_WIDTH=8"
            );

        if (NODE_COUNT != 64)
            $fatal(
                1,
                "N200 Compute Mesh requires exactly 64 nodes"
            );

        if (PACKET_WIDTH != 184)
            $fatal(
                1,
                "N200 Compute Mesh requires 184-bit packets"
            );

        if (HOST_CHANNELS != 16)
            $fatal(
                1,
                "N200 Compute Mesh requires 16 host channels"
            );

    end

`endif

endmodule


`timescale 1ns/1ps

module AINeuronX_N200_3D_CARDINAL_ROUTER #(
    parameter int DATA_WIDTH   = 16,
    parameter int VECTOR_LANES = 4,
    parameter int COORD_WIDTH  = 8,

    parameter int TILE_X = 0,
    parameter int TILE_Y = 0,
    parameter int TILE_Z = 0,

    // Bit 0: +X, bit 1: -X
    // Bit 2: +Y, bit 3: -Y
    // Bit 4: +Z, bit 5: -Z
    parameter logic [5:0] CARDINAL_MASK = 6'b111111
)(
    input logic clk,
    input logic rst_n,

    input  logic [6:0] in_valid,
    output logic [6:0] in_ready,

    input logic [6:0][
        (3*COORD_WIDTH + DATA_WIDTH*VECTOR_LANES)-1:0
    ] in_data,

    output logic [6:0] out_valid,
    input  logic [6:0] out_ready,

    output logic [6:0][
        (3*COORD_WIDTH + DATA_WIDTH*VECTOR_LANES)-1:0
    ] out_data,

    // Error pulse for buffered packets with unreachable
    // destinations or unavailable cardinal directions.
    output logic [6:0] route_error
);

    localparam int PAYLOAD_WIDTH =
        DATA_WIDTH * VECTOR_LANES;

    localparam int PACKET_WIDTH =
        (3 * COORD_WIDTH) + PAYLOAD_WIDTH;

    localparam int PORTS = 7;
    localparam int LOCAL_PORT = 6;

    localparam logic [COORD_WIDTH-1:0] LOCAL_X = TILE_X;
    localparam logic [COORD_WIDTH-1:0] LOCAL_Y = TILE_Y;
    localparam logic [COORD_WIDTH-1:0] LOCAL_Z = TILE_Z;

    // --------------------------------------------------------
    // INPUT BUFFERS
    // --------------------------------------------------------

    logic [6:0] buffer_valid;

    logic [PACKET_WIDTH-1:0]
        buffer_data [0:PORTS-1];

    logic [2:0]
        route_sel [0:PORTS-1];

    logic [6:0] route_valid;
    logic [6:0] buffer_pop;
    logic [6:0] grant_valid;

    logic [2:0]
        rr_pointer [0:PORTS-1];

    logic [2:0]
        grant_input [0:PORTS-1];

    integer candidate_idx;
    logic found;

    // --------------------------------------------------------
    // XYZ DIMENSION-ORDER ROUTING
    // --------------------------------------------------------

    function automatic logic [2:0] route_xyz(
        input logic [COORD_WIDTH-1:0] dest_x,
        input logic [COORD_WIDTH-1:0] dest_y,
        input logic [COORD_WIDTH-1:0] dest_z
    );
        begin
            if (dest_x > LOCAL_X)
                route_xyz = 3'd0;
            else if (dest_x < LOCAL_X)
                route_xyz = 3'd1;
            else if (dest_y > LOCAL_Y)
                route_xyz = 3'd2;
            else if (dest_y < LOCAL_Y)
                route_xyz = 3'd3;
            else if (dest_z > LOCAL_Z)
                route_xyz = 3'd4;
            else if (dest_z < LOCAL_Z)
                route_xyz = 3'd5;
            else
                route_xyz = 3'd6;
        end
    endfunction

    // --------------------------------------------------------
    // COMBINATIONAL ROUTING AND ARBITRATION
    // --------------------------------------------------------

    always_comb begin

        out_valid  = '0;
        out_data   = '0;
        in_ready   = '0;

        buffer_pop = '0;
        grant_valid = '0;
        route_valid = '0;

        route_error = '0;

        for (int i = 0; i < PORTS; i++) begin
            route_sel[i] = 3'd0;
            grant_input[i] = 3'd0;
        end

        // Determine the destination output of every buffer.

        for (int i = 0; i < PORTS; i++) begin

            route_sel[i] = route_xyz(
                buffer_data[i][
                    PACKET_WIDTH-1 -: COORD_WIDTH
                ],
                buffer_data[i][
                    PACKET_WIDTH-COORD_WIDTH-1
                    -: COORD_WIDTH
                ],
                buffer_data[i][
                    PAYLOAD_WIDTH+COORD_WIDTH-1
                    -: COORD_WIDTH
                ]
            );

            if (route_sel[i] == LOCAL_PORT) begin
                route_valid[i] = 1'b1;
            end
            else if (CARDINAL_MASK[route_sel[i]]) begin
                route_valid[i] = 1'b1;
            end

            // Invalid buffered packets are reported and dropped.
            if (buffer_valid[i] && !route_valid[i]) begin
                route_error[i] = 1'b1;
                buffer_pop[i] = 1'b1;
            end

        end

        // Independent round-robin arbitration per output.

        for (int o = 0; o < PORTS; o++) begin

            found = 1'b0;

            for (int offset = 0; offset < PORTS; offset++) begin

                candidate_idx = rr_pointer[o] + offset;

                if (candidate_idx >= PORTS)
                    candidate_idx = candidate_idx - PORTS;

                if (
                    !found &&
                    buffer_valid[candidate_idx] &&
                    route_valid[candidate_idx] &&
                    route_sel[candidate_idx] == o
                ) begin

                    found = 1'b1;

                    grant_valid[o] = 1'b1;
                    grant_input[o] = candidate_idx;

                    out_valid[o] = 1'b1;
                    out_data[o] = buffer_data[candidate_idx];

                end

            end

        end

        // Successful output handshake releases its input buffer.

        for (int o = 0; o < PORTS; o++) begin

            if (grant_valid[o] && out_ready[o]) begin
                buffer_pop[grant_input[o]] = 1'b1;
            end

        end

        // A buffer can accept a new packet if empty or released
        // during this cycle.

        for (int i = 0; i < PORTS; i++) begin

            in_ready[i] =
                !buffer_valid[i] || buffer_pop[i];

        end

    end

    // --------------------------------------------------------
    // SEQUENTIAL BUFFER AND ARBITRATION STATE
    // --------------------------------------------------------

    always_ff @(posedge clk) begin

        if (!rst_n) begin

            buffer_valid <= '0;

            for (int i = 0; i < PORTS; i++) begin
                buffer_data[i] <= '0;
                rr_pointer[i] <= '0;
            end

        end
        else begin

            // Buffer update.
            // Supports simultaneous dequeue and enqueue.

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

            // Update round-robin arbitration pointers.

            for (int o = 0; o < PORTS; o++) begin

                if (grant_valid[o] && out_ready[o]) begin

                    if (grant_input[o] == PORTS-1)
                        rr_pointer[o] <= '0;
                    else
                        rr_pointer[o] <= grant_input[o] + 1'b1;

                end

            end

        end

    end

endmodule

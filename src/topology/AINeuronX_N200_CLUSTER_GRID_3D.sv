
`timescale 1ns/1ps

module AINeuronX_N200_CLUSTER_GRID_3D #(
    parameter int GRID_X = 2,
    parameter int GRID_Y = 2,
    parameter int GRID_Z = 2
)(
    output logic [
        (GRID_X * GRID_Y * GRID_Z * 26)-1:0
    ] neighbor_valid,

    output logic [
        (GRID_X * GRID_Y * GRID_Z * 26 *
         ((GRID_X * GRID_Y * GRID_Z) <= 1
            ? 1 : $clog2(GRID_X * GRID_Y * GRID_Z)))-1:0
    ] neighbor_id,

    output logic [
        (GRID_X * GRID_Y * GRID_Z * 5)-1:0
    ] neighbor_count
);

    localparam int TOTAL_CLUSTERS = GRID_X * GRID_Y * GRID_Z;
    localparam int DIRECTIONS = 26;
    localparam int COUNT_WIDTH = 5;

    localparam int CLUSTER_ID_WIDTH =
        (TOTAL_CLUSTERS <= 1)
            ? 1
            : $clog2(TOTAL_CLUSTERS);

    // Direction slot order:
    // dx outer loop, dy middle loop, dz inner loop.
    // The center direction (0,0,0) is excluded.

    generate
        for (
            genvar cluster = 0;
            cluster < TOTAL_CLUSTERS;
            cluster = cluster + 1
        ) begin : gen_cluster

            localparam int CLUSTER_X = cluster % GRID_X;
            localparam int CLUSTER_Y = (cluster / GRID_X) % GRID_Y;
            localparam int CLUSTER_Z =
                cluster / (GRID_X * GRID_Y);

            integer dx;
            integer dy;
            integer dz;
            integer nx;
            integer ny;
            integer nz;
            integer slot;
            integer valid_count;

            always_comb begin
                neighbor_valid[
                    cluster * DIRECTIONS +: DIRECTIONS
                ] = '0;

                neighbor_id[
                    cluster * DIRECTIONS * CLUSTER_ID_WIDTH
                    +: DIRECTIONS * CLUSTER_ID_WIDTH
                ] = '0;

                slot = 0;
                valid_count = 0;

                for (dx = -1; dx <= 1; dx = dx + 1) begin
                    for (dy = -1; dy <= 1; dy = dy + 1) begin
                        for (dz = -1; dz <= 1; dz = dz + 1) begin

                            if ((dx != 0) || (dy != 0) || (dz != 0)) begin

                                nx = CLUSTER_X + dx;
                                ny = CLUSTER_Y + dy;
                                nz = CLUSTER_Z + dz;

                                if (
                                    nx >= 0 && nx < GRID_X &&
                                    ny >= 0 && ny < GRID_Y &&
                                    nz >= 0 && nz < GRID_Z
                                ) begin

                                    neighbor_valid[
                                        cluster * DIRECTIONS + slot
                                    ] = 1'b1;

                                    neighbor_id[
                                        (cluster * DIRECTIONS + slot)
                                        * CLUSTER_ID_WIDTH
                                        +: CLUSTER_ID_WIDTH
                                    ] =
                                        nx
                                        + GRID_X * ny
                                        + GRID_X * GRID_Y * nz;

                                    valid_count = valid_count + 1;
                                end

                                slot = slot + 1;
                            end
                        end
                    end
                end

                neighbor_count[
                    cluster * COUNT_WIDTH +: COUNT_WIDTH
                ] = valid_count;
            end

        end
    endgenerate

    initial begin
        if (
            GRID_X < 1 || GRID_X > 8 ||
            GRID_Y < 1 || GRID_Y > 8 ||
            GRID_Z < 1 || GRID_Z > 8
        ) begin
            $fatal(
                1,
                "N200 3D grid dimensions must be between 1 and 8"
            );
        end

        if (TOTAL_CLUSTERS > 512) begin
            $fatal(1, "N200 3D grid exceeds 512 clusters");
        end
    end

endmodule


`timescale 1ns/1ps

module AINeuronX_N200_CLUSTER_GRID_MXN #(
    parameter int GRID_ROWS    = 16,
    parameter int GRID_COLS    = 16,
    parameter int ARRAY_SIZE   = 32,
    parameter int DATA_WIDTH   = 16,
    parameter int VECTOR_LANES = 4
)(
    input logic clk,
    input logic rst_n,

    // =====================================================
    // EXTERNAL WEST INPUTS - CHANNEL A
    // One ARRAY_SIZE-wide group per cluster row.
    // =====================================================
    input  logic [GRID_ROWS*ARRAY_SIZE-1:0] a_west_valid,
    output logic [GRID_ROWS*ARRAY_SIZE-1:0] a_west_ready,
    input  logic [
        GRID_ROWS*ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0
    ] a_west_data,

    // =====================================================
    // EXTERNAL NORTH INPUTS - CHANNEL B
    // One ARRAY_SIZE-wide group per cluster column.
    // =====================================================
    input  logic [GRID_COLS*ARRAY_SIZE-1:0] b_north_valid,
    output logic [GRID_COLS*ARRAY_SIZE-1:0] b_north_ready,
    input  logic [
        GRID_COLS*ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0
    ] b_north_data,

    // =====================================================
    // EXTERNAL EAST OUTPUTS - CHANNEL A
    // =====================================================
    output logic [GRID_ROWS*ARRAY_SIZE-1:0] a_east_valid,
    input  logic [GRID_ROWS*ARRAY_SIZE-1:0] a_east_ready,
    output logic [
        GRID_ROWS*ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0
    ] a_east_data,

    // =====================================================
    // EXTERNAL SOUTH OUTPUTS - CHANNEL B
    // =====================================================
    output logic [GRID_COLS*ARRAY_SIZE-1:0] b_south_valid,
    input  logic [GRID_COLS*ARRAY_SIZE-1:0] b_south_ready,
    output logic [
        GRID_COLS*ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0
    ] b_south_data,

    // =====================================================
    // ALL CLUSTER LOCAL RESULTS
    // Cluster ordering: row-major.
    // Tile ordering inside each cluster: row-major.
    // =====================================================
    output logic [
        GRID_ROWS*GRID_COLS*ARRAY_SIZE*ARRAY_SIZE-1:0
    ] result_valid,

    input logic [
        GRID_ROWS*GRID_COLS*ARRAY_SIZE*ARRAY_SIZE-1:0
    ] result_ready,

    output logic [
        GRID_ROWS*GRID_COLS*ARRAY_SIZE*ARRAY_SIZE*
        DATA_WIDTH*VECTOR_LANES-1:0
    ] result_data
);

    localparam int VECTOR_WIDTH =
        DATA_WIDTH * VECTOR_LANES;

    localparam int TILE_COUNT =
        ARRAY_SIZE * ARRAY_SIZE;

    localparam int TOTAL_CLUSTERS =
        GRID_ROWS * GRID_COLS;

    localparam int TOTAL_TILES =
        TOTAL_CLUSTERS * TILE_COUNT;

    // =====================================================
    // INTERNAL HORIZONTAL NETWORK - CHANNEL A
    // Boundary index:
    // 0 = west input
    // GRID_COLS = east output
    // =====================================================

    logic [ARRAY_SIZE-1:0]
        a_valid [0:GRID_ROWS-1][0:GRID_COLS];

    logic [ARRAY_SIZE-1:0]
        a_ready [0:GRID_ROWS-1][0:GRID_COLS];

    logic [ARRAY_SIZE*VECTOR_WIDTH-1:0]
        a_data [0:GRID_ROWS-1][0:GRID_COLS];

    // =====================================================
    // INTERNAL VERTICAL NETWORK - CHANNEL B
    // Boundary index:
    // 0 = north input
    // GRID_ROWS = south output
    // =====================================================

    logic [ARRAY_SIZE-1:0]
        b_valid [0:GRID_ROWS][0:GRID_COLS-1];

    logic [ARRAY_SIZE-1:0]
        b_ready [0:GRID_ROWS][0:GRID_COLS-1];

    logic [ARRAY_SIZE*VECTOR_WIDTH-1:0]
        b_data [0:GRID_ROWS][0:GRID_COLS-1];

    // =====================================================
    // WEST AND EAST EXTERNAL BOUNDARIES
    // =====================================================

    generate
        for (genvar r = 0; r < GRID_ROWS; r++) begin
            : gen_horizontal_boundaries

            // WEST INPUT
            assign a_valid[r][0] =
                a_west_valid[r*ARRAY_SIZE +: ARRAY_SIZE];

            assign a_west_ready[r*ARRAY_SIZE +: ARRAY_SIZE] =
                a_ready[r][0];

            assign a_data[r][0] =
                a_west_data[
                    r*ARRAY_SIZE*VECTOR_WIDTH
                    +: ARRAY_SIZE*VECTOR_WIDTH
                ];

            // EAST OUTPUT
            assign a_east_valid[r*ARRAY_SIZE +: ARRAY_SIZE] =
                a_valid[r][GRID_COLS];

            assign a_ready[r][GRID_COLS] =
                a_east_ready[r*ARRAY_SIZE +: ARRAY_SIZE];

            assign a_east_data[
                r*ARRAY_SIZE*VECTOR_WIDTH
                +: ARRAY_SIZE*VECTOR_WIDTH
            ] = a_data[r][GRID_COLS];

        end
    endgenerate

    // =====================================================
    // NORTH AND SOUTH EXTERNAL BOUNDARIES
    // =====================================================

    generate
        for (genvar c = 0; c < GRID_COLS; c++) begin
            : gen_vertical_boundaries

            // NORTH INPUT
            assign b_valid[0][c] =
                b_north_valid[c*ARRAY_SIZE +: ARRAY_SIZE];

            assign b_north_ready[c*ARRAY_SIZE +: ARRAY_SIZE] =
                b_ready[0][c];

            assign b_data[0][c] =
                b_north_data[
                    c*ARRAY_SIZE*VECTOR_WIDTH
                    +: ARRAY_SIZE*VECTOR_WIDTH
                ];

            // SOUTH OUTPUT
            assign b_south_valid[c*ARRAY_SIZE +: ARRAY_SIZE] =
                b_valid[GRID_ROWS][c];

            assign b_ready[GRID_ROWS][c] =
                b_south_ready[c*ARRAY_SIZE +: ARRAY_SIZE];

            assign b_south_data[
                c*ARRAY_SIZE*VECTOR_WIDTH
                +: ARRAY_SIZE*VECTOR_WIDTH
            ] = b_data[GRID_ROWS][c];

        end
    endgenerate

    // =====================================================
    // GENERATE THE COMPLETE CLUSTER GRID
    //
    // Each cluster:
    // - Contains ARRAY_SIZE x ARRAY_SIZE tiles.
    // - Receives A from its western neighbor.
    // - Receives B from its northern neighbor.
    // - Forwards A eastward.
    // - Forwards B southward.
    //
    // Cluster index:
    // cluster_index = row * GRID_COLS + column
    //
    // =====================================================

    generate
        for (genvar r = 0; r < GRID_ROWS; r++) begin
            : gen_cluster_row

            for (genvar c = 0; c < GRID_COLS; c++) begin
                : gen_cluster_col

                localparam int CLUSTER_INDEX =
                    r * GRID_COLS + c;

                localparam int RESULT_OFFSET =
                    CLUSTER_INDEX * TILE_COUNT;

                AINeuronX_N200_SYSTOLIC_NXN #(
                    .ARRAY_SIZE(ARRAY_SIZE),
                    .DATA_WIDTH(DATA_WIDTH),
                    .VECTOR_LANES(VECTOR_LANES)
                ) u_cluster (
                    .clk(clk),
                    .rst_n(rst_n),

                    // CHANNEL A: WEST -> EAST
                    .a_west_valid(a_valid[r][c]),
                    .a_west_ready(a_ready[r][c]),
                    .a_west_data(a_data[r][c]),

                    .a_east_valid(a_valid[r][c+1]),
                    .a_east_ready(a_ready[r][c+1]),
                    .a_east_data(a_data[r][c+1]),

                    // CHANNEL B: NORTH -> SOUTH
                    .b_north_valid(b_valid[r][c]),
                    .b_north_ready(b_ready[r][c]),
                    .b_north_data(b_data[r][c]),

                    .b_south_valid(b_valid[r+1][c]),
                    .b_south_ready(b_ready[r+1][c]),
                    .b_south_data(b_data[r+1][c]),

                    // LOCAL RESULTS
                    .result_valid(
                        result_valid[
                            RESULT_OFFSET +: TILE_COUNT
                        ]
                    ),

                    .result_ready(
                        result_ready[
                            RESULT_OFFSET +: TILE_COUNT
                        ]
                    ),

                    .result_data(
                        result_data[
                            RESULT_OFFSET*VECTOR_WIDTH
                            +: TILE_COUNT*VECTOR_WIDTH
                        ]
                    )
                );

            end
        end
    endgenerate

endmodule

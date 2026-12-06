
`timescale 1ns/1ps

module AINeuronX_N200_CLUSTER_GRID_2X2 #(
    parameter int ARRAY_SIZE   = 32,
    parameter int DATA_WIDTH   = 16,
    parameter int VECTOR_LANES = 4
)(
    input logic clk,
    input logic rst_n,

    // =====================================================
    // EXTERNAL A INPUTS
    // Group 0: top row
    // Group 1: bottom row
    // =====================================================
    input  logic [2*ARRAY_SIZE-1:0] a_west_valid,
    output logic [2*ARRAY_SIZE-1:0] a_west_ready,
    input  logic [2*ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0]
                a_west_data,

    // =====================================================
    // EXTERNAL B INPUTS
    // Group 0: left column
    // Group 1: right column
    // =====================================================
    input  logic [2*ARRAY_SIZE-1:0] b_north_valid,
    output logic [2*ARRAY_SIZE-1:0] b_north_ready,
    input  logic [2*ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0]
                b_north_data,

    // =====================================================
    // EXTERNAL A OUTPUTS
    // Group 0: top row
    // Group 1: bottom row
    // =====================================================
    output logic [2*ARRAY_SIZE-1:0] a_east_valid,
    input  logic [2*ARRAY_SIZE-1:0] a_east_ready,
    output logic [2*ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0]
                a_east_data,

    // =====================================================
    // EXTERNAL B OUTPUTS
    // Group 0: left column
    // Group 1: right column
    // =====================================================
    output logic [2*ARRAY_SIZE-1:0] b_south_valid,
    input  logic [2*ARRAY_SIZE-1:0] b_south_ready,
    output logic [2*ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0]
                b_south_data,

    // =====================================================
    // CLUSTER 00 RESULTS - TOP LEFT
    // =====================================================
    output logic [ARRAY_SIZE*ARRAY_SIZE-1:0]
                result_00_valid,
    input  logic [ARRAY_SIZE*ARRAY_SIZE-1:0]
                result_00_ready,
    output logic [
        ARRAY_SIZE*ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0
    ] result_00_data,

    // =====================================================
    // CLUSTER 10 RESULTS - TOP RIGHT
    // =====================================================
    output logic [ARRAY_SIZE*ARRAY_SIZE-1:0]
                result_10_valid,
    input  logic [ARRAY_SIZE*ARRAY_SIZE-1:0]
                result_10_ready,
    output logic [
        ARRAY_SIZE*ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0
    ] result_10_data,

    // =====================================================
    // CLUSTER 01 RESULTS - BOTTOM LEFT
    // =====================================================
    output logic [ARRAY_SIZE*ARRAY_SIZE-1:0]
                result_01_valid,
    input  logic [ARRAY_SIZE*ARRAY_SIZE-1:0]
                result_01_ready,
    output logic [
        ARRAY_SIZE*ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0
    ] result_01_data,

    // =====================================================
    // CLUSTER 11 RESULTS - BOTTOM RIGHT
    // =====================================================
    output logic [ARRAY_SIZE*ARRAY_SIZE-1:0]
                result_11_valid,
    input  logic [ARRAY_SIZE*ARRAY_SIZE-1:0]
                result_11_ready,
    output logic [
        ARRAY_SIZE*ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0
    ] result_11_data
);

    localparam int VECTOR_WIDTH =
        DATA_WIDTH * VECTOR_LANES;

    // =====================================================
    // INTERNAL HORIZONTAL LINKS - CHANNEL A
    // =====================================================

    // Cluster 00 -> Cluster 10
    logic [ARRAY_SIZE-1:0] a_00_10_valid;
    logic [ARRAY_SIZE-1:0] a_00_10_ready;
    logic [ARRAY_SIZE*VECTOR_WIDTH-1:0] a_00_10_data;

    // Cluster 01 -> Cluster 11
    logic [ARRAY_SIZE-1:0] a_01_11_valid;
    logic [ARRAY_SIZE-1:0] a_01_11_ready;
    logic [ARRAY_SIZE*VECTOR_WIDTH-1:0] a_01_11_data;

    // =====================================================
    // INTERNAL VERTICAL LINKS - CHANNEL B
    // =====================================================

    // Cluster 00 -> Cluster 01
    logic [ARRAY_SIZE-1:0] b_00_01_valid;
    logic [ARRAY_SIZE-1:0] b_00_01_ready;
    logic [ARRAY_SIZE*VECTOR_WIDTH-1:0] b_00_01_data;

    // Cluster 10 -> Cluster 11
    logic [ARRAY_SIZE-1:0] b_10_11_valid;
    logic [ARRAY_SIZE-1:0] b_10_11_ready;
    logic [ARRAY_SIZE*VECTOR_WIDTH-1:0] b_10_11_data;

    // =====================================================
    // CLUSTER 00 - TOP LEFT
    // =====================================================

    AINeuronX_N200_SYSTOLIC_NXN #(
        .ARRAY_SIZE(ARRAY_SIZE),
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES)
    ) u_cluster_00 (
        .clk(clk),
        .rst_n(rst_n),

        .a_west_valid(
            a_west_valid[0 +: ARRAY_SIZE]
        ),
        .a_west_ready(
            a_west_ready[0 +: ARRAY_SIZE]
        ),
        .a_west_data(
            a_west_data[0 +: ARRAY_SIZE*VECTOR_WIDTH]
        ),

        .b_north_valid(
            b_north_valid[0 +: ARRAY_SIZE]
        ),
        .b_north_ready(
            b_north_ready[0 +: ARRAY_SIZE]
        ),
        .b_north_data(
            b_north_data[0 +: ARRAY_SIZE*VECTOR_WIDTH]
        ),

        .a_east_valid(a_00_10_valid),
        .a_east_ready(a_00_10_ready),
        .a_east_data(a_00_10_data),

        .b_south_valid(b_00_01_valid),
        .b_south_ready(b_00_01_ready),
        .b_south_data(b_00_01_data),

        .result_valid(result_00_valid),
        .result_ready(result_00_ready),
        .result_data(result_00_data)
    );

    // =====================================================
    // CLUSTER 10 - TOP RIGHT
    // =====================================================

    AINeuronX_N200_SYSTOLIC_NXN #(
        .ARRAY_SIZE(ARRAY_SIZE),
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES)
    ) u_cluster_10 (
        .clk(clk),
        .rst_n(rst_n),

        .a_west_valid(a_00_10_valid),
        .a_west_ready(a_00_10_ready),
        .a_west_data(a_00_10_data),

        .b_north_valid(
            b_north_valid[ARRAY_SIZE +: ARRAY_SIZE]
        ),
        .b_north_ready(
            b_north_ready[ARRAY_SIZE +: ARRAY_SIZE]
        ),
        .b_north_data(
            b_north_data[
                ARRAY_SIZE*VECTOR_WIDTH +: ARRAY_SIZE*VECTOR_WIDTH
            ]
        ),

        .a_east_valid(
            a_east_valid[0 +: ARRAY_SIZE]
        ),
        .a_east_ready(
            a_east_ready[0 +: ARRAY_SIZE]
        ),
        .a_east_data(
            a_east_data[0 +: ARRAY_SIZE*VECTOR_WIDTH]
        ),

        .b_south_valid(b_10_11_valid),
        .b_south_ready(b_10_11_ready),
        .b_south_data(b_10_11_data),

        .result_valid(result_10_valid),
        .result_ready(result_10_ready),
        .result_data(result_10_data)
    );

    // =====================================================
    // CLUSTER 01 - BOTTOM LEFT
    // =====================================================

    AINeuronX_N200_SYSTOLIC_NXN #(
        .ARRAY_SIZE(ARRAY_SIZE),
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES)
    ) u_cluster_01 (
        .clk(clk),
        .rst_n(rst_n),

        .a_west_valid(
            a_west_valid[ARRAY_SIZE +: ARRAY_SIZE]
        ),
        .a_west_ready(
            a_west_ready[ARRAY_SIZE +: ARRAY_SIZE]
        ),
        .a_west_data(
            a_west_data[
                ARRAY_SIZE*VECTOR_WIDTH +: ARRAY_SIZE*VECTOR_WIDTH
            ]
        ),

        .b_north_valid(b_00_01_valid),
        .b_north_ready(b_00_01_ready),
        .b_north_data(b_00_01_data),

        .a_east_valid(a_01_11_valid),
        .a_east_ready(a_01_11_ready),
        .a_east_data(a_01_11_data),

        .b_south_valid(
            b_south_valid[0 +: ARRAY_SIZE]
        ),
        .b_south_ready(
            b_south_ready[0 +: ARRAY_SIZE]
        ),
        .b_south_data(
            b_south_data[0 +: ARRAY_SIZE*VECTOR_WIDTH]
        ),

        .result_valid(result_01_valid),
        .result_ready(result_01_ready),
        .result_data(result_01_data)
    );

    // =====================================================
    // CLUSTER 11 - BOTTOM RIGHT
    // =====================================================

    AINeuronX_N200_SYSTOLIC_NXN #(
        .ARRAY_SIZE(ARRAY_SIZE),
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES)
    ) u_cluster_11 (
        .clk(clk),
        .rst_n(rst_n),

        .a_west_valid(a_01_11_valid),
        .a_west_ready(a_01_11_ready),
        .a_west_data(a_01_11_data),

        .b_north_valid(b_10_11_valid),
        .b_north_ready(b_10_11_ready),
        .b_north_data(b_10_11_data),

        .a_east_valid(
            a_east_valid[ARRAY_SIZE +: ARRAY_SIZE]
        ),
        .a_east_ready(
            a_east_ready[ARRAY_SIZE +: ARRAY_SIZE]
        ),
        .a_east_data(
            a_east_data[
                ARRAY_SIZE*VECTOR_WIDTH +: ARRAY_SIZE*VECTOR_WIDTH
            ]
        ),

        .b_south_valid(
            b_south_valid[ARRAY_SIZE +: ARRAY_SIZE]
        ),
        .b_south_ready(
            b_south_ready[ARRAY_SIZE +: ARRAY_SIZE]
        ),
        .b_south_data(
            b_south_data[
                ARRAY_SIZE*VECTOR_WIDTH +: ARRAY_SIZE*VECTOR_WIDTH
            ]
        ),

        .result_valid(result_11_valid),
        .result_ready(result_11_ready),
        .result_data(result_11_data)
    );

endmodule

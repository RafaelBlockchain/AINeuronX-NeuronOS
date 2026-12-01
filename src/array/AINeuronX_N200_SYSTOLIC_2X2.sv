
`timescale 1ns/1ps

module AINeuronX_N200_SYSTOLIC_2X2 #(
    parameter int DATA_WIDTH   = 16,
    parameter int VECTOR_LANES = 4
)(
    input logic clk,
    input logic rst_n,

    // =====================================================
    // ENTRADAS A: OESTE -> ESTE
    // Canal 0 = fila superior
    // Canal 1 = fila inferior
    // =====================================================
    input  logic [1:0] a_west_valid,
    output logic [1:0] a_west_ready,
    input  logic [2*DATA_WIDTH*VECTOR_LANES-1:0] a_west_data,

    // =====================================================
    // ENTRADAS B: NORTE -> SUR
    // Canal 0 = columna izquierda
    // Canal 1 = columna derecha
    // =====================================================
    input  logic [1:0] b_north_valid,
    output logic [1:0] b_north_ready,
    input  logic [2*DATA_WIDTH*VECTOR_LANES-1:0] b_north_data,

    // =====================================================
    // SALIDAS A: ESTE
    // =====================================================
    output logic [1:0] a_east_valid,
    input  logic [1:0] a_east_ready,
    output logic [2*DATA_WIDTH*VECTOR_LANES-1:0] a_east_data,

    // =====================================================
    // SALIDAS B: SUR
    // =====================================================
    output logic [1:0] b_south_valid,
    input  logic [1:0] b_south_ready,
    output logic [2*DATA_WIDTH*VECTOR_LANES-1:0] b_south_data,

    // =====================================================
    // RESULTADOS LOCALES
    // Índice = y * 2 + x
    // =====================================================
    output logic [3:0] result_valid,
    input  logic [3:0] result_ready,
    output logic [4*DATA_WIDTH*VECTOR_LANES-1:0] result_data
);

    localparam int VECTOR_WIDTH = DATA_WIDTH * VECTOR_LANES;

    // =====================================================
    // CONEXIONES INTERNAS ENTRE TILES
    // =====================================================

    // TILE (0,0) -> TILE (1,0): flujo A
    logic a_00_10_valid;
    logic a_00_10_ready;
    logic [VECTOR_WIDTH-1:0] a_00_10_data;

    // TILE (0,0) -> TILE (0,1): flujo B
    logic b_00_01_valid;
    logic b_00_01_ready;
    logic [VECTOR_WIDTH-1:0] b_00_01_data;

    // TILE (1,0) -> TILE (1,1): flujo B
    logic b_10_11_valid;
    logic b_10_11_ready;
    logic [VECTOR_WIDTH-1:0] b_10_11_data;

    // TILE (0,1) -> TILE (1,1): flujo A
    logic a_01_11_valid;
    logic a_01_11_ready;
    logic [VECTOR_WIDTH-1:0] a_01_11_data;

    // =====================================================
    // TILE (0,0) — SUPERIOR IZQUIERDO
    // =====================================================
    AINeuronX_TILE_XY #(
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES),
        .X_ID(0),
        .Y_ID(0)
    ) u_tile_00 (
        .clk(clk),
        .rst_n(rst_n),

        .a_in_valid(a_west_valid[0]),
        .a_in_data(a_west_data[0 +: VECTOR_WIDTH]),
        .a_in_ready(a_west_ready[0]),

        .a_out_valid(a_00_10_valid),
        .a_out_data(a_00_10_data),
        .a_out_ready(a_00_10_ready),

        .b_in_valid(b_north_valid[0]),
        .b_in_data(b_north_data[0 +: VECTOR_WIDTH]),
        .b_in_ready(b_north_ready[0]),

        .b_out_valid(b_00_01_valid),
        .b_out_data(b_00_01_data),
        .b_out_ready(b_00_01_ready),

        .result_valid(result_valid[0]),
        .result_data(result_data[0 +: VECTOR_WIDTH]),
        .result_ready(result_ready[0])
    );

    // =====================================================
    // TILE (1,0) — SUPERIOR DERECHO
    // =====================================================
    AINeuronX_TILE_XY #(
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES),
        .X_ID(1),
        .Y_ID(0)
    ) u_tile_10 (
        .clk(clk),
        .rst_n(rst_n),

        .a_in_valid(a_00_10_valid),
        .a_in_data(a_00_10_data),
        .a_in_ready(a_00_10_ready),

        .a_out_valid(a_east_valid[0]),
        .a_out_data(a_east_data[0 +: VECTOR_WIDTH]),
        .a_out_ready(a_east_ready[0]),

        .b_in_valid(b_north_valid[1]),
        .b_in_data(b_north_data[VECTOR_WIDTH +: VECTOR_WIDTH]),
        .b_in_ready(b_north_ready[1]),

        .b_out_valid(b_10_11_valid),
        .b_out_data(b_10_11_data),
        .b_out_ready(b_10_11_ready),

        .result_valid(result_valid[1]),
        .result_data(result_data[VECTOR_WIDTH +: VECTOR_WIDTH]),
        .result_ready(result_ready[1])
    );

    // =====================================================
    // TILE (0,1) — INFERIOR IZQUIERDO
    // =====================================================
    AINeuronX_TILE_XY #(
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES),
        .X_ID(0),
        .Y_ID(1)
    ) u_tile_01 (
        .clk(clk),
        .rst_n(rst_n),

        .a_in_valid(a_west_valid[1]),
        .a_in_data(a_west_data[VECTOR_WIDTH +: VECTOR_WIDTH]),
        .a_in_ready(a_west_ready[1]),

        .a_out_valid(a_01_11_valid),
        .a_out_data(a_01_11_data),
        .a_out_ready(a_01_11_ready),

        .b_in_valid(b_00_01_valid),
        .b_in_data(b_00_01_data),
        .b_in_ready(b_00_01_ready),

        .b_out_valid(b_south_valid[0]),
        .b_out_data(b_south_data[0 +: VECTOR_WIDTH]),
        .b_out_ready(b_south_ready[0]),

        .result_valid(result_valid[2]),
        .result_data(result_data[2*VECTOR_WIDTH +: VECTOR_WIDTH]),
        .result_ready(result_ready[2])
    );

    // =====================================================
    // TILE (1,1) — INFERIOR DERECHO
    // =====================================================
    AINeuronX_TILE_XY #(
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES),
        .X_ID(1),
        .Y_ID(1)
    ) u_tile_11 (
        .clk(clk),
        .rst_n(rst_n),

        .a_in_valid(a_01_11_valid),
        .a_in_data(a_01_11_data),
        .a_in_ready(a_01_11_ready),

        .a_out_valid(a_east_valid[1]),
        .a_out_data(a_east_data[VECTOR_WIDTH +: VECTOR_WIDTH]),
        .a_out_ready(a_east_ready[1]),

        .b_in_valid(b_10_11_valid),
        .b_in_data(b_10_11_data),
        .b_in_ready(b_10_11_ready),

        .b_out_valid(b_south_valid[1]),
        .b_out_data(b_south_data[VECTOR_WIDTH +: VECTOR_WIDTH]),
        .b_out_ready(b_south_ready[1]),

        .result_valid(result_valid[3]),
        .result_data(result_data[3*VECTOR_WIDTH +: VECTOR_WIDTH]),
        .result_ready(result_ready[3])
    );

endmodule

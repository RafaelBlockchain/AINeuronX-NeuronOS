
`timescale 1ns/1ps

module AINeuronX_N200_SYSTOLIC_4X4 #(
    parameter int DATA_WIDTH   = 16,
    parameter int VECTOR_LANES = 4
)(
    input logic clk,
    input logic rst_n,

    // =====================================================
    // ENTRADAS A: OESTE -> ESTE
    // Canal 0..3 = filas 0..3
    // =====================================================
    input  logic [3:0] a_west_valid,
    output logic [3:0] a_west_ready,
    input  logic [4*DATA_WIDTH*VECTOR_LANES-1:0] a_west_data,

    // =====================================================
    // ENTRADAS B: NORTE -> SUR
    // Canal 0..3 = columnas 0..3
    // =====================================================
    input  logic [3:0] b_north_valid,
    output logic [3:0] b_north_ready,
    input  logic [4*DATA_WIDTH*VECTOR_LANES-1:0] b_north_data,

    // =====================================================
    // SALIDAS A: ESTE
    // =====================================================
    output logic [3:0] a_east_valid,
    input  logic [3:0] a_east_ready,
    output logic [4*DATA_WIDTH*VECTOR_LANES-1:0] a_east_data,

    // =====================================================
    // SALIDAS B: SUR
    // =====================================================
    output logic [3:0] b_south_valid,
    input  logic [3:0] b_south_ready,
    output logic [4*DATA_WIDTH*VECTOR_LANES-1:0] b_south_data,

    // =====================================================
    // RESULTADOS LOCALES
    // Índice = y * 4 + x
    // =====================================================
    output logic [15:0] result_valid,
    input  logic [15:0] result_ready,
    output logic [16*DATA_WIDTH*VECTOR_LANES-1:0] result_data
);

    localparam int VECTOR_WIDTH = DATA_WIDTH * VECTOR_LANES;

    // =====================================================
    // RED INTERNA DEL FLUJO A
    // Cuatro filas, cinco posiciones de conexión.
    // =====================================================
    logic a_valid [0:3][0:4];
    logic a_ready [0:3][0:4];
    logic [VECTOR_WIDTH-1:0] a_data [0:3][0:4];

    // =====================================================
    // RED INTERNA DEL FLUJO B
    // Cinco posiciones de conexión, cuatro columnas.
    // =====================================================
    logic b_valid [0:4][0:3];
    logic b_ready [0:4][0:3];
    logic [VECTOR_WIDTH-1:0] b_data [0:4][0:3];

    // =====================================================
    // CONEXIONES DEL BORDE OESTE
    // =====================================================
    generate
        for (genvar row = 0; row < 4; row++) begin : gen_west
            assign a_valid[row][0] =
                a_west_valid[row];

            assign a_west_ready[row] =
                a_ready[row][0];

            assign a_data[row][0] =
                a_west_data[row*VECTOR_WIDTH +: VECTOR_WIDTH];
        end
    endgenerate

    // =====================================================
    // CONEXIONES DEL BORDE ESTE
    // =====================================================
    generate
        for (genvar row = 0; row < 4; row++) begin : gen_east
            assign a_east_valid[row] =
                a_valid[row][4];

            assign a_ready[row][4] =
                a_east_ready[row];

            assign a_east_data[row*VECTOR_WIDTH +: VECTOR_WIDTH] =
                a_data[row][4];
        end
    endgenerate

    // =====================================================
    // CONEXIONES DEL BORDE NORTE
    // =====================================================
    generate
        for (genvar col = 0; col < 4; col++) begin : gen_north
            assign b_valid[0][col] =
                b_north_valid[col];

            assign b_north_ready[col] =
                b_ready[0][col];

            assign b_data[0][col] =
                b_north_data[col*VECTOR_WIDTH +: VECTOR_WIDTH];
        end
    endgenerate

    // =====================================================
    // CONEXIONES DEL BORDE SUR
    // =====================================================
    generate
        for (genvar col = 0; col < 4; col++) begin : gen_south
            assign b_south_valid[col] =
                b_valid[4][col];

            assign b_ready[4][col] =
                b_south_ready[col];

            assign b_south_data[col*VECTOR_WIDTH +: VECTOR_WIDTH] =
                b_data[4][col];
        end
    endgenerate

    // =====================================================
    // GENERACIÓN DE LOS 16 TILES
    // =====================================================
    generate
        for (genvar y = 0; y < 4; y++) begin : gen_row
            for (genvar x = 0; x < 4; x++) begin : gen_col

                localparam int TILE_INDEX = y * 4 + x;

                AINeuronX_TILE_XY #(
                    .DATA_WIDTH(DATA_WIDTH),
                    .VECTOR_LANES(VECTOR_LANES),
                    .X_ID(x),
                    .Y_ID(y)
                ) u_tile (
                    .clk(clk),
                    .rst_n(rst_n),

                    // Flujo A: Oeste -> Este
                    .a_in_valid(a_valid[y][x]),
                    .a_in_data(a_data[y][x]),
                    .a_in_ready(a_ready[y][x]),

                    .a_out_valid(a_valid[y][x+1]),
                    .a_out_data(a_data[y][x+1]),
                    .a_out_ready(a_ready[y][x+1]),

                    // Flujo B: Norte -> Sur
                    .b_in_valid(b_valid[y][x]),
                    .b_in_data(b_data[y][x]),
                    .b_in_ready(b_ready[y][x]),

                    .b_out_valid(b_valid[y+1][x]),
                    .b_out_data(b_data[y+1][x]),
                    .b_out_ready(b_ready[y+1][x]),

                    // Resultado local independiente
                    .result_valid(result_valid[TILE_INDEX]),
                    .result_data(
                        result_data[TILE_INDEX*VECTOR_WIDTH +: VECTOR_WIDTH]
                    ),
                    .result_ready(result_ready[TILE_INDEX])
                );

            end
        end
    endgenerate

endmodule

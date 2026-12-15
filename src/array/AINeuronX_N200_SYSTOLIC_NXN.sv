
`timescale 1ns/1ps

module AINeuronX_N200_SYSTOLIC_NXN #(
    parameter int ARRAY_SIZE   = 8,
    parameter int DATA_WIDTH   = 16,
    parameter int VECTOR_LANES = 4,
    parameter int REGION_SIZE  = 8
)(
    input logic clk,
    input logic rst_n,

    // =====================================================
    // ENTRADAS A: OESTE -> ESTE
    // =====================================================
    input  logic [ARRAY_SIZE-1:0] a_west_valid,
    output logic [ARRAY_SIZE-1:0] a_west_ready,
    input  logic [ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0]
                a_west_data,

    // =====================================================
    // ENTRADAS B: NORTE -> SUR
    // =====================================================
    input  logic [ARRAY_SIZE-1:0] b_north_valid,
    output logic [ARRAY_SIZE-1:0] b_north_ready,
    input  logic [ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0]
                b_north_data,

    // =====================================================
    // SALIDAS A: ESTE
    // =====================================================
    output logic [ARRAY_SIZE-1:0] a_east_valid,
    input  logic [ARRAY_SIZE-1:0] a_east_ready,
    output logic [ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0]
                a_east_data,

    // =====================================================
    // SALIDAS B: SUR
    // =====================================================
    output logic [ARRAY_SIZE-1:0] b_south_valid,
    input  logic [ARRAY_SIZE-1:0] b_south_ready,
    output logic [ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0]
                b_south_data,

    // =====================================================
    // RESULTADOS LOCALES
    // Índice = y * ARRAY_SIZE + x
    // =====================================================
    output logic [ARRAY_SIZE*ARRAY_SIZE-1:0]
                result_valid,

    input  logic [ARRAY_SIZE*ARRAY_SIZE-1:0]
                result_ready,

    output logic [
        ARRAY_SIZE*ARRAY_SIZE*DATA_WIDTH*VECTOR_LANES-1:0
    ] result_data,

    // =====================================================
    // OCUPACION REGIONAL
    // REGION_SIZE x REGION_SIZE tiles por region.
    //
    // Para 32x32 y REGION_SIZE=8:
    // 16 regiones independientes.
    //
    // LID(x,y) = 4*(x/8) + (y/8)
    // =====================================================
    output logic [
        (((ARRAY_SIZE + REGION_SIZE - 1) / REGION_SIZE) *
         ((ARRAY_SIZE + REGION_SIZE - 1) / REGION_SIZE))-1:0
    ] region_busy
);

    localparam int VECTOR_WIDTH =
        DATA_WIDTH * VECTOR_LANES;

    localparam int REGION_COLS =
        (ARRAY_SIZE + REGION_SIZE - 1) / REGION_SIZE;

    localparam int REGION_ROWS =
        (ARRAY_SIZE + REGION_SIZE - 1) / REGION_SIZE;

    localparam int NUM_REGIONS =
        REGION_COLS * REGION_ROWS;

    // =====================================================
    // OCUPACION INDIVIDUAL DE LOS TILES
    // Índice = y * ARRAY_SIZE + x
    // =====================================================
    logic [ARRAY_SIZE*ARRAY_SIZE-1:0] tile_busy_map;

    // =====================================================
    // RED INTERNA DEL FLUJO A
    // =====================================================
    logic a_valid [0:ARRAY_SIZE-1][0:ARRAY_SIZE];
    logic a_ready [0:ARRAY_SIZE-1][0:ARRAY_SIZE];

    logic [VECTOR_WIDTH-1:0]
         a_data [0:ARRAY_SIZE-1][0:ARRAY_SIZE];

    // =====================================================
    // RED INTERNA DEL FLUJO B
    // =====================================================
    logic b_valid [0:ARRAY_SIZE][0:ARRAY_SIZE-1];
    logic b_ready [0:ARRAY_SIZE][0:ARRAY_SIZE-1];

    logic [VECTOR_WIDTH-1:0]
         b_data [0:ARRAY_SIZE][0:ARRAY_SIZE-1];

    // =====================================================
    // BORDE OESTE
    // =====================================================
    generate
        for (genvar row = 0; row < ARRAY_SIZE; row++) begin
            : gen_west

            assign a_valid[row][0] =
                a_west_valid[row];

            assign a_west_ready[row] =
                a_ready[row][0];

            assign a_data[row][0] =
                a_west_data[row*VECTOR_WIDTH +: VECTOR_WIDTH];

        end
    endgenerate

    // =====================================================
    // BORDE ESTE
    // =====================================================
    generate
        for (genvar row = 0; row < ARRAY_SIZE; row++) begin
            : gen_east

            assign a_east_valid[row] =
                a_valid[row][ARRAY_SIZE];

            assign a_ready[row][ARRAY_SIZE] =
                a_east_ready[row];

            assign a_east_data[row*VECTOR_WIDTH +: VECTOR_WIDTH] =
                a_data[row][ARRAY_SIZE];

        end
    endgenerate

    // =====================================================
    // BORDE NORTE
    // =====================================================
    generate
        for (genvar col = 0; col < ARRAY_SIZE; col++) begin
            : gen_north

            assign b_valid[0][col] =
                b_north_valid[col];

            assign b_north_ready[col] =
                b_ready[0][col];

            assign b_data[0][col] =
                b_north_data[col*VECTOR_WIDTH +: VECTOR_WIDTH];

        end
    endgenerate

    // =====================================================
    // BORDE SUR
    // =====================================================
    generate
        for (genvar col = 0; col < ARRAY_SIZE; col++) begin
            : gen_south

            assign b_south_valid[col] =
                b_valid[ARRAY_SIZE][col];

            assign b_ready[ARRAY_SIZE][col] =
                b_south_ready[col];

            assign b_south_data[col*VECTOR_WIDTH +: VECTOR_WIDTH] =
                b_data[ARRAY_SIZE][col];

        end
    endgenerate

    // =====================================================
    // GENERACION DE LOS TILES
    // =====================================================
    generate
        for (genvar y = 0; y < ARRAY_SIZE; y++) begin
            : gen_row

            for (genvar x = 0; x < ARRAY_SIZE; x++) begin
                : gen_col

                localparam int TILE_INDEX =
                    y * ARRAY_SIZE + x;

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

                    // Resultado local
                    .result_valid(result_valid[TILE_INDEX]),
                    .result_data(
                        result_data[
                            TILE_INDEX*VECTOR_WIDTH +: VECTOR_WIDTH
                        ]
                    ),
                    .result_ready(result_ready[TILE_INDEX]),

                    // Ocupacion individual
                    .tile_busy(tile_busy_map[TILE_INDEX])
                );

            end
        end
    endgenerate

    // =====================================================
    // AGREGACION DE OCUPACION REGIONAL
    //
    // Mapeo:
    // REGION_INDEX = (x / REGION_SIZE) * REGION_ROWS
    //              + (y / REGION_SIZE)
    //
    // Para 32x32 y REGION_SIZE=8:
    // LID(x,y) = 4*(x/8) + (y/8)
    //
    // Cada region indica ocupado si cualquiera de
    // sus tiles esta ocupado.
    // =====================================================
    integer agg_x;
    integer agg_y;
    integer agg_region;

    always_comb begin

        region_busy = '0;

        for (agg_y = 0; agg_y < ARRAY_SIZE; agg_y = agg_y + 1) begin

            for (agg_x = 0; agg_x < ARRAY_SIZE; agg_x = agg_x + 1) begin

                agg_region =
                    (agg_x / REGION_SIZE) * REGION_ROWS
                    + (agg_y / REGION_SIZE);

                region_busy[agg_region] =
                    region_busy[agg_region] |
                    tile_busy_map[agg_y*ARRAY_SIZE + agg_x];

            end
        end
    end

endmodule

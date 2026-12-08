
`timescale 1ns/1ps

module AINeuronX_N200_3D_COMPUTE_TILE #(
    parameter int DATA_WIDTH   = 16,
    parameter int ACC_WIDTH    = 32,
    parameter int VECTOR_LANES = 4,

    parameter int ROWS  = 8,
    parameter int COLS  = 8,
    parameter int K_DIM = 8,

    // Physical mesh coordinates.
    parameter int TILE_X = 0,
    parameter int TILE_Y = 0,
    parameter int TILE_Z = 0
) (
    input logic clk,
    input logic rst_n,

    // ------------------------------------------------
    // VECTOR UNIT INTERFACE
    // ------------------------------------------------

    input logic vector_start,
    input logic [1:0] vector_opcode,
    input logic vector_clear_acc,

    input logic [VECTOR_LANES*DATA_WIDTH-1:0] vector_a,
    input logic [VECTOR_LANES*DATA_WIDTH-1:0] vector_b,

    output logic [VECTOR_LANES*ACC_WIDTH-1:0] vector_result,
    output logic vector_busy,
    output logic vector_done,

    // ------------------------------------------------
    // TENSOR UNIT INTERFACE
    // ------------------------------------------------

    input logic tensor_load,
    input logic tensor_start,

    input logic [ROWS*K_DIM*DATA_WIDTH-1:0] matrix_a,
    input logic [K_DIM*COLS*DATA_WIDTH-1:0] matrix_b,

    output logic [ROWS*COLS*ACC_WIDTH-1:0]
        tensor_accumulators,

    output logic [ROWS*COLS-1:0]
        tensor_valid,

    output logic tensor_busy,
    output logic tensor_done
);

    // ------------------------------------------------
    // COMPUTE CORE
    // ------------------------------------------------

    Tile_Core_Compute #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH),
        .LANES(VECTOR_LANES),
        .ROWS(ROWS),
        .COLS(COLS),
        .K_DIM(K_DIM)
    ) u_compute_core (
        .clk(clk),
        .rst_n(rst_n),

        // Vector unit
        .vector_start(vector_start),
        .vector_opcode(vector_opcode),
        .vector_clear_acc(vector_clear_acc),
        .vector_a(vector_a),
        .vector_b(vector_b),
        .vector_result(vector_result),
        .vector_busy(vector_busy),
        .vector_done(vector_done),

        // Tensor unit
        .tensor_load(tensor_load),
        .tensor_start(tensor_start),
        .matrix_a(matrix_a),
        .matrix_b(matrix_b),
        .tensor_accumulators(tensor_accumulators),
        .tensor_valid(tensor_valid),
        .tensor_busy(tensor_busy),
        .tensor_done(tensor_done)
    );

`ifndef SYNTHESIS
    initial begin
        if (DATA_WIDTH != 16)
            $fatal(1, "N200 Compute Tile requires DATA_WIDTH=16");

        if (ACC_WIDTH != 32)
            $fatal(1, "N200 Compute Tile requires ACC_WIDTH=32");

        if (VECTOR_LANES != 4)
            $fatal(1, "N200 Compute Tile requires VECTOR_LANES=4");

        if (ROWS != 8 || COLS != 8 || K_DIM != 8)
            $fatal(1, "N200 Compute Tile requires tensor dimensions 8x8x8");

        if (TILE_X < 0 || TILE_Y < 0 || TILE_Z < 0)
            $fatal(1, "Invalid Compute Tile coordinates");
    end
`endif

endmodule

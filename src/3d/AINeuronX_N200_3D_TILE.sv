
`timescale 1ns/1ps

// ============================================================
// AINeuronX N200 3D TILE
// ============================================================
// Independent processing tile for the N200 3D architecture.
//
// Processing:
//   Existing AINeuronX_N200_CORE
//
// Default configuration:
//   DATA_WIDTH   = 16
//   VECTOR_LANES = 4
//
// Spatial identity:
//   TILE_X, TILE_Y, TILE_Z
//
// Communication:
//   Managed externally by the N200 3D Router.
//
// ============================================================

module AINeuronX_N200_3D_TILE #(
    parameter int DATA_WIDTH   = 16,
    parameter int VECTOR_LANES = 4,

    parameter int TILE_X = 0,
    parameter int TILE_Y = 0,
    parameter int TILE_Z = 0
)(
    // --------------------------------------------------------
    // CLOCK AND RESET
    // --------------------------------------------------------

    input  logic clk,
    input  logic rst_n,

    // --------------------------------------------------------
    // SPATIAL IDENTITY
    // --------------------------------------------------------

    output logic [31:0] tile_x,
    output logic [31:0] tile_y,
    output logic [31:0] tile_z,

    // --------------------------------------------------------
    // COMPUTATION INPUT
    // --------------------------------------------------------

    input  logic compute_valid_in,
    output logic compute_ready_in,

    input  logic [
        (DATA_WIDTH * VECTOR_LANES)-1:0
    ] compute_input_a,

    input  logic [
        (DATA_WIDTH * VECTOR_LANES)-1:0
    ] compute_input_b,

    // --------------------------------------------------------
    // COMPUTATION OUTPUT
    // --------------------------------------------------------

    output logic compute_valid_out,
    input  logic compute_ready_out,

    output logic [
        (DATA_WIDTH * VECTOR_LANES)-1:0
    ] compute_output_data

);

    // --------------------------------------------------------
    // SPATIAL COORDINATES
    // --------------------------------------------------------

    assign tile_x = TILE_X;
    assign tile_y = TILE_Y;
    assign tile_z = TILE_Z;

    // --------------------------------------------------------
    // N200 COMPUTATIONAL CORE
    // --------------------------------------------------------

    AINeuronX_N200_CORE #(
        .DATA_WIDTH   (DATA_WIDTH),
        .VECTOR_LANES (VECTOR_LANES)
    ) u_n200_core (

        .clk          (clk),
        .rst_n        (rst_n),

        .valid_in     (compute_valid_in),
        .ready_in     (compute_ready_in),

        .input_a      (compute_input_a),
        .input_b      (compute_input_b),

        .valid_out    (compute_valid_out),
        .ready_out    (compute_ready_out),

        .output_data  (compute_output_data)

    );

endmodule

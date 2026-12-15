
`timescale 1ns/1ps

module AINeuronX_TILE_XY #(
    parameter int DATA_WIDTH   = 16,
    parameter int VECTOR_LANES = 4,
    parameter int X_ID         = 0,
    parameter int Y_ID         = 0
)(
    input logic clk,
    input logic rst_n,

    // =====================================================
    // FLUJO A: OESTE -> ESTE
    // =====================================================
    input  logic a_in_valid,
    input  logic [DATA_WIDTH*VECTOR_LANES-1:0] a_in_data,
    output logic a_in_ready,

    output logic a_out_valid,
    output logic [DATA_WIDTH*VECTOR_LANES-1:0] a_out_data,
    input  logic a_out_ready,

    // =====================================================
    // FLUJO B: NORTE -> SUR
    // =====================================================
    input  logic b_in_valid,
    input  logic [DATA_WIDTH*VECTOR_LANES-1:0] b_in_data,
    output logic b_in_ready,

    output logic b_out_valid,
    output logic [DATA_WIDTH*VECTOR_LANES-1:0] b_out_data,
    input  logic b_out_ready,

    // =====================================================
    // RESULTADO LOCAL
    // =====================================================
    output logic result_valid,
    output logic [DATA_WIDTH*VECTOR_LANES-1:0] result_data,
    input  logic result_ready,

    // =====================================================
    // OBSERVABILIDAD DE OCUPACION
    // =====================================================
    output logic tile_busy
);

    localparam int VECTOR_WIDTH = DATA_WIDTH * VECTOR_LANES;

    // -----------------------------------------------------
    // Buffers independientes
    // -----------------------------------------------------
    logic [VECTOR_WIDTH-1:0] a_buffer;
    logic [VECTOR_WIDTH-1:0] b_buffer;

    logic a_full;
    logic b_full;

    // Seguimiento de los dos destinos de cada operando
    logic a_local_done;
    logic b_local_done;

    logic a_forward_done;
    logic b_forward_done;

    // -----------------------------------------------------
    // Interfaz del core
    // -----------------------------------------------------
    logic core_valid;
    logic core_ready;
    logic [VECTOR_WIDTH-1:0] core_result;

    // -----------------------------------------------------
    // Ocupacion del tile
    // -----------------------------------------------------
    // Un tile permanece ocupado mientras conserve:
    // - Un operando A.
    // - Un operando B.
    // - Un resultado pendiente de consumo.
    //
    // Esta señal es observabilidad.
    // No modifica los handshakes existentes.
    // -----------------------------------------------------
    assign tile_busy =
        a_full ||
        b_full ||
        result_valid;

    // -----------------------------------------------------
    // Entrada de datos
    // Un buffer lleno no acepta otro dato.
    // -----------------------------------------------------
    assign a_in_ready = !a_full;
    assign b_in_ready = !b_full;

    // -----------------------------------------------------
    // Reenvio independiente
    // -----------------------------------------------------
    assign a_out_valid = a_full && !a_forward_done;
    assign b_out_valid = b_full && !b_forward_done;

    assign a_out_data = a_buffer;
    assign b_out_data = b_buffer;

    // -----------------------------------------------------
    // Sincronizacion para calculo local
    // Ambos operandos deben estar disponibles.
    // -----------------------------------------------------
    assign core_valid =
        a_full &&
        b_full &&
        !a_local_done &&
        !b_local_done;

    // -----------------------------------------------------
    // Core vectorial N200
    // -----------------------------------------------------
    AINeuronX_N200_CORE #(
        .DATA_WIDTH(DATA_WIDTH),
        .VECTOR_LANES(VECTOR_LANES)
    ) u_core (
        .clk         (clk),
        .rst_n       (rst_n),

        .valid_in    (core_valid),
        .ready_in    (core_ready),

        .input_a     (a_buffer),
        .input_b     (b_buffer),

        .valid_out   (result_valid),
        .ready_out   (result_ready),
        .output_data (core_result)
    );

    assign result_data = core_result;

    // -----------------------------------------------------
    // Control de buffers y handshakes
    // -----------------------------------------------------
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            a_buffer       <= '0;
            b_buffer       <= '0;

            a_full         <= 1'b0;
            b_full         <= 1'b0;

            a_local_done   <= 1'b0;
            b_local_done   <= 1'b0;

            a_forward_done <= 1'b0;
            b_forward_done <= 1'b0;
        end else begin

            // Captura del flujo A
            if (a_in_valid && a_in_ready) begin
                a_buffer       <= a_in_data;
                a_full         <= 1'b1;
                a_local_done   <= 1'b0;
                a_forward_done <= 1'b0;
            end

            // Captura del flujo B
            if (b_in_valid && b_in_ready) begin
                b_buffer       <= b_in_data;
                b_full         <= 1'b1;
                b_local_done   <= 1'b0;
                b_forward_done <= 1'b0;
            end

            // Reenvio de A aceptado por el vecino
            if (a_out_valid && a_out_ready)
                a_forward_done <= 1'b1;

            // Reenvio de B aceptado por el vecino
            if (b_out_valid && b_out_ready)
                b_forward_done <= 1'b1;

            // El core acepta el par de operandos
            if (core_valid && core_ready) begin
                a_local_done <= 1'b1;
                b_local_done <= 1'b1;
            end

            // Liberacion independiente de los buffers
            if (a_full && a_local_done && a_forward_done) begin
                a_full <= 1'b0;
            end

            if (b_full && b_local_done && b_forward_done) begin
                b_full <= 1'b0;
            end
        end
    end

endmodule

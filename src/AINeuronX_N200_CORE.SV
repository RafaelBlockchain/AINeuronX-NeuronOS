
`timescale 1ns/1ps

module AINeuronX_N200_CORE #(
    parameter int DATA_WIDTH   = 16,
    parameter int VECTOR_LANES = 4
)(
    input  logic clk,
    input  logic rst_n,

    // Entrada: un par de operandos sincronizados
    input  logic valid_in,
    output logic ready_in,

    input  logic [DATA_WIDTH*VECTOR_LANES-1:0] input_a,
    input  logic [DATA_WIDTH*VECTOR_LANES-1:0] input_b,

    // Salida: resultado vectorial
    output logic valid_out,
    input  logic ready_out,

    output logic [DATA_WIDTH*VECTOR_LANES-1:0] output_data
);

    // Buffer elástico de una posición.
    // Puede aceptar una operación cuando está vacío
    // o cuando el resultado anterior se consume en este ciclo.
    assign ready_in = ~valid_out || ready_out;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_out   <= 1'b0;
            output_data <= '0;
        end else if (ready_in) begin

            valid_out <= valid_in;

            if (valid_in) begin
                for (int lane = 0; lane < VECTOR_LANES; lane++) begin
                    output_data[lane*DATA_WIDTH +: DATA_WIDTH]
                        <= input_a[lane*DATA_WIDTH +: DATA_WIDTH]
                         + input_b[lane*DATA_WIDTH +: DATA_WIDTH];
                end
            end
        end
    end

endmodule

`timescale 1ns / 1ps

// Candado del esquema de Proteus. X[0] = X0 y X[7] = X7.
module candado_digital (
    input  wire [7:0] X,
    input  wire       GUARDAR,   // CLK del 74LS374, despues del inversor
    input  wire       CLK,       // Senal del boton de intento, despues del antirrebote
    input  wire       RESET,     // Borrado asincrono activo en 0
    output wire [3:0] DISPLAY,   // BCD para el display con decodificador de Proteus
    output wire       ABIERTO,
    output wire       BLOQUEADO,
    output wire       ALARMA
);

    reg [7:0] K;
    reg Q2;
    reg Q1;
    reg Q0;
    wire coincide;

    // 74LS374: guardar los ocho bits con un flanco ascendente.
    // Al encender, programar K antes del primer intento.
    always @(posedge GUARDAR) begin
        K <= X;
    end

    assign coincide = (X == K);  // Equivale a las ocho XNOR y su AND.

    assign DISPLAY   = {2'b00, Q1, Q0};
    assign ABIERTO   = Q2;
    assign BLOQUEADO = ~Q2;
    assign ALARMA    = Q1 & Q0;

    // Entradas D de los 74LS74. Los tres flip-flops muestrean el
    // estado anterior en el mismo flanco ascendente de CLK.
    always @(posedge CLK or negedge RESET) begin
        if (!RESET) begin
            {Q2, Q1, Q0} <= 3'b000;
        end else begin
            Q2 <= Q2 | (~ALARMA & coincide);
            Q1 <= ALARMA | ((Q1 ^ Q0) & ~coincide & ~Q2);
            Q0 <= ALARMA | (~Q0 & ~coincide & ~Q2);
        end
    end

endmodule

// Usar este modulo superior si el display recibe a, b, c, d, e, f y g.
module candado_digital_7seg #(
    parameter ANODO_COMUN = 1'b0  // 0 = catodo comun; 1 = anodo comun
) (
    input  wire [7:0] X,
    input  wire       GUARDAR,
    input  wire       CLK,
    input  wire       RESET,
    output wire [6:0] DISPLAY,   // {a, b, c, d, e, f, g}
    output wire       ABIERTO,
    output wire       BLOQUEADO,
    output wire       ALARMA
);

    wire [3:0] digito;
    reg  [6:0] segmentos;

    candado_digital candado (
        .X(X),
        .GUARDAR(GUARDAR),
        .CLK(CLK),
        .RESET(RESET),
        .DISPLAY(digito),
        .ABIERTO(ABIERTO),
        .BLOQUEADO(BLOQUEADO),
        .ALARMA(ALARMA)
    );

    always @* begin
        case (digito)
            4'd0:    segmentos = 7'b1111110;
            4'd1:    segmentos = 7'b0110000;
            4'd2:    segmentos = 7'b1101101;
            4'd3:    segmentos = 7'b1111001;
            default: segmentos = 7'b0000000;
        endcase
    end

    assign DISPLAY = ANODO_COMUN ? ~segmentos : segmentos;

endmodule

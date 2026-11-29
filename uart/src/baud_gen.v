// ---------------------------------------------------------------------------
// baud_gen - генератор імпульсів передискретизації для UART.
// Дробовий (фазовий) акумулятор: на кожному такті до acc додається
// BAUD*OVS; коли сума досягає CLK_HZ, формується імпульс tick і від
// акумулятора віднімається CLK_HZ. Середня частота tick = BAUD*OVS точно,
// без накопичення похибки, навіть якщо CLK_HZ не ділиться націло.
// ---------------------------------------------------------------------------
module baud_gen #(
    parameter integer CLK_HZ = 12_000_000, // частота системного такту, Гц
    parameter integer BAUD   = 115_200,    // швидкість обміну, бод
    parameter integer OVS    = 8           // коефіцієнт передискретизації
) (
    input  wire clk,     // системний такт
    input  wire rst_n,   // асинхронне скидання, активний 0
    output reg  tick     // імпульс тривалістю 1 такт з частотою BAUD*OVS
);
    localparam integer INC = BAUD * OVS;   // приріст акумулятора
    reg [31:0] acc;                        // фазовий акумулятор

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            acc  <= 32'd0;
            tick <= 1'b0;
        end else if (acc + INC >= CLK_HZ) begin
            acc  <= acc + INC - CLK_HZ;    // переповнення: залишок фази
            tick <= 1'b1;
        end else begin
            acc  <= acc + INC;
            tick <= 1'b0;
        end
    end
endmodule

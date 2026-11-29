// ---------------------------------------------------------------------------
// uart_top - верхній рівень для синтезу: спільний baud_gen, передавач
// і приймач. Байт для передачі задається ззовні, прийнятий байт видається
// на виводи разом із прапорцями помилок.
// ---------------------------------------------------------------------------
module uart_top #(
    parameter integer CLK_HZ = 12_000_000,
    parameter integer BAUD   = 115_200
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tx_valid,
    input  wire [7:0] tx_data,
    output wire       tx_ready,
    output wire       txd,
    input  wire       rxd,
    output wire [7:0] rx_data,
    output wire       rx_valid,
    output wire       parity_err,
    output wire       frame_err
);
    wire tick;
    baud_gen #(.CLK_HZ(CLK_HZ), .BAUD(BAUD), .OVS(8)) u_baud (
        .clk(clk), .rst_n(rst_n), .tick(tick));
    uart_tx #(.OVS(8)) u_tx (
        .clk(clk), .rst_n(rst_n), .tick(tick), .tx_valid(tx_valid),
        .tx_data(tx_data), .tx_ready(tx_ready), .txd(txd));
    uart_rx #(.OVS(8)) u_rx (
        .clk(clk), .rst_n(rst_n), .tick(tick), .rxd(rxd), .rx_data(rx_data),
        .rx_valid(rx_valid), .parity_err(parity_err), .frame_err(frame_err));
endmodule

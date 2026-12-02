// ---------------------------------------------------------------------------
// uart_rx - приймач UART формату 8E1 з 8-кратною передискретизацією.
// Вхід rxd синхронізується двома тригерами. Після спадного фронту (а не
// просто низького рівня, тож тривалий 0 після помилки кадру не дає хибного старту) стартового
// біта приймач відраховує OVS/2 імпульсів tick (середина старту), перевіряє
// рівень, а далі читає кожен біт через OVS імпульсів - теж посередині.
// Виходи: rx_data + одноімпульсний rx_valid, прапорці parity_err і frame_err.
// ---------------------------------------------------------------------------
module uart_rx #(
    parameter integer OVS = 8
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick,
    input  wire       rxd,                 // лінія RxD (асинхронна)
    output reg  [7:0] rx_data,             // прийнятий байт
    output reg        rx_valid,            // імпульс 1 такт: байт готовий
    output reg        parity_err,          // помилка парності (разом з rx_valid)
    output reg        frame_err            // стоп-біт = 0 (разом з rx_valid)
);
    localparam [2:0] S_IDLE   = 3'd0,
                     S_START  = 3'd1,
                     S_DATA   = 3'd2,
                     S_PARITY = 3'd3,
                     S_STOP   = 3'd4;

    reg [2:0] state;
    reg [2:0] ovs_cnt;
    reg [2:0] bit_cnt;
    reg [7:0] shreg;
    reg       par_bit;
    reg [2:0] sync;                        // синхронізатор (2 тригери) + попередній стан
    wire      rx_s    = sync[1];
    wire      rx_fall = sync[2] & ~sync[1]; // спадний фронт на синхронізованій лінії

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) sync <= 3'b111;
        else        sync <= {sync[1:0], rxd};
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE; ovs_cnt <= 0; bit_cnt <= 0; shreg <= 0; par_bit <= 0;
            rx_data <= 0; rx_valid <= 0; parity_err <= 0; frame_err <= 0;
        end else begin
            rx_valid <= 1'b0;
            case (state)
                S_IDLE: if (rx_fall) begin         // спадний фронт - можливий старт
                    state   <= S_START;
                    ovs_cnt <= 3'd0;
                end
                S_START: if (tick) begin
                    if (ovs_cnt == OVS/2 - 1) begin    // середина старт-біта
                        ovs_cnt <= 3'd0;
                        if (!rx_s) begin state <= S_DATA; bit_cnt <= 3'd0; end
                        else        state <= S_IDLE;  // завада, не старт
                    end else ovs_cnt <= ovs_cnt + 3'd1;
                end
                S_DATA: if (tick) begin
                    if (ovs_cnt == OVS - 1) begin      // середина біта даних
                        ovs_cnt <= 3'd0;
                        shreg   <= {rx_s, shreg[7:1]}; // LSB приходить першим
                        if (bit_cnt == 3'd7) state <= S_PARITY;
                        else bit_cnt <= bit_cnt + 3'd1;
                    end else ovs_cnt <= ovs_cnt + 3'd1;
                end
                S_PARITY: if (tick) begin
                    if (ovs_cnt == OVS - 1) begin
                        ovs_cnt <= 3'd0;
                        par_bit <= rx_s;
                        state   <= S_STOP;
                    end else ovs_cnt <= ovs_cnt + 3'd1;
                end
                S_STOP: if (tick) begin
                    if (ovs_cnt == OVS - 1) begin      // середина стоп-біта
                        rx_data    <= shreg;
                        rx_valid   <= 1'b1;
                        parity_err <= (^shreg) ^ par_bit; // має бути 0 для парного
                        frame_err  <= ~rx_s;
                        state      <= S_IDLE;
                    end else ovs_cnt <= ovs_cnt + 3'd1;
                end
                default: state <= S_IDLE;
            endcase
        end
    end
endmodule

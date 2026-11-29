// ---------------------------------------------------------------------------
// uart_tx - передавач UART формату 8E1 (8 біт, парний паритет, 1 стоп-біт).
// Тривалість біта = OVS імпульсів tick від baud_gen.
// Інтерфейс керування - рукостискання valid/ready:
//   байт приймається на такті, коли tx_valid = 1 і tx_ready = 1.
// ---------------------------------------------------------------------------
module uart_tx #(
    parameter integer OVS = 8              // імпульсів tick на один біт
) (
    input  wire       clk,
    input  wire       rst_n,               // асинхронне скидання, активний 0
    input  wire       tick,                // імпульс від baud_gen
    input  wire       tx_valid,            // є байт для передачі
    input  wire [7:0] tx_data,             // байт для передачі
    output wire       tx_ready,            // передавач вільний
    output reg        txd                  // лінія TxD (у спокої 1)
);
    // стани скінченного автомата
    localparam [2:0] S_IDLE   = 3'd0,
                     S_START  = 3'd1,
                     S_DATA   = 3'd2,
                     S_PARITY = 3'd3,
                     S_STOP   = 3'd4;

    reg [2:0] state;
    reg [2:0] ovs_cnt;   // лічильник tick у межах біта (0..OVS-1)
    reg [2:0] bit_cnt;   // номер біта даних (0..7)
    reg [7:0] shreg;     // зсувний регістр даних
    reg       parity;    // накопичений парний паритет

    assign tx_ready = (state == S_IDLE);

    // кінець бітового інтервалу: останній tick у біті
    wire bit_end = tick && (ovs_cnt == OVS - 1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state   <= S_IDLE;
            txd     <= 1'b1;
            ovs_cnt <= 3'd0;
            bit_cnt <= 3'd0;
            shreg   <= 8'd0;
            parity  <= 1'b0;
        end else begin
            if (tick) ovs_cnt <= (ovs_cnt == OVS - 1) ? 3'd0 : ovs_cnt + 3'd1;
            case (state)
                S_IDLE: begin
                    txd <= 1'b1;
                    if (tx_valid) begin            // захоплення байта
                        shreg   <= tx_data;
                        parity  <= ^tx_data;       // XOR усіх біт = парний паритет
                        state   <= S_START;
                        ovs_cnt <= 3'd0;
                        txd     <= 1'b0;           // стартовий біт
                    end
                end
                S_START: if (bit_end) begin
                    state   <= S_DATA;
                    bit_cnt <= 3'd0;
                    txd     <= shreg[0];           // перший біт даних (LSB)
                end
                S_DATA: if (bit_end) begin
                    if (bit_cnt == 3'd7) begin
                        state <= S_PARITY;
                        txd   <= parity;
                    end else begin
                        bit_cnt <= bit_cnt + 3'd1;
                        shreg   <= {1'b0, shreg[7:1]};
                        txd     <= shreg[1];
                    end
                end
                S_PARITY: if (bit_end) begin
                    state <= S_STOP;
                    txd   <= 1'b1;                 // стоповий біт
                end
                S_STOP: if (bit_end) state <= S_IDLE;
                default: state <= S_IDLE;
            endcase
        end
    end
endmodule

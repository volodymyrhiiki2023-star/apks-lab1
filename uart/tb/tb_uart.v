// ---------------------------------------------------------------------------
// tb_uart - тестбенч UART 8E1 (12 МГц, 115200 бод).
//  Тест 1: loopback txd -> rxd через uart_top, байти 00, 5A, C3, FF.
//  Тест 2: зовнішній пристрій (задача send_frame) -> окремий приймач:
//          коректний кадр 0x96, кадр з хибним паритетом, кадр зі стоп-бітом 0.
//  Тест 3: короткий імпульс-завада на лінії не повинен давати прийому.
// ---------------------------------------------------------------------------
`timescale 1ns/1ps
module tb_uart;
    localparam real    T_CLK = 1e9 / 12_000_000.0;   // 83.333 нс
    localparam real    T_BIT = 1e9 / 115_200.0;      // 8680.6 нс

    reg clk = 0, rst_n = 0;
    always #(T_CLK/2) clk = ~clk;

    // ---- пристрій під тестом (loopback) ----
    reg        tx_valid = 0;
    reg  [7:0] tx_data  = 0;
    wire       tx_ready, txd;
    wire [7:0] lb_data;
    wire       lb_valid, lb_perr, lb_ferr;
    uart_top dut (.clk(clk), .rst_n(rst_n), .tx_valid(tx_valid), .tx_data(tx_data),
                  .tx_ready(tx_ready), .txd(txd), .rxd(txd), .rx_data(lb_data),
                  .rx_valid(lb_valid), .parity_err(lb_perr), .frame_err(lb_ferr));

    // ---- окремий приймач для кадрів від "зовнішнього пристрою" ----
    reg        ext_line = 1'b1;
    wire       ext_tick;
    wire [7:0] ext_data;
    wire       ext_valid, ext_perr, ext_ferr;
    baud_gen #(.CLK_HZ(12_000_000), .BAUD(115_200), .OVS(8)) u_bg2 (
        .clk(clk), .rst_n(rst_n), .tick(ext_tick));
    uart_rx #(.OVS(8)) u_rx_ext (.clk(clk), .rst_n(rst_n), .tick(ext_tick),
        .rxd(ext_line), .rx_data(ext_data), .rx_valid(ext_valid),
        .parity_err(ext_perr), .frame_err(ext_ferr));

    integer errors = 0, ext_cnt = 0;
    reg [7:0] ext_last; reg ext_perr_l, ext_ferr_l;
    always @(posedge clk) if (ext_valid) begin
        ext_cnt <= ext_cnt + 1; ext_last <= ext_data;
        ext_perr_l <= ext_perr; ext_ferr_l <= ext_ferr;
        $display("%0.2f us: ext rx 0x%02h perr=%0d ferr=%0d", $realtime/1000.0, ext_data, ext_perr, ext_ferr);
    end

    // формування кадру 8E1 на лінії ext_line
    task send_frame(input [7:0] b, input bad_parity, input stop);
        integer i;
        begin
            ext_line = 1'b0; #(T_BIT);                       // старт
            for (i = 0; i < 8; i = i + 1) begin ext_line = b[i]; #(T_BIT); end
            ext_line = (^b) ^ bad_parity; #(T_BIT);          // паритет
            ext_line = stop; #(T_BIT);                       // стоп
            ext_line = 1'b1; #(2*T_BIT);                     // пауза
        end
    endtask

    task check(input cond, input [8*48-1:0] msg);
        if (!cond) begin errors = errors + 1; $display("FAIL: %0s", msg); end
        else $display("ok  : %0s", msg);
    endtask

    reg [7:0] bytes [0:3];
    integer k, c0;
    initial begin
        $dumpfile("tb_uart.vcd");
        $dumpvars(0, tb_uart);
        bytes[0] = 8'h00; bytes[1] = 8'h5A; bytes[2] = 8'hC3; bytes[3] = 8'hFF;
        #(10*T_CLK) rst_n = 1;
        #(20*T_CLK);

        // ---- Тест 1: loopback ----
        for (k = 0; k < 4; k = k + 1) begin
            @(posedge clk); while (!tx_ready) @(posedge clk);
            tx_data <= bytes[k]; tx_valid <= 1'b1;
            @(posedge clk); tx_valid <= 1'b0;
            @(posedge lb_valid); #1;
            $display("%0.2f us: loopback rx 0x%02h perr=%0d ferr=%0d", $realtime/1000.0, lb_data, lb_perr, lb_ferr);
            check(lb_data == bytes[k] && !lb_perr && !lb_ferr, "loopback byte");
        end
        #(3*T_BIT);

        // ---- Тест 2: зовнішні кадри ----
        c0 = ext_cnt; send_frame(8'h96, 1'b0, 1'b1);
        check(ext_cnt == c0+1 && ext_last == 8'h96 && !ext_perr_l && !ext_ferr_l, "ext 0x96 ok");
        c0 = ext_cnt; send_frame(8'h3C, 1'b1, 1'b1);
        check(ext_cnt == c0+1 && ext_last == 8'h3C && ext_perr_l && !ext_ferr_l, "ext 0x3C parity error");
        c0 = ext_cnt; send_frame(8'hA7, 1'b0, 1'b0);
        check(ext_cnt == c0+1 && ext_ferr_l, "ext 0xA7 frame error");
        #(2*T_BIT);

        // ---- Тест 3: завада 1 мкс ----
        c0 = ext_cnt;
        ext_line = 1'b0; #1000; ext_line = 1'b1; #(12*T_BIT);
        check(ext_cnt == c0, "glitch 1us ignored");

        if (errors == 0) $display("ALL TESTS PASSED at %0.2f us", $realtime/1000.0);
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule

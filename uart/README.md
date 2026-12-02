# Лабораторна робота 3 — UART 8E1 на Verilog

Варіант 4, Гій В. Т., КІ-408. Тактова частота 12 МГц, 115 200 бод, формат 8E1, 8-кратна передискретизація (фазовий акумулятор `baud_gen`).

| Каталог | Вміст |
|---|---|
| `src/` | `baud_gen.v`, `uart_tx.v`, `uart_rx.v`, `uart_top.v` |
| `tb/` | тестбенч `tb_uart.v` (5 перевірок) |
| `reports/` | лог симуляції, статистика синтезу, звіт nextpnr |
| `img/` | осцилограми з GTKWave |

## Запуск симуляції (OSS CAD Suite)

```
iverilog -g2012 -o sim src/baud_gen.v src/uart_tx.v src/uart_rx.v src/uart_top.v tb/tb_uart.v
vvp sim
gtkwave tb_uart.vcd
```

Результат: `ALL TESTS PASSED at 866.74 us`. Синтез для iCE40 HX8K: 185 логічних комірок (2 %), Fmax = 107,20 МГц.

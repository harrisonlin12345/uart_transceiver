
module uart_transceiver #(
    parameter int CLK_FREQ = 50_000_000,
    parameter int BAUD_RATE = 1_000_000
)(
    input  logic       clk,
    input  logic       rst,

    input  logic       tx_start,
    input  logic [7:0] tx_data,
    output logic       tx_serial,
    output logic       tx_busy,

    input  logic       rx_serial,
    output logic [7:0] rx_data,
    output logic       rx_valid
);

    uart_tx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) tx_inst (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_serial(tx_serial),
        .tx_busy(tx_busy)
    );

    uart_rx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) rx_inst (
        .clk(clk),
        .rst(rst),
        .rx_serial(tx_serial),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );

endmodule

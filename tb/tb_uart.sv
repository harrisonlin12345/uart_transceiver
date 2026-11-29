
`timescale 1ns/1ps

module tb_uart;

    logic clk = 0;
    logic rst = 1;

    logic tx_start = 0;
    logic [7:0] tx_data = 0;

    logic tx_serial;
    logic tx_busy;

    logic [7:0] rx_data;
    logic rx_valid;

    // 50 MHz clock: 20 ns period
    always #10 clk = ~clk;

    // UART transceiver
    uart_transceiver dut (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_serial(tx_serial),
        .tx_busy(tx_busy),

        // Connect transmitter to receiver
        .rx_serial(tx_serial),

        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );

    initial begin
        // Reset
        repeat (5) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // Send byte 0xA5
        @(negedge clk);
        tx_data = 8'hA5;
        tx_start = 1;

        @(negedge clk);
        tx_start = 0;

        // Wait for reception
        wait(rx_valid == 1);

        if (rx_data == 8'hA5)
            $display("PASS: Received %h", rx_data);
        else
            $error("FAIL: Received %h", rx_data);

        $finish;
    end

    // Timeout protection
    initial begin
        #1_000_000;
        $fatal(1, "Simulation timed out");
    end

endmodule


module uart_rx #(
    parameter int CLK_FREQ = 50_000_000,
    parameter int BAUD_RATE = 115200
)(
    input  logic       clk,
    input  logic       rst,
    input  logic       rx_serial,
    output logic [7:0] rx_data,
    output logic       rx_valid
);

    localparam int CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
    localparam int HALF_BIT = CLKS_PER_BIT / 2;
    localparam int COUNT_W = $clog2(CLKS_PER_BIT + 1);

    typedef enum logic [1:0] {
        IDLE, START, DATA, STOP
    } state_t;

    state_t state;

    logic [COUNT_W-1:0] clk_count;
    logic [2:0] bit_index;
    logic [7:0] data_reg;

    // Synchronize asynchronous RX input
    (* async_reg = "true" *) logic rx_meta;
    (* async_reg = "true" *) logic rx_sync;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end else begin
            rx_meta <= rx_serial;
            rx_sync <= rx_meta;
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            state     <= IDLE;
            clk_count <= 0;
            bit_index <= 0;
            data_reg  <= 0;
            rx_data   <= 0;
            rx_valid  <= 0;
        end else begin
            rx_valid <= 0;

            case (state)

                IDLE: begin
                    clk_count <= 0;

                    if (rx_sync == 1'b0)
                        state <= START;
                end

                START: begin
                    if (clk_count == HALF_BIT - 1) begin
                        clk_count <= 0;

                        if (rx_sync == 1'b0) begin
                            bit_index <= 0;
                            state <= DATA;
                        end else
                            state <= IDLE;
                    end else
                        clk_count <= clk_count + 1;
                end

                DATA: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;
                        data_reg[bit_index] <= rx_sync;

                        if (bit_index == 7)
                            state <= STOP;
                        else
                            bit_index <= bit_index + 1;
                    end else
                        clk_count <= clk_count + 1;
                end

                STOP: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;

                        if (rx_sync == 1'b1) begin
                            rx_data <= data_reg;
                            rx_valid <= 1'b1;
                        end

                        state <= IDLE;
                    end else
                        clk_count <= clk_count + 1;
                end

            endcase
        end
    end

endmodule

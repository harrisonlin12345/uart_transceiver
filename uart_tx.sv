
module uart_tx #(
    parameter int CLK_FREQ = 50_000_000,
    parameter int BAUD_RATE = 115200
)(
    input  logic       clk,
    input  logic       rst,
    input  logic       tx_start,
    input  logic [7:0] tx_data,
    output logic       tx_serial,
    output logic       tx_busy
);

    localparam int CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
    localparam int COUNT_W = $clog2(CLKS_PER_BIT + 1);

    typedef enum logic [1:0] {
        IDLE, START, DATA, STOP
    } state_t;

    state_t state;

    logic [COUNT_W-1:0] clk_count;
    logic [2:0] bit_index;
    logic [7:0] data_reg;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            state     <= IDLE;
            clk_count <= 0;
            bit_index <= 0;
            data_reg  <= 0;
            tx_serial <= 1'b1;
            tx_busy   <= 1'b0;
        end else begin
            case (state)

                IDLE: begin
                    tx_serial <= 1'b1;
                    tx_busy   <= 1'b0;
                    clk_count <= 0;

                    if (tx_start) begin
                        data_reg  <= tx_data;
                        tx_busy   <= 1'b1;
                        tx_serial <= 1'b0;
                        state     <= START;
                    end
                end

                START: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;
                        bit_index <= 0;
                        tx_serial <= data_reg[0];
                        state     <= DATA;
                    end else
                        clk_count <= clk_count + 1;
                end

                DATA: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;

                        if (bit_index == 7) begin
                            tx_serial <= 1'b1;
                            state <= STOP;
                        end else begin
                            bit_index <= bit_index + 1;
                            tx_serial <= data_reg[bit_index + 1'b1];
                        end
                    end else
                        clk_count <= clk_count + 1;
                end

                STOP: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;
                        state <= IDLE;
                    end else
                        clk_count <= clk_count + 1;
                end

            endcase
        end
    end

endmodule

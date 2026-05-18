module uart #(
parameter WORD_LEN=8,
parameter BAUD_RATE=9600,
parameter XTAL_CLK=50000000
)(
input wire sys_clk,
input wire sys_rst_l,
input wire xmitH,
input wire [WORD_LEN-1:0] xmit_dataH,
output wire uart_XMIT_dataH,
output wire xmit_doneH,
output wire xmit_active,
output wire uart_REC_dataH,
output wire rec_readyH,
output wire rec_busy,
output wire [WORD_LEN-1:0] rec_dataH
);
wire uart_clk;
baud_gen #(.BAUD_RATE(BAUD_RATE),.XTAL_CLK(XTAL_CLK)) BAUD(.sys_clk(sys_clk),.sys_rst_l(sys_rst_l),.uart_clk(uart_clk));
tx_code #(.WORD_LEN(WORD_LEN)) TX(.xmit_dataH(xmit_dataH),.xmitH(xmitH),.uart_clk(uart_clk),.sys_rst_l(sys_rst_l),.xmit_doneH(xmit_doneH),.uart_xmit_dataH(uart_XMIT_dataH),.xmit_active(xmit_active));
rx_code #(.WORD_LEN(WORD_LEN)) RX(.uart_rec_dataH(uart_REC_dataH),.uart_clk(uart_clk),.sys_rst_l(sys_rst_l),.rec_readyH(rec_readyH),.rec_busy(rec_busy),.rec_dataH(rec_dataH));
endmodule

//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: saviksha
// 
// Create Date:
// Design Name: uart
// Module Name: tx_code
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module tx_code #(
parameter WORD_LEN = 8
)(
input wire [WORD_LEN-1:0] xmit_dataH,
input wire xmitH,
input wire uart_clk,
input wire sys_rst_l,
output reg xmit_doneH,
output reg uart_xmit_dataH,
output reg xmit_active
);
localparam IDLE=2'd0;
localparam START=2'd1;
localparam SHIFT=2'd2;
localparam STOP=2'd3;
    reg [2:0] state;
reg [WORD_LEN-1:0] shift_reg;
reg [$clog2(WORD_LEN)-1:0] bit_count;
reg [3:0] uart_count;
always @(posedge uart_clk or negedge sys_rst_l)
    begin
    if(!sys_rst_l)
        begin
            state<=IDLE;
            bit_count<=0;
            uart_count<=0;
            shift_reg<=0;
            xmit_doneH<=1'b0;
            uart_xmit_dataH<=1'b1;
            xmit_active<=1'b0;
        end
    else
    begin
        case(state)
        IDLE:
        begin
            xmit_active<=1'b0;
            uart_xmit_dataH<=1'b1;
            uart_count<=0;
            bit_count<=0;
            if(xmitH==1'b1)
            begin
                xmit_doneH<=1'b0;
                shift_reg<=xmit_dataH;
                uart_xmit_dataH<=1'b0;
                xmit_active<=1'b1;
                state<=START;
            end
        end
        START:
        begin
            xmit_active<=1'b1;
            if(uart_count==4'd15)
            begin
                uart_xmit_dataH<=shift_reg[0];
                uart_count<=0;
                state<=SHIFT;
            end
            else
            begin
                uart_count<=uart_count+1;
            end
        end
        SHIFT:
        begin
            xmit_active<=1'b1;
            if(uart_count==4'd15)
            begin
                shift_reg<=shift_reg>>1;
                uart_count<=0;
                if(bit_count==WORD_LEN-1)
                begin
                    uart_xmit_dataH<=1'b1;
                    state<=STOP;
                end
                else
                begin
                    bit_count<=bit_count+1;
                    uart_xmit_dataH<=shift_reg[1];
                end
            end
            else
            begin
                uart_count<=uart_count+1;
            end
        end
        STOP:
            begin
            xmit_active<=1'b1;
            if(uart_count==4'd15)
            begin
                xmit_doneH<=1'b1;
                xmit_active<=1'b0;
                uart_count<=0;
                state<=IDLE;
            end
            else
            begin
                uart_count<=uart_count+1;
            end
        end
        default:
        begin
            state<=IDLE;
            bit_count<=0;
            uart_count<=0;
            shift_reg<=0;
            uart_xmit_dataH<=1'b1;
            xmit_doneH<=1'b0;
            xmit_active<=1'b0;
        end
        endcase
    end
end
endmodule

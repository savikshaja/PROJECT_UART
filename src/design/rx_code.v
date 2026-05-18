
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: saviksha
// 
// Create Date: 05/13/2026 11:40:40 AM
// Design Name: uart_rx
// Module Name: rx_code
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

module rx_code #(
parameter WORD_LEN = 8
)(
input wire uart_rec_dataH,
input wire uart_clk,
input wire sys_rst_l,
output reg rec_readyH,
output reg rec_busy,
output reg [WORD_LEN-1:0] rec_dataH
);
localparam IDLE=2'd0;
localparam SHIFT=2'd1;
localparam STOP=2'd2;
reg [1:0] state;
reg rec_ff1;
reg rec_ff2;
reg [$clog2(WORD_LEN)-1:0] bit_count;
reg [3:0] uart_count;
reg [WORD_LEN-1:0] shift_reg;
always @(posedge uart_clk or negedge sys_rst_l)
begin
    if(!sys_rst_l)
    begin
        rec_ff1<=1'b1;
        rec_ff2<=1'b1;
    end
    else
    begin
        rec_ff1<=uart_rec_dataH;
        rec_ff2<=rec_ff1;
    end
end
always @(posedge uart_clk or negedge sys_rst_l)
begin
    if(!sys_rst_l)
    begin
        state<=IDLE;
        shift_reg<=0;
        rec_dataH<=0;
        rec_readyH<=1'b0;
        rec_busy<=1'b0;
        bit_count<=0;
        uart_count<=0;
    end
    else
    begin
        case(state)
        IDLE:
        begin
            rec_busy<=1'b0;
            bit_count<=0;
            uart_count<=0;
            shift_reg<=0;
            if(rec_ff2==1'b0)
            begin
                rec_readyH<=1'b0;
                rec_busy<=1'b1;
                state<=SHIFT;
            end
        end
        SHIFT:
        begin
            rec_busy<=1'b1;
            if(uart_count==4'd15)
            begin
                uart_count<=0;
                shift_reg<={rec_ff2,shift_reg[WORD_LEN-1:1]};
                if(bit_count==WORD_LEN-1)
                begin
		    bit_count<=0;
                    state<=STOP;
                end
                else
                begin
                    bit_count<=bit_count+1;
                end
            end
            else
            begin
            /*    if(uart_count==4'd7)
                begin
                    shift_reg<={rec_ff2,shift_reg[WORD_LEN-1:1]};
                end*/
                uart_count<=uart_count+1;
            end
        end
        STOP:
        begin
            rec_busy<=1'b1;
            if(uart_count==4'd15)
            begin
                uart_count<=0;
                if(rec_ff2==1'b1)
                begin
                    rec_dataH<=shift_reg;
                    rec_readyH<=1'b1;
                end
                    rec_busy<=1'b0;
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
            shift_reg<=0;
            rec_dataH<=0;
            rec_readyH<=1'b0;
            rec_busy<=1'b0;
            bit_count<=0;
            uart_count<=0;
        end
        endcase
    end
end
endmodule

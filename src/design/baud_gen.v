//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: saviksha
// 
// Create Date: 05/12/2026 02:25:25 PM
// Design Name:uart baud generation 
// Module Name: baud_gen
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


module baud_gen #(parameter BAUD_RATE=115200,XTAL_CLK=50000000)
(
input wire sys_clk,
input wire sys_rst_l,
output reg uart_clk
    );
    
    parameter clk_div=XTAL_CLK/(BAUD_RATE*16*2);
    parameter CW = $clog2(clk_div);
    
    reg [CW-1:0] baud_count;
    
    always@(posedge sys_clk or negedge sys_rst_l)
    begin
        if(!sys_rst_l)
        begin
            uart_clk<=0;   //output of sampling
            baud_count<=0;      //baud count
        end
        else
        begin
            if(baud_count==clk_div-1)
            begin
                uart_clk<=~uart_clk;
                baud_count<=0;
            end
            else
            baud_count<=baud_count+1;
        end
    end
endmodule

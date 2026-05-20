module uart_ref_model #(parameter b=8)(
input sys_clk,
input baud_en,
input rst,
input xmitH,
input [b-1:0] data_in,
input serial_in,
output reg [b-1:0] exp_rec_dataH,
output reg exp_rec_readyH,
output reg exp_rec_busy,
output reg exp_xmit_active,
output reg exp_xmit_doneH
);

localparam IDLE=2'd0;
localparam SHIFT=2'd1;
localparam STOP=2'd2;

reg [1:0] tx_state;
reg [b-1:0] tx_shift_reg;
reg [$clog2(b)-1:0] tx_bit_count;
reg [3:0] tx_uart_count;

reg [1:0] rx_state;
reg rx_ff1;
reg rx_ff2;
reg [b-1:0] rx_shift_reg;
reg [$clog2(b)-1:0] rx_bit_count;
reg [3:0] rx_uart_count;

always @(posedge sys_clk or negedge rst)
begin
    if(!rst)
    begin
        rx_ff1<=1'b1;
        rx_ff2<=1'b1;
    end
    else
    begin
        rx_ff1<=serial_in;
        rx_ff2<=rx_ff1;
    end
end

always @(posedge sys_clk or negedge rst)
begin
    if(!rst)
    begin
        tx_state<=IDLE;
        tx_shift_reg<=0;
        tx_bit_count<=0;
        tx_uart_count<=0;
        exp_xmit_active<=1'b0;
        exp_xmit_doneH<=1'b0;
    end
    else if(baud_en)
    begin
        case(tx_state)

        IDLE:
        begin
            exp_xmit_active<=1'b0;
            tx_uart_count<=0;
            tx_bit_count<=0;

            if(xmitH)
            begin
                tx_shift_reg<=data_in;
                exp_xmit_active<=1'b1;
                exp_xmit_doneH<=1'b0;
                tx_state<=SHIFT;
            end
        end

        SHIFT:
        begin
            exp_xmit_active<=1'b1;

            if(tx_uart_count==4'd15)
            begin
                tx_uart_count<=0;
                tx_shift_reg<=tx_shift_reg>>1;

                if(tx_bit_count==b-1)
                begin
                    tx_bit_count<=0;
                    tx_state<=STOP;
                end
                else
                begin
                    tx_bit_count<=tx_bit_count+1'b1;
                end
            end
            else
            begin
                tx_uart_count<=tx_uart_count+1'b1;
            end
        end

        STOP:
        begin
            if(tx_uart_count==4'd15)
            begin
                tx_uart_count<=0;
                exp_xmit_doneH<=1'b1;
                exp_xmit_active<=1'b0;
                tx_state<=IDLE;
            end
            else
            begin
                tx_uart_count<=tx_uart_count+1'b1;
            end
        end

        default:
        begin
            tx_state<=IDLE;
            tx_shift_reg<=0;
            tx_bit_count<=0;
            tx_uart_count<=0;
            exp_xmit_active<=1'b0;
            exp_xmit_doneH<=1'b0;
        end

        endcase
    end
end

always @(posedge sys_clk or negedge rst)
begin
    if(!rst)
    begin
        rx_state<=IDLE;
        rx_shift_reg<=0;
        exp_rec_dataH<=0;
        exp_rec_readyH<=1'b0;
        exp_rec_busy<=1'b0;
        rx_bit_count<=0;
        rx_uart_count<=0;
    end
    else if(baud_en)
    begin
        case(rx_state)

        IDLE:
        begin
            exp_rec_busy<=1'b0;
            rx_bit_count<=0;
            rx_uart_count<=0;
            rx_shift_reg<=0;

            if(rx_ff2==1'b0)
            begin
                exp_rec_readyH<=1'b0;
                exp_rec_busy<=1'b1;
                rx_state<=SHIFT;
            end
        end

        SHIFT:
        begin
            exp_rec_busy<=1'b1;

            if(rx_uart_count==4'd15)
            begin
                rx_uart_count<=0;
                rx_shift_reg<={rx_ff2,rx_shift_reg[b-1:1]};

                if(rx_bit_count==b-1)
                begin
                    rx_bit_count<=0;
                    rx_state<=STOP;
                end
                else
                begin
                    rx_bit_count<=rx_bit_count+1'b1;
                end
            end
            else
            begin
                rx_uart_count<=rx_uart_count+1'b1;
            end
        end

        STOP:
        begin
            exp_rec_busy<=1'b1;

            if(rx_uart_count==4'd15)
            begin
                rx_uart_count<=0;

                if(rx_ff2==1'b1)
                begin
                    exp_rec_dataH<=rx_shift_reg;
                    exp_rec_readyH<=1'b1;
                end

                exp_rec_busy<=1'b0;
                rx_state<=IDLE;
            end
            else
            begin
                rx_uart_count<=rx_uart_count+1'b1;
            end
        end

        default:
        begin
            rx_state<=IDLE;
            rx_shift_reg<=0;
            exp_rec_dataH<=0;
            exp_rec_readyH<=1'b0;
            exp_rec_busy<=1'b0;
            rx_bit_count<=0;
            rx_uart_count<=0;
        end

        endcase
    end
end

endmodule

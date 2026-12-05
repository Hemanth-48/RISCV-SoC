module baud_rate_generator #(parameter clk_freq=100000000, parameter baud_rate=115200, parameter oversample=16)(clk,rst,tx_enb,rx_enb);
input clk,rst;
output reg tx_enb,rx_enb;
localparam  TX_LIMIT =clk_freq/baud_rate ;
localparam RX_LIMIT= clk_freq/(baud_rate*oversample);
reg [$clog2(TX_LIMIT)-1:0] counter_tx;
reg [$clog2(RX_LIMIT)-1:0] counter_rx;
always @(posedge clk or posedge rst)
begin
    if(rst)begin tx_enb<=0; rx_enb<=0; counter_tx<=0; counter_rx<=0; end
    else begin
        if(counter_tx == TX_LIMIT-1)begin counter_tx <=1'b0; tx_enb <=1'b1; end
        else begin tx_enb <=1'b0; counter_tx <= counter_tx + 1'b1; end
        if(counter_rx == RX_LIMIT-1) begin counter_rx<=1'b0; rx_enb<=1'b1; end
        else begin counter_rx <= counter_rx+1'b1; rx_enb <= 1'b0; end
    end
end
endmodule

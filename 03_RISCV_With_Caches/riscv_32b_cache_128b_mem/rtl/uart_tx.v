module uart_tx(clk,wr_enb,rst,tx_enb,data_in,tx,busy);
input clk,wr_enb,rst,tx_enb;
input [7:0] data_in;
output reg tx;
output busy;
parameter idle_s =2'b00 , start_s =2'b01 , data_s = 2'b10 ,stop_s = 2'b11;
reg [7:0] data ;
reg [2:0] index;
reg [1:0] state;
always @(posedge clk or posedge rst )begin
    if(rst) begin tx <= 1'b1; state <= idle_s; data <=0; index <=0; end
    else begin
        case(state) 
              idle_s : begin
                if(wr_enb) begin state <= start_s; data <= data_in; index <=3'd0; end
                else state <= idle_s;
              end
              start_s :begin
                if(tx_enb) begin tx <=1'b0; state <=data_s; end
                else state <= start_s;
              end
              data_s : begin
                if(tx_enb) begin
                    if(index == 3'd7) state <= stop_s;
                    else index <= index+ 1'b1;
                    tx <= data[index];
                end
              end
              stop_s : begin
                if(tx_enb) begin tx<=1'b1; state <= idle_s; end
              end
              default :begin state <= idle_s; tx <=1'b1; end
        endcase
    end
end
assign busy = (state != idle_s);
endmodule

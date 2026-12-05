module mc_mem(clk,addr,data_in,we,data_out);

input we, clk;
input [31:0] addr , data_in;
output [31:0] data_out;

reg [31:0] ram [0:31]; 
assign data_out = ram[addr[6:2]];

always @ (posedge clk) begin
    if (we) ram[addr[6:2]] <= data_in;
end



endmodule
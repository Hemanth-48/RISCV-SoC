module sc_dmem(clk,addr,data_in,wr_mem,mem_out);

input [31:0] addr,data_in;
input wr_mem,clk;
output [31:0] mem_out;

reg [31:0] ram [31:0];

always @ (posedge clk)
if (wr_mem) ram[addr[6:2]] = data_in; 

assign mem_out = ram[addr[6:2]];


endmodule
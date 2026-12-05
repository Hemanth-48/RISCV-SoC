module pl_dmem(clk,addr,data_in,wr_mem,mem_out);

input [31:0] addr,data_in;
input wr_mem,clk;
output [31:0] mem_out;

reg [31:0] ram [31:0];

always @ (posedge clk) begin
if (wr_mem) ram[addr[6:2]] <= data_in; 
end

integer i;
initial begin // initialize memory
for (i = 0; i < 32; i = i + 1)
ram[i] = 0;
// ram[word_addr] = data // (byte_addr) item in data array
ram[5'h14] = 32'h000000f2; // (50) data[0]
ram[5'h15] = 32'h0000000e; // (54) data[1]
ram[5'h16] = 32'h00000200; // (58) data[2]
ram[5'h17] = 32'hffffffff; // (5c) data[3]
// ram[5'h18] the sum stored by sw instruction
end



assign mem_out = ram[addr[6:2]];


endmodule
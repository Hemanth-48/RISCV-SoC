`include "mc_mem.v"
`include "mc_cpu.v"
module mc_computer(clk,rst,pc,instr_out,mem_adr,alu_out,data_out,q);

input clk,rst;
output [31:0] pc ,instr_out,mem_adr,alu_out,data_out;
output [3:0] q;

wire we;
wire[31:0] mem_data;


mc_mem m1(.clk(clk),.addr(mem_adr),.data_in(data_out),.we(we),.data_out(mem_data));

mc_cpu m2(.clk(clk),.rst(rst),.fromm(mem_data),.pc(pc),.instr_out(instr_out),
          .mem_adr(mem_adr),.alu_out(alu_out),.data_out(data_out),.wr_mem(we),.q(q));


endmodule
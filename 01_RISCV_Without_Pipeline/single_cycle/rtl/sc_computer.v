`include "s_cpu.v"
`include "sc_dmem.v"
`include "sc_instr_mem.v"

module sc_computer(clk,rst,alu_out,instr,mem,pc);

input clk;
input rst;
output [31:0] alu_out;
output [31:0] instr;
output [31:0] mem;
output [31:0] pc;

wire [31:0] instruction;
assign instr = instruction;

wire wr_mem;
wire [31:0] data_out;

s_cpu i0(.clk(clk),.rst(rst),.instr(instruction),.mem(mem),.wr_mem(wr_mem),.alu_out(alu_out),.data_out(data_out),.pc(pc));

sc_instr_mem i1 (.a(pc),.instr(instruction));


sc_dmem i2(.clk(clk),.addr(alu_out),.data_in(data_out),.wr_mem(wr_mem),.mem_out(mem));


endmodule
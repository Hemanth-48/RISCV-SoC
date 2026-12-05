`include "pl_dmem.v"
module pl_stage_mem(m_wr_mem,mal,md,clk,mm);

input m_wr_mem,clk;
input [31:0] mal;
input [31:0]md;
output [31:0] mm;


pl_dmem pl_dmem1(.clk(clk),.addr(mal),.data_in(md),.wr_mem(m_wr_mem),.mem_out(mm));


endmodule 
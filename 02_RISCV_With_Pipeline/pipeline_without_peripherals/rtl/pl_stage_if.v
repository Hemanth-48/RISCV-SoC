`include "pl_instr_mem.v"
module pl_stage_if(pcsrc,pc,bra,jalra,jala,nxt_pc,pc_4,ins);

input [1:0] pcsrc;
input [31:0] pc;
output [31:0] nxt_pc,pc_4;
input [31:0] bra, jalra,jala;
output [31:0] ins;

//pc_4
assign pc_4 = pc + 32'h4; 

//nxt_pc

assign nxt_pc = (pcsrc==2'b00) ? pc_4 : (pcsrc==2'b01) ? bra :(pcsrc==2'b10) ? jalra : jala;

///instruction memory

pl_instr_mem ist_mem(.a(pc), .inst(ins));

endmodule
`include "pl_alu.v"
module pl_stage_exe(ea,eb,e_pc_4,e_aluc,e_call,eal);

input [31:0] ea,eb,e_pc_4;
input e_call;
input [3:0] e_aluc;
output [31:0] eal;

wire [31:0] ealu;
pl_alu pl_alu11(.a(ea),.b(eb),.aluc(e_aluc),.alu_out(ealu));
assign eal = e_call ? e_pc_4 : ealu;

endmodule
module jalra_adr(q_a,instr,jalra);

input [31:0] q_a;
input [31:0] instr;
output [31:0] jalra;

wire [31:0] s_imm ={{20{instr[31]}}, instr[31:20]};
wire [31:0] target = q_a + s_imm; 
assign  jalra = target & 32'hFFFFFFFE;

endmodule
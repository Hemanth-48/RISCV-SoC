module jala_adr(pc,instr,jala);

input [31:0] instr,pc;
output [31:0] jala;

wire [31:0]  offset_1 = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
assign  jala = pc + offset_1;

endmodule
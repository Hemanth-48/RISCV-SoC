module bra_adr(pc,instr,bra);

input [31:0] instr,pc;
output [31:0]  bra;

wire [31:0]  offset = {{20{instr[31]}},instr[7],instr[30:25],instr[11:8],1'b0};

assign bra=pc+offset; 

endmodule
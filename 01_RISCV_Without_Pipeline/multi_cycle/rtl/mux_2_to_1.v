module mux_2_to_1(a,b,s,op);

input s;
input [31:0] a,b;
output [31:0] op;

assign op = s ? a : b;

endmodule
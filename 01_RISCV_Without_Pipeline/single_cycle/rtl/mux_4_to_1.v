module mux_4_to_1(a,b,c,d,s,op);

input [31:0] a,b,c,d;
input [1:0] s;
output [31:0] op;

assign op = (s==2'b00) ? a : (s==2'b01) ? b :(s==2'b10) ? c : d;

endmodule
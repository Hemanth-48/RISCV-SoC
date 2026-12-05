module pl_alu(a,b,aluc,alu_out);
input [31:0] a,b;
input [3:0] aluc;
output reg [31:0] alu_out;
always @(*) begin
    alu_out=32'd0;
    casex(aluc)
        4'bx000: alu_out = a + b;
        4'bx001: alu_out = a - b;
        4'bx010: alu_out =($signed(a) < $signed(b)) ? 31'd1 : 32'd0 ;
        4'b1011: alu_out = a ^ b;
        4'bx100: alu_out = a | b;
        4'bx101: alu_out = a & b;
        4'b0011: alu_out = a << b[4:0];
        4'b0111: alu_out = a >> b[4:0];
        4'b1111: alu_out = $signed(a) >>> b[4:0];
        4'bx110: alu_out = b;
    endcase
end
endmodule

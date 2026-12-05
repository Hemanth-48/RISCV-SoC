module d_ff_32(clk,rst,a,op);

input clk,rst;
input[31:0] a;
output reg[31:0] op;

always @(posedge clk or posedge rst) begin
    if (rst) op<=32'd0;
    else op <= a;
end
endmodule
module dff_e_32(clk,rst,s,a,op);

input clk,rst,s;
input [31:0] a;
output reg [31:0] op;

always @(posedge clk or posedge rst)
begin
    if(rst) op<=0;
    else begin
        if(s)op<=a;
        else op<= op;
    end
end

endmodule
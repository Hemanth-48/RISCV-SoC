module prog_counter(clk,rst,nxt_pc,pc);

input clk,rst;
input [31:0] nxt_pc;
output reg [31:0] pc;

always @(posedge clk or posedge rst)
begin
    if(rst) pc<=0;
    else    pc<=nxt_pc;
end

endmodule
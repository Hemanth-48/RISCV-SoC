module pl_reg_pc(nxt_pc,wpcir,clk,rst,pc);

input clk,rst;
input [31:0] nxt_pc;
input wpcir;
output reg [31:0] pc;

always @(posedge clk or posedge rst) begin
    if(rst) pc<=0;
    else
    begin 
        if(wpcir) pc<= nxt_pc;
    end
    
end
endmodule
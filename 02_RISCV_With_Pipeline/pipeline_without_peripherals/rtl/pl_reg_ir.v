module pl_reg_ir(pc,pc_4,ins,wpcir,clk,rst,dpc,dpc_4,inst);

input [31:0] pc,pc_4,ins;
input clk,rst,wpcir;

output reg [31:0] dpc,dpc_4,inst;

always @(posedge clk or posedge rst) begin
    if(rst)begin
        dpc<=0;
        dpc_4 <=0;
        inst <=0;
    end
    else begin
        if(wpcir)  begin
            dpc<=pc;
            dpc_4 <=pc_4;
            inst <=ins;
        end

    end
end


endmodule
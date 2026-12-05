module pl_reg_de(cancel,wr_reg,m_to_reg,wr_mem,call,aluc,rd,dpc_4,da,db,dd,clk,rst,
                e_cancel,e_wr_reg,e_m_to_reg,e_wr_mem,e_call,e_aluc,e_rd,e_pc_4,ea,eb,ed);


input cancel,wr_reg,m_to_reg,wr_mem,call,clk,rst;
input [3:0] aluc;
input [4:0] rd;
input [31:0] dpc_4,da,db,dd;

output reg e_cancel,e_wr_reg,e_m_to_reg,e_wr_mem,e_call;
output reg [3:0] e_aluc;
output reg [4:0] e_rd;
output reg [31:0] e_pc_4,ea,eb,ed;


always @(posedge clk or posedge rst) begin
    if(rst)begin
        e_cancel<=0;
        e_wr_reg <=0;
        e_m_to_reg <=0;
        e_wr_mem<=0;
        e_call <=0;
        e_aluc <=0;
        e_rd<=0;
        e_pc_4<=0;
        ea <=0;
        eb <=0;
        ed <=0;
    end
    else begin
        e_cancel<=cancel;
        e_wr_reg <=wr_reg;
        e_m_to_reg <=m_to_reg;
        e_wr_mem<=wr_mem;
        e_call <=call;
        e_aluc <=aluc;
        e_rd<=rd;
        e_pc_4<=dpc_4;
        ea <=da;
        eb <=db;
        ed <=dd;
    end
    
end
endmodule

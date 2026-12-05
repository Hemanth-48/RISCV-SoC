module pl_reg_em(e_wr_reg,e_m_to_reg,e_wr_mem,eal,ed,e_rd,clk,rst,m_wr_reg,m_m_to_reg,m_wr_mem,mal,md,m_rd);

input clk,rst,e_wr_reg,e_m_to_reg,e_wr_mem;
output reg m_wr_reg,m_m_to_reg,m_wr_mem;
input [31:0] eal,ed;
input [4:0] e_rd;

output reg [31:0] mal,md;
output reg[4:0] m_rd;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        mal<=0;
        md<=0;
        m_rd<=0;
        m_wr_reg<=0;
        m_m_to_reg<=0;
        m_wr_mem<=0;
    end
    else begin
        mal<=eal;
        md<=ed;
        m_rd<=e_rd;
        m_wr_reg<=e_wr_reg;
        m_m_to_reg<=e_m_to_reg;
        m_wr_mem<=e_wr_mem;
    end

end



endmodule

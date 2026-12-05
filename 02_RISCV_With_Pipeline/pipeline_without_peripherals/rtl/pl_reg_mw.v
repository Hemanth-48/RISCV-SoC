module pl_reg_mw(m_wr_reg,m_m_to_reg,mm,mal,m_rd,clk,rst,w_wr_reg,w_m_to_reg,wm,wal,w_rd);

input m_wr_reg,m_m_to_reg,clk,rst;
input [31:0] mm,mal;
input [4:0] m_rd;

output reg [31:0]  wm,wal;
output reg [4:0] w_rd;
output reg w_wr_reg,w_m_to_reg;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        w_rd<=0;
        wm<=0;
        wal<=0;
        w_wr_reg<=0;
        w_m_to_reg<=0;
    end
    else begin
        w_rd<=m_rd;
        wm<=mm;
        wal<=mal;
        w_wr_reg<=m_wr_reg;
        w_m_to_reg<=m_m_to_reg;
    end
end
endmodule


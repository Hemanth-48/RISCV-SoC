`timescale 1ns/1ps
module pl_reg_em(
    input clk, input rst, input en, input e_wr_reg, input e_m_to_reg, input e_wr_mem,
    input [31:0] eal, input [31:0] ed, input [4:0] e_rd,
    output reg m_wr_reg, output reg m_m_to_reg, output reg m_wr_mem,
    output reg [31:0] mal, output reg [31:0] md, output reg [4:0] m_rd
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            mal <= 32'd0; md <= 32'd0; m_rd <= 5'd0;
            m_wr_reg <= 1'b0; m_m_to_reg <= 1'b0; m_wr_mem <= 1'b0;
        end
        else if (en) begin
            mal <= eal; md <= ed; m_rd <= e_rd;
            m_wr_reg <= e_wr_reg; m_m_to_reg <= e_m_to_reg; m_wr_mem <= e_wr_mem;
        end
    end
endmodule

`timescale 1ns/1ps
module pl_reg_mw(
    input clk, input rst, input en, input m_wr_reg, input m_m_to_reg,
    input [31:0] mm, input [31:0] mal, input [4:0] m_rd,
    output reg w_wr_reg, output reg w_m_to_reg, output reg [31:0] wm, output reg [31:0] wal, output reg [4:0] w_rd
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            w_rd <= 5'd0; wm <= 32'd0; wal <= 32'd0; w_wr_reg <= 1'b0; w_m_to_reg <= 1'b0;
        end
        else if (en) begin
            w_rd <= m_rd; wm <= mm; wal <= mal; w_wr_reg <= m_wr_reg; w_m_to_reg <= m_m_to_reg;
        end
    end
endmodule

`timescale 1ns/1ps
module pl_reg_de(
    input clk, input rst, input en, input cancel, input wr_reg, input m_to_reg, input wr_mem, input call,
    input [3:0] aluc, input [4:0] rd, input [31:0] dpc_4, input [31:0] da, input [31:0] db, input [31:0] dd,
    output reg e_cancel, output reg e_wr_reg, output reg e_m_to_reg, output reg e_wr_mem, output reg e_call,
    output reg [3:0] e_aluc, output reg [4:0] e_rd, output reg [31:0] e_pc_4, output reg [31:0] ea,
    output reg [31:0] eb, output reg [31:0] ed
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            e_cancel <= 1'b0; e_wr_reg <= 1'b0; e_m_to_reg <= 1'b0; e_wr_mem <= 1'b0; e_call <= 1'b0;
            e_aluc <= 4'b0; e_rd <= 5'b0; e_pc_4 <= 32'b0; ea <= 32'b0; eb <= 32'b0; ed <= 32'b0;
        end
        else if (en) begin
            e_cancel <= cancel; e_wr_reg <= wr_reg; e_m_to_reg <= m_to_reg; e_wr_mem <= wr_mem; e_call <= call;
            e_aluc <= aluc; e_rd <= rd; e_pc_4 <= dpc_4; ea <= da; eb <= db; ed <= dd;
        end
    end
endmodule

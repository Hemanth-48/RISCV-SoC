`include "pl_instr_mem.v"
`include "i_cache.v"

module pl_stage_if #(
    parameter I_INDEX_BITS   = 3,      // I-cache: 2**I_INDEX_BITS lines (3 -> 8 lines = 32 B)
    parameter I_LAT          = 3,
    parameter IMEM_ADDR_BITS = 5,      // instruction ROM: 2**IMEM_ADDR_BITS words (5 -> 128 B)
    parameter IMEM_INIT_FILE = ""
)(
    input         clk,
    input         rst,
    input  [1:0]  pcsrc,
    input  [31:0] pc,
    input  [31:0] bra,
    input  [31:0] jalra,
    input  [31:0] jala,
    output [31:0] nxt_pc,
    output [31:0] pc_4,
    output [31:0] ins,
    output        i_ready,
    output [31:0] i_acc_cnt,
    output [31:0] i_hit_cnt
);

//pc_4
assign pc_4 = pc + 32'h4;

//nxt_pc
assign nxt_pc = (pcsrc==2'b00) ? pc_4 : (pcsrc==2'b01) ? bra : (pcsrc==2'b10) ? jalra : jala;

// backing instruction store (ROM)
wire [31:0] rom_inst;
pl_instr_mem #(.ADDR_BITS(IMEM_ADDR_BITS), .INIT_FILE(IMEM_INIT_FILE)) ist_mem(.a(pc), .inst(rom_inst));

// instruction cache in front of it
i_cache #(.INDEX_BITS(I_INDEX_BITS), .LAT(I_LAT)) u_icache(
    .clk(clk), .rst(rst),
    .pc(pc), .rom_inst(rom_inst),
    .inst(ins), .i_ready(i_ready),
    .acc_cnt(i_acc_cnt), .hit_cnt(i_hit_cnt)
);

endmodule

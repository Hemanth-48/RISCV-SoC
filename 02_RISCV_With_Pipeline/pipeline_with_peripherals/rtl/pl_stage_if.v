`include "pl_instr_mem.v"

module pl_stage_if #(
    parameter IMEM_ADDR_BITS = 5,      // instruction ROM: 2**IMEM_ADDR_BITS words (5 -> 128 B)
    parameter IMEM_INIT_FILE = ""
)(
    input  [1:0]  pcsrc,
    input  [31:0] pc,
    input  [31:0] bra,
    input  [31:0] jalra,
    input  [31:0] jala,
    output [31:0] nxt_pc,
    output [31:0] pc_4,
    output [31:0] ins
);

//pc_4
assign pc_4 = pc + 32'h4;

//nxt_pc
assign nxt_pc = (pcsrc==2'b00) ? pc_4 : (pcsrc==2'b01) ? bra : (pcsrc==2'b10) ? jalra : jala;

// instruction ROM (direct, no I-cache)
pl_instr_mem #(.ADDR_BITS(IMEM_ADDR_BITS), .INIT_FILE(IMEM_INIT_FILE)) ist_mem(.a(pc), .inst(ins));

endmodule

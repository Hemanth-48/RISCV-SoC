// Replacement for pl_instr_mem: word-addressed, 64 entries (was 32) because
// the sinc program is 40 instructions -- addr[6:2] (32 words) is too small.
// Loaded from sinc_prog.hex, produced by gen_data.py from sinc_prog.asm.
module pl_instr_mem(a, ins);
input  [31:0] a;
output [31:0] ins;

reg [31:0] rom [0:63];
initial $readmemh("sinc_prog.hex", rom);

assign ins = rom[a[7:2]];
endmodule

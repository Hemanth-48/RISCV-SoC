module sc_instr_mem(a, instr);
input  [31:0] a;
output [31:0] instr;
reg [31:0] rom [0:31];
integer i;
initial begin
    for (i = 0; i < 32; i = i + 1) rom[i] = 32'd0;
    rom[5'h00] = 32'h00100293; // (00) addi x5, x0, 1
    rom[5'h01] = 32'h06400313; // (04) addi x6, x0, 100
    rom[5'h02] = 32'h00000393; // (08) addi x7, x0, 0
    rom[5'h03] = 32'h005383b3; // (0c) add  x7, x7, x5
    rom[5'h04] = 32'h00128293; // (10) addi x5, x5, 1
    rom[5'h05] = 32'h005324b3; // (14) slt  x9, x6, x5
    rom[5'h06] = 32'h00049463; // (18) bne  x9, x0, exit
    rom[5'h07] = 32'hff1ff06f; // (1c) jal  x0, loop
    rom[5'h08] = 32'h04000413; // (20) addi x8, x0, 0x40
    rom[5'h09] = 32'h00742023; // (24) sw   x7, 0(x8)
    rom[5'h0a] = 32'h0000006f; // (28) jal  x0, end
end
assign instr = rom[a[6:2]];
endmodule

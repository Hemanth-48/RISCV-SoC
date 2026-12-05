module pl_instr_mem(a, inst);
input  [31:0] a;
output [31:0] inst;
reg [31:0] rom [0:31];
integer i;
initial begin
    for (i = 0; i < 32; i = i + 1) rom[i] = 32'd0;
    $readmemh("same_prog.hex", rom);
end
assign inst = rom[a[6:2]];
endmodule

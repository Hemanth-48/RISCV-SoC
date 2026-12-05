// Replacement for pl_dmem: word-addressed, 256 entries (was 32) so the
// program's fixed layout fits:
//   x[n]    words   0.. 7   (byte 0x000)
//   h[i]    words  16..47   (byte 0x040)
//   y[k]    words  64..95   (byte 0x100)
//   done    word     128    (byte 0x200)
// Preloaded from sinc_data.hex (x and h only -- y/done are computed by the CPU).
module pl_dmem(clk, addr, data_in, wr_mem, mem_out);
input  [31:0] addr, data_in;
input  wr_mem, clk;
output [31:0] mem_out;

reg [31:0] ram [0:255];
integer i;
initial begin
    for (i = 0; i < 256; i = i + 1) ram[i] = 0;
    $readmemh("sinc_data.hex", ram);
end

always @(posedge clk) if (wr_mem) ram[addr[9:2]] <= data_in;
assign mem_out = ram[addr[9:2]];
endmodule

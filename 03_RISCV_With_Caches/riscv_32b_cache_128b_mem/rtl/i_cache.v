// ============================================================================
// i_cache : direct-mapped instruction cache, 1 word per line (read-only)
//
//   index = pc[INDEX_BITS+1:2]     tag = pc[31:INDEX_BITS+2]
//   hit   -> instruction returned combinationally, i_ready = 1 (no stall)
//   miss  -> i_ready = 0 for LAT cycles while the backing store "responds";
//            on the LAT-th stable cycle the word is delivered straight from the
//            backing store (i_ready = 1) and written into the cache.
//
//   The miss counter restarts whenever pc changes (branch/jump redirect while a
//   refill is in progress), so a stale refill can never fill the wrong line.
//   There is NO combinational path from i_ready back to anything that feeds
//   hit/miss, so no loops.
//
//   LAT >= 1.   acc_cnt = distinct fetch addresses presented,
//               hit_cnt = how many of them hit on first presentation.
// ============================================================================
module i_cache #(
    parameter INDEX_BITS = 3,        // 2**INDEX_BITS lines (3 -> 8 lines = 32 B)
    parameter LAT        = 3         // backing-store latency in cycles (>=1)
)(
    input         clk,
    input         rst,
    input  [31:0] pc,
    input  [31:0] rom_inst,          // backing-store word at pc (combinational)
    output [31:0] inst,
    output        i_ready,
    output reg [31:0] acc_cnt,
    output reg [31:0] hit_cnt
);

localparam DEPTH = 1 << INDEX_BITS;
localparam TAG_W = 30 - INDEX_BITS;

reg               c_valid [0:DEPTH-1];
reg [TAG_W-1:0]   c_tag   [0:DEPTH-1];
reg [31:0]        c_data  [0:DEPTH-1];

wire [INDEX_BITS-1:0] index = pc[INDEX_BITS+1:2];
wire [TAG_W-1:0]      tag   = pc[31:INDEX_BITS+2];

wire hit  = c_valid[index] & (c_tag[index] == tag);
wire miss = ~hit;

reg  [31:0] pc_q;                       // pc one cycle ago
wire        pc_changed = (pc != pc_q);

reg  [7:0]  cnt;
wire        refill_done = miss & ~pc_changed & (cnt == LAT-1);

assign i_ready = hit | refill_done;
assign inst    = hit ? c_data[index] : rom_inst;

integer i;
always @(posedge clk or posedge rst) begin
    if (rst) begin
        for (i = 0; i < DEPTH; i = i + 1) begin
            c_valid[i] <= 1'b0;
            c_tag[i]   <= {TAG_W{1'b0}};
            c_data[i]  <= 32'd0;
        end
        pc_q    <= 32'hFFFF_FFFF;       // forces the first fetch to count
        cnt     <= 8'd0;
        acc_cnt <= 32'd0;
        hit_cnt <= 32'd0;
    end else begin
        pc_q <= pc;

        if (hit | pc_changed | refill_done) cnt <= 8'd0;
        else                                cnt <= cnt + 8'd1;

        if (refill_done) begin
            c_valid[index] <= 1'b1;
            c_tag[index]   <= tag;
            c_data[index]  <= rom_inst;
        end

        if (pc_changed) begin
            acc_cnt <= acc_cnt + 32'd1;
            if (hit) hit_cnt <= hit_cnt + 32'd1;
        end
    end
end

endmodule

module dff_e_32(clk,rst,s,a,op);

input clk,rst,s;
input [31:0] a;
output reg [31:0] op;

always @(posedge clk or posedge rst)
begin
    if(rst) op<=0;
    else begin
        if(s)op<=a;
        else op<= op;
    end
end

endmodule

module d_ff_32(clk,rst,a,op);

input clk,rst;
input[31:0] a;
output reg[31:0] op;

always @(posedge clk or posedge rst) begin
    if (rst) op<=32'd0;
    else op <= a;
end
endmodule

// ============================================================================
// d_cache : direct-mapped, write-through, no-write-allocate data cache
//   2**INDEX_BITS lines x 1 word.  index = p_a[INDEX_BITS+1:2], tag = p_a[31:INDEX_BITS+2]
// ============================================================================
module d_cache #(
    parameter INDEX_BITS = 3           // 3 -> 8 lines (32 B of data)
)(
    input         clk,
    input         rst,
    input  [31:0] p_a,
    input  [31:0] p_dout,
    output [31:0] p_din,
    input         p_strobe,
    input         p_rw,
    input         uncached,
    output        p_ready,
    output [31:0] m_a,
    output [31:0] m_din,
    input  [31:0] m_dout,
    output        m_strobe,
    output        m_rw,
    input         m_ready,
    output reg [31:0] acc_cnt,
    output reg [31:0] hit_cnt
);

localparam DEPTH = 1 << INDEX_BITS;
localparam TAG_W = 30 - INDEX_BITS;

reg               d_valid [0:DEPTH-1];
reg [TAG_W-1:0]   d_tags  [0:DEPTH-1];
reg [31:0]        d_data  [0:DEPTH-1];

wire [TAG_W-1:0]      d_tag   = p_a[31:INDEX_BITS+2];
wire [INDEX_BITS-1:0] index   = p_a[INDEX_BITS+1:2];

wire        valid     = d_valid[index];
wire        tag_match = (d_tags[index] == d_tag);

wire cache_hit  = p_strobe & ~uncached & valid & tag_match;
wire cache_miss = p_strobe & ~uncached & (~valid | ~tag_match);

wire c_write = ~uncached & ((p_rw & cache_hit) | (~p_rw & cache_miss & m_ready));

wire [31:0] c_din = p_rw ? p_dout : m_dout;

assign m_a     = p_a;
assign m_din   = p_dout;
assign m_rw    = p_rw;
assign m_strobe = p_strobe & (uncached | p_rw | cache_miss);

assign p_ready = (cache_hit & ~p_rw) |
                 (cache_miss & ~p_rw & m_ready) |
                 (p_rw & (cache_hit | cache_miss) & m_ready) |
                 (p_strobe & uncached & m_ready);

assign p_din = (cache_hit & ~uncached) ? d_data[index] : m_dout;

integer i;
always @(posedge clk or posedge rst) begin
    if (rst) begin
        for (i = 0; i < DEPTH; i = i + 1) begin
            d_valid[i] <= 1'b0;
            d_tags[i]  <= {TAG_W{1'b0}};
            d_data[i]  <= 32'b0;
        end
        acc_cnt <= 32'b0;
        hit_cnt <= 32'b0;
    end
    else begin
        if (c_write) begin
            d_valid[index] <= 1'b1;
            d_tags[index]  <= d_tag;
            d_data[index]  <= c_din;
        end
        if (p_strobe && p_ready && !uncached) begin
            acc_cnt <= acc_cnt + 1;
            if (cache_hit) hit_cnt <= hit_cnt + 1;
        end
    end
end
endmodule

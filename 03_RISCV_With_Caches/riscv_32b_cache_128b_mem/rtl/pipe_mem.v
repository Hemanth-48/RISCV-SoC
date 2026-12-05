`include "address_decoder.v"
`include "mem_latency.v"
`include "d_cache.v"
`include "gpio_controller.v"
`include "uart_mmio.v"
`include "pl_dmem.v"
module pipe_mem #(
    parameter UART_CLK_FREQ = 50_000_000,
    parameter UART_BAUD     = 9600,
    parameter RAM_LAT       = 3,
    parameter DMEM_ADDR_BITS = 5,      // data RAM: 2**DMEM_ADDR_BITS words (5 -> 128 B)
    parameter D_INDEX_BITS   = 3       // D-cache: 2**D_INDEX_BITS lines (3 -> 8 lines = 32 B)
)(
    input         clk,
    input         rst,
    input  [31:0] mal,
    input  [31:0] md,
    input  [4:0]  m_rd,
    input         m_wr_reg,
    input         m_m_to_reg,
    input         m_wr_mem,
    input  [7:0]  gpio_in_data,
    output [7:0]  gpio_out,
    output [7:0]  gpio_direction,
    output        uart_tx_out,
    output [31:0] mm,
    output        p_ready,
    output [31:0] o_mal,
    output [4:0]  o_mrd,
    output o_m_wr_reg,
    output o_m_m_to_reg
);
    wire p_strobe = m_wr_mem | (m_wr_reg & m_m_to_reg);
    wire uart_sel, gpio_sel, mem_sel;
    address_decoder #(.ADDR_BITS(DMEM_ADDR_BITS)) u_dec(
        .address(mal), .valid(p_strobe),
        .uart_sel(uart_sel), .gpio_sel(gpio_sel), .mem_sel(mem_sel)
    );
    wire uncached = p_strobe & ~mem_sel;
    wire [31:0] m_a, m_din, m_dout;
    wire        m_strobe, m_rw;
    wire [31:0] ram_dout, gpio_rdata, uart_rdata;
    wire        ram_ready, m_ready;
    wire ram_req = m_strobe & mem_sel;
    mem_latency #(.LAT(RAM_LAT)) u_lat(
        .clk(clk), .rst(rst),
        .req(ram_req), .ready(ram_ready)
    );
    assign m_ready = ram_req ? ram_ready : 1'b1;
    assign m_dout = mem_sel  ? ram_dout :
                    gpio_sel ? gpio_rdata :
                    uart_sel ? uart_rdata : 32'd0;
    d_cache #(.INDEX_BITS(D_INDEX_BITS)) u_cache(
        .clk(clk), .rst(rst),
        .p_a(mal), .p_dout(md), .p_din(mm),
        .p_strobe(p_strobe), .p_rw(m_wr_mem), .uncached(uncached), .p_ready(p_ready),
        .m_a(m_a), .m_din(m_din), .m_dout(m_dout),
        .m_strobe(m_strobe), .m_rw(m_rw), .m_ready(m_ready),
        .acc_cnt(), .hit_cnt()
    );
    pl_dmem #(.ADDR_BITS(DMEM_ADDR_BITS)) u_ram(
        .addr(m_a), .data_in(m_din), .clk(clk),
        .wr_mem(m_strobe & m_rw & mem_sel & m_ready),
        .mem_out(ram_dout)
    );
    gpio_controller u_gpio(
        .clk(clk), .rst(rst),
        .wr_en(m_strobe & m_rw & gpio_sel), .address(m_a), .write_data(m_din),
        .gpio_in_data(gpio_in_data), .gpio_out(gpio_out), .gpio_direction(gpio_direction),
        .read_data(gpio_rdata)
    );
    uart_mmio #(.CLK_FREQ(UART_CLK_FREQ), .BAUD(UART_BAUD)) u_uart(
        .clk(clk), .rst(rst),
        .wr_en(m_strobe & m_rw & uart_sel), .address(m_a), .write_data(m_din),
        .read_data(uart_rdata), .tx(uart_tx_out)
    );
    assign o_mal=mal; assign o_mrd=m_rd; assign o_m_wr_reg=m_wr_reg; assign o_m_m_to_reg=m_m_to_reg;
endmodule

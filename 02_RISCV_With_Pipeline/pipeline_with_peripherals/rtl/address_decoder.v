module address_decoder #(
    parameter ADDR_BITS = 5            // must match pl_dmem: RAM = 4 << ADDR_BITS bytes (5 -> 128 B)
)(
    input  [31:0] address,
    input         valid,
    output        uart_sel,
    output        gpio_sel,
    output        mem_sel
);

    localparam [31:0] RAM_BYTES = 32'd4 << ADDR_BITS;

    assign uart_sel  = valid && (address >= 32'h1000_0000) && (address <= 32'h1000_000C);
    assign gpio_sel  = valid && (address >= 32'h1000_0010) && (address <= 32'h1000_001C);
    assign mem_sel   = valid && (address <  RAM_BYTES);        // RAM: 0x0000_0000 .. RAM_BYTES-1

endmodule

`include "uart_tx.v"
`include "baud_rate_generator.v"
`timescale 1ns/1ps
module uart_mmio #(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD     = 19200
)(
    input clk, input rst, input wr_en, input [31:0] address, input [31:0] write_data,
    output [31:0] read_data, output tx
);
    wire en;
    wire busy;
    baud_rate_generator #(.clk_freq(CLK_FREQ), .baud_rate(BAUD)) u_baud(
        .clk(clk), .rst(rst), .tx_enb(en), .rx_enb()
    );
    wire tx_wr = wr_en && (address == 32'h1000_0000);
    uart_tx u_tx(
        .clk(clk), .rst(rst), .wr_enb(tx_wr), .tx_enb(en),
        .data_in(write_data[7:0]), .tx(tx), .busy(busy)
    );
    assign read_data = (address == 32'h1000_0004) ? {31'd0, busy} : 32'd0;
endmodule

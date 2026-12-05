`timescale 1ns/1ps
`include "pl_computer.v"
// Demo program (running average -> UART + LED).  Uses demo_fast.hex = the built-in demo with the
// LED delay shortened so it simulates quickly.  Decodes the UART pin at 19200 baud 8N1 and checks
// that the first 16 characters are ABCDEFGHABCDEFGH, that the LED toggles and GPIO direction = 0xFF.
module tb_demo_uart;
    reg clk = 0, rst = 0;
    wire [31:0] pc, inst, eal, mal, wres;
    wire [7:0]  go, gd;
    wire        tx;

    pl_computer #(.IMEM_INIT_FILE("demo_fast.hex")) uut (
        .clk(clk), .rst(rst), .gpio_in_data(8'd0), .gpio_out(go), .gpio_direction(gd),
        .uart_tx_out(tx), .pc(pc), .inst(inst), .eal(eal), .mal(mal), .wres(wres));

    always #5 clk = ~clk;
    initial begin #2 rst = 1; #10 rst = 0; end

    localparam BIT_NS = 52080;                 // 100 MHz / 19200 = 5208 clocks per bit
    integer i, n, led_toggles, errors;
    reg [7:0] ch;
    reg [7:0] got [0:15];

    initial led_toggles = 0;
    always @(go) if (!rst) led_toggles = led_toggles + 1;

    initial begin
        n = 0; errors = 0;
        #100;
        while (n < 16) begin
            @(negedge tx);                     // start bit
            #(BIT_NS*3/2);                     // middle of data bit 0
            for (i = 0; i < 8; i = i + 1) begin ch[i] = tx; #BIT_NS; end
            got[n] = ch;
            $display("%0t ns  UART byte 0x%h '%c'   LED(gpio_out)=%h", $time, ch, ch, go);
            n = n + 1;
        end
        for (i = 0; i < 16; i = i + 1)
            if (got[i] !== (8'd65 + (i % 8))) begin errors = errors + 1; $display("FAIL char %0d got 0x%h exp 0x%h", i, got[i], 8'd65 + (i % 8)); end
        if (gd !== 8'hFF)        begin errors = errors + 1; $display("FAIL gpio_direction=%h exp ff", gd); end
        if (led_toggles < 8)     begin errors = errors + 1; $display("FAIL LED toggled only %0d times", led_toggles); end
        $display("I-cache: acc=%0d hit=%0d   D-cache: acc=%0d hit=%0d", uut.i_acc_cnt, uut.i_hit_cnt,
                 uut.mem_stage.u_cache.acc_cnt, uut.mem_stage.u_cache.hit_cnt);
        if (errors == 0) $display("RESULT: PASS"); else $display("RESULT: FAIL (%0d errors)", errors);
        $finish;
    end

    initial begin #20_000_000; $display("TIMEOUT: UART output not complete"); $display("RESULT: FAIL"); $finish; end
endmodule

`timescale 1ns/1ps
`include "pl_computer.v"

module tb_same_cache;
    reg clk = 0;
    reg rst = 0;
    wire [31:0] pc, inst, eal, mal, wres;
    wire [7:0] go, gd;
    wire tx;

    pl_computer #(.IMEM_INIT_FILE("same_prog.hex")) dut(
        .clk(clk), .rst(rst),
        .gpio_in_data(8'd0), .gpio_out(go), .gpio_direction(gd), .uart_tx_out(tx),
        .pc(pc), .inst(inst), .eal(eal), .mal(mal), .wres(wres)
    );

    always #5 clk = ~clk;

    integer cycles = 0;
    integer done = 0;
    integer errors = 0;

    always @(posedge clk) begin
        if (!rst && !done) begin
            cycles = cycles + 1;
            if (inst === 32'h0000006f && !dut.e_cancel) done = 1;
        end
    end

    task chk(input [255:0] name, input [31:0] got, input [31:0] exp);
        begin
            if (got !== exp) begin
                errors = errors + 1;
                $display("FAIL %-12s got=%08h exp=%08h", name, got, exp);
            end else begin
                $display("PASS %-12s = %08h (%0d)", name, got, $signed(got));
            end
        end
    endtask

    initial begin
        #2 rst = 1;
        #10 rst = 0;
        while (!done && cycles < 10000) @(posedge clk);
        repeat (20) @(posedge clk);
        #1;
        $display("=== 03 Pipeline With Caches (sum 1..100 = 5050) ===");
        $display("INFO cycles_to_finish = %0d  I-cache(acc=%0d hit=%0d)  D-cache(acc=%0d hit=%0d)",
                 cycles, dut.i_acc_cnt, dut.i_hit_cnt,
                 dut.mem_stage.u_cache.acc_cnt, dut.mem_stage.u_cache.hit_cnt);
        if (pc !== 32'h00000028 && pc !== 32'h0000002c) begin
            errors = errors + 1;
            $display("FAIL %-12s got=%08h exp=00000028/2c", "pc", pc);
        end else begin
            $display("PASS %-12s = %08h", "pc", pc);
        end
        chk("x5_cnt",    dut.id_stage.reg_file.reg_file[5],   32'd101);
        chk("x6_limit",  dut.id_stage.reg_file.reg_file[6],   32'd100);
        chk("x7_sum",    dut.id_stage.reg_file.reg_file[7],   32'd5050);
        chk("x8_addr",   dut.id_stage.reg_file.reg_file[8],   32'h00000040);
        chk("result",    dut.mem_stage.u_ram.ram[16],         32'd5050);
        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule

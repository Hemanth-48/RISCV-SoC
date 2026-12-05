`timescale 1ns/1ps
`include "sc_computer.v"

module tb_same_sc;
    reg clk = 0;
    reg rst = 1;
    wire [31:0] alu_out, instr, mem, pc;

    sc_computer dut(
        .clk(clk), .rst(rst),
        .alu_out(alu_out), .instr(instr), .mem(mem), .pc(pc)
    );

    always #5 clk = ~clk;

    integer cycles = 0;
    integer done = 0;
    integer errors = 0;

    always @(posedge clk) begin
        if (!rst && !done) begin
            cycles = cycles + 1;
            if (pc === 32'h00000028) done = 1;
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
        repeat (2) @(posedge clk);
        #1 rst = 0;
        while (!done && cycles < 2000) @(posedge clk);
        repeat (2) @(posedge clk);
        #1;
        $display("=== 01 Single-Cycle (sum 1..100 = 5050) ===");
        $display("INFO cycles_to_finish = %0d", cycles);
        chk("pc",        pc,                      32'h00000028);
        chk("x5_cnt",    dut.i0.i2.reg_file[5],   32'd101);
        chk("x6_limit",  dut.i0.i2.reg_file[6],   32'd100);
        chk("x7_sum",    dut.i0.i2.reg_file[7],   32'd5050);
        chk("x8_addr",   dut.i0.i2.reg_file[8],   32'h00000040);
        chk("result",    dut.i2.ram[16],          32'd5050);
        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule

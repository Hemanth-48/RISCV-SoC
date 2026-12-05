`timescale 1ns/1ps
`include "mc_computer.v"

module tb_same_mc;
    reg clk = 0;
    reg rst = 1;
    wire [31:0] pc, instr_out, mem_adr, alu_out, data_out;
    wire [3:0] q;

    mc_computer dut(
        .clk(clk), .rst(rst),
        .pc(pc), .instr_out(instr_out), .mem_adr(mem_adr),
        .alu_out(alu_out), .data_out(data_out), .q(q)
    );

    always #5 clk = ~clk;

    integer cycles = 0;
    integer done = 0;
    integer errors = 0;
    integer i;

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
        for (i = 0; i < 32; i = i + 1) dut.m1.ram[i] = 32'd0;
        dut.m1.ram[5'h00] = 32'h00100293; // (00) addi x5, x0, 1
        dut.m1.ram[5'h01] = 32'h06400313; // (04) addi x6, x0, 100
        dut.m1.ram[5'h02] = 32'h00000393; // (08) addi x7, x0, 0
        dut.m1.ram[5'h03] = 32'h005383b3; // (0c) add  x7, x7, x5
        dut.m1.ram[5'h04] = 32'h00128293; // (10) addi x5, x5, 1
        dut.m1.ram[5'h05] = 32'h005324b3; // (14) slt  x9, x6, x5
        dut.m1.ram[5'h06] = 32'h00049463; // (18) bne  x9, x0, exit
        dut.m1.ram[5'h07] = 32'hff1ff06f; // (1c) jal  x0, loop
        dut.m1.ram[5'h08] = 32'h04000413; // (20) addi x8, x0, 0x40
        dut.m1.ram[5'h09] = 32'h00742023; // (24) sw   x7, 0(x8)
        dut.m1.ram[5'h0a] = 32'h0000006f; // (28) jal  x0, end

        repeat (2) @(posedge clk);
        #1 rst = 0;
        while (!done && cycles < 5000) @(posedge clk);
        repeat (5) @(posedge clk);
        #1;
        $display("=== 01 Multi-Cycle (sum 1..100 = 5050) ===");
        $display("INFO cycles_to_finish = %0d", cycles);
        chk("pc",        pc,                      32'h00000028);
        chk("x5_cnt",    dut.m2.i2.reg_file[5],   32'd101);
        chk("x6_limit",  dut.m2.i2.reg_file[6],   32'd100);
        chk("x7_sum",    dut.m2.i2.reg_file[7],   32'd5050);
        chk("x8_addr",   dut.m2.i2.reg_file[8],   32'h00000040);
        chk("result",    dut.m1.ram[16],          32'd5050);
        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule

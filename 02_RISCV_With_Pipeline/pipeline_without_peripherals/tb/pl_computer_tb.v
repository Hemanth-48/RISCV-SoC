`timescale 1ns/1ps
`include "pl_computer.v"
module tb_pl_computer;

    reg clk, rst;
    wire [31:0] pc, inst, eal, mal, wres;

    integer i, k;
    integer errors = 0;
    integer checks = 0;
    integer wn = 0;          // register write-backs seen so far
    integer mn = 0;          // memory writes seen so far

    pl_computer uut (
        .clk(clk), .rst(rst),
        .pc(pc), .inst(inst), .eal(eal), .mal(mal), .wres(wres)
    );

    always #5 clk = ~clk;    // 10 ns period

    // ---------------- waveform dump ----------------
    initial begin
        $timeformat(-9, 0, " ns", 7);
        $dumpfile("pl_computer.vcd");
        $dumpvars(0, tb_pl_computer);
        // arrays are not dumped by default -- add the words explicitly
        for (k = 0; k < 32; k = k + 1) begin
            $dumpvars(0, uut.id_stage.reg_file.reg_file[k]);
            $dumpvars(0, uut.mem_stage.pl_dmem1.ram[k]);
        end
    end

    // ---------------- golden register-write trace ----------------
    reg [4:0]  exp_rd  [0:53];
    reg [31:0] exp_val [0:53];
    initial begin
        exp_rd[0] = 1; exp_val[0] = 32'h00000000;
        exp_rd[1] = 4; exp_val[1] = 32'h00000050;
        exp_rd[2] = 5; exp_val[2] = 32'h00000004;
        exp_rd[3] = 1; exp_val[3] = 32'h00000010;
        exp_rd[4] = 6; exp_val[4] = 32'h00000000;
        exp_rd[5] = 9; exp_val[5] = 32'h000000f2;
        exp_rd[6] = 4; exp_val[6] = 32'h00000054;
        exp_rd[7] = 6; exp_val[7] = 32'h000000f2;
        exp_rd[8] = 5; exp_val[8] = 32'h00000003;
        exp_rd[9] = 9; exp_val[9] = 32'h0000000e;
        exp_rd[10] = 4; exp_val[10] = 32'h00000058;
        exp_rd[11] = 6; exp_val[11] = 32'h00000100;
        exp_rd[12] = 5; exp_val[12] = 32'h00000002;
        exp_rd[13] = 9; exp_val[13] = 32'h00000200;
        exp_rd[14] = 4; exp_val[14] = 32'h0000005c;
        exp_rd[15] = 6; exp_val[15] = 32'h00000300;
        exp_rd[16] = 5; exp_val[16] = 32'h00000001;
        exp_rd[17] = 9; exp_val[17] = 32'hffffffff;
        exp_rd[18] = 4; exp_val[18] = 32'h00000060;
        exp_rd[19] = 6; exp_val[19] = 32'h000002ff;
        exp_rd[20] = 5; exp_val[20] = 32'h00000000;
        exp_rd[21] = 9; exp_val[21] = 32'h000002ff;
        exp_rd[22] = 8; exp_val[22] = 32'h0000029f;
        exp_rd[23] = 5; exp_val[23] = 32'h00000003;
        exp_rd[24] = 5; exp_val[24] = 32'h00000002;
        exp_rd[25] = 8; exp_val[25] = 32'hffffffff;
        exp_rd[26] = 8; exp_val[26] = 32'hfffffaaa;
        exp_rd[27] = 9; exp_val[27] = 32'hffffffff;
        exp_rd[28] = 10; exp_val[28] = 32'hffffffff;
        exp_rd[29] = 4; exp_val[29] = 32'hffffffff;
        exp_rd[30] = 8; exp_val[30] = 32'h00000000;
        exp_rd[31] = 7; exp_val[31] = 32'hffffffff;
        exp_rd[32] = 5; exp_val[32] = 32'h00000001;
        exp_rd[33] = 8; exp_val[33] = 32'hffffffff;
        exp_rd[34] = 8; exp_val[34] = 32'hfffffaaa;
        exp_rd[35] = 9; exp_val[35] = 32'hffffffff;
        exp_rd[36] = 10; exp_val[36] = 32'hffffffff;
        exp_rd[37] = 4; exp_val[37] = 32'hffffffff;
        exp_rd[38] = 8; exp_val[38] = 32'h00000000;
        exp_rd[39] = 7; exp_val[39] = 32'hffffffff;
        exp_rd[40] = 5; exp_val[40] = 32'h00000000;
        exp_rd[41] = 8; exp_val[41] = 32'hffffffff;
        exp_rd[42] = 8; exp_val[42] = 32'hfffffaaa;
        exp_rd[43] = 9; exp_val[43] = 32'hffffffff;
        exp_rd[44] = 10; exp_val[44] = 32'hffffffff;
        exp_rd[45] = 4; exp_val[45] = 32'hffffffff;
        exp_rd[46] = 8; exp_val[46] = 32'h00000000;
        exp_rd[47] = 7; exp_val[47] = 32'hffffffff;
        exp_rd[48] = 5; exp_val[48] = 32'hffffffff;
        exp_rd[49] = 8; exp_val[49] = 32'hffff8000;
        exp_rd[50] = 8; exp_val[50] = 32'h80000000;
        exp_rd[51] = 8; exp_val[51] = 32'hffff8000;
        exp_rd[52] = 8; exp_val[52] = 32'h0001ffff;
        exp_rd[53] = 3; exp_val[53] = 32'h00000001;
    end

    // Sampled at the clock edge, before the register file's own
    // non-blocking update lands, so these are the values being written.
    always @(posedge clk) if (!rst) begin
        if (uut.w_wr_reg && uut.w_rd != 0) begin
            checks = checks + 1;
            if (wn >= 54) begin
                errors = errors + 1;
                $display("%t  FAIL extra REG write x%0d <= %h", $time, uut.w_rd, uut.wres);
            end else if (uut.w_rd !== exp_rd[wn] || uut.wres !== exp_val[wn]) begin
                errors = errors + 1;
                $display("%t  FAIL REG write #%0d  got x%0d <= %h   expected x%0d <= %h",
                         $time, wn, uut.w_rd, uut.wres, exp_rd[wn], exp_val[wn]);
            end else begin
                $display("%t  REG  x%0d <= %h", $time, uut.w_rd, uut.wres);
            end
            wn = wn + 1;
        end
        if (uut.m_wr_mem) begin
            checks = checks + 1;
            mn = mn + 1;
            if (uut.mal !== 32'h00000060 || uut.md !== 32'h000002ff) begin
                errors = errors + 1;
                $display("%t  FAIL MEM write  got [%h] <= %h   expected [00000060] <= 000002ff",
                         $time, uut.mal, uut.md);
            end else
                $display("%t  MEM  [%h] <= %h", $time, uut.mal, uut.md);
        end
    end

    task check32;
        input [255:0] name;
        input [31:0]  actual;
        input [31:0]  expected;
        begin
            checks = checks + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("FAIL  %-22s got=%h  expected=%h", name, actual, expected);
            end else
                $display("pass  %-22s = %h", name, actual);
        end
    endtask

    initial begin
        clk = 0; rst = 0;
        #2  rst = 1;          // real 0->1 edge: registers reset on posedge rst
        #10 rst = 0;

        for (i = 0; i < 600; i = i + 1) @(posedge clk);
        #1;

        $display("========================================================");
        $display(" Final checks @ %t", $time);
        $display("========================================================");

        checks = checks + 1;
        if (pc !== 32'h00000060 && pc !== 32'h00000064) begin
            errors = errors + 1;
            $display("FAIL  did not reach finish trap (pc=%h)", pc);
        end else
            $display("pass  reached finish: jal x0,finish (pc=%h)", pc);

        checks = checks + 1;
        if (wn !== 54) begin
            errors = errors + 1;
            $display("FAIL  register write count = %0d, expected 54", wn);
        end else
            $display("pass  register write count = %0d", wn);

        checks = checks + 1;
        if (mn !== 1) begin
            errors = errors + 1;
            $display("FAIL  memory write count = %0d, expected 1", mn);
        end else
            $display("pass  memory write count = %0d", mn);

        check32("x1  (return addr)",  uut.id_stage.reg_file.reg_file[1],  32'h00000010);
        check32("x3  (slt result)",   uut.id_stage.reg_file.reg_file[3],  32'h00000001);
        check32("x4  (final ptr)",    uut.id_stage.reg_file.reg_file[4],  32'hffffffff);
        check32("x5  (shift mask)",   uut.id_stage.reg_file.reg_file[5],  32'hffffffff);
        check32("x6  (sum result)",   uut.id_stage.reg_file.reg_file[6],  32'h000002ff);
        check32("x7  (and result)",   uut.id_stage.reg_file.reg_file[7],  32'hffffffff);
        check32("x8  (shift chain)",  uut.id_stage.reg_file.reg_file[8],  32'h0001ffff);
        check32("x9  (last value)",   uut.id_stage.reg_file.reg_file[9],  32'hffffffff);
        check32("x10 (andi result)",  uut.id_stage.reg_file.reg_file[10], 32'hffffffff);
        check32("mem[0x50]", uut.mem_stage.pl_dmem1.ram[5'h14], 32'h000000f2);
        check32("mem[0x54]", uut.mem_stage.pl_dmem1.ram[5'h15], 32'h0000000e);
        check32("mem[0x58]", uut.mem_stage.pl_dmem1.ram[5'h16], 32'h00000200);
        check32("mem[0x5c]", uut.mem_stage.pl_dmem1.ram[5'h17], 32'hffffffff);
        check32("mem[0x60] (sum)", uut.mem_stage.pl_dmem1.ram[5'h18], 32'h000002ff);

        $display("========================================================");
        if (errors == 0) $display(" ALL %0d CHECKS PASSED", checks);
        else             $display(" %0d of %0d CHECKS FAILED", errors, checks);
        $display("========================================================");
        $finish;
    end
endmodule

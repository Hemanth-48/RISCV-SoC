// Array-sum program (legacy ROM) -- your original testbench, monitor gated on en / p_ready.
// Needs rtl_test_variants/pl_instr_mem_oldprog.v in place of rtl/pl_instr_mem.v (run_all does this).
`ifndef IIDX
`define IIDX 3
`endif
`ifndef ILAT
`define ILAT 3
`endif
`ifndef DIDX
`define DIDX 3
`endif
`ifndef IMA
`define IMA 5
`endif
`ifndef DMA
`define DMA 5
`endif

`include "pl_computer.v"

module tb_pl_computer;

    localparam UART_CLK_FREQ = 100_000_000;
    localparam UART_BAUD     = 19200;
    localparam RAM_LAT       = 3;
    localparam SIM_CYCLES    = 5000;

    reg         clk;
    reg         rst;
    wire [31:0] pc, inst, eal, mal, wres;

    pl_computer #(
        .UART_CLK_FREQ(UART_CLK_FREQ),
        .UART_BAUD    (UART_BAUD),
        .RAM_LAT      (RAM_LAT)
    ) uut (
        .clk            (clk),
        .rst            (rst),
        .gpio_in_data   (8'd0),
        .gpio_out       (),
        .gpio_direction (),
        .uart_tx_out    (),
        .pc             (pc),
        .inst           (inst),
        .eal            (eal),
        .mal            (mal),
        .wres           (wres)
    );

    defparam uut.I_INDEX_BITS = `IIDX;
    defparam uut.I_LAT = `ILAT;
    defparam uut.D_INDEX_BITS = `DIDX;
    defparam uut.IMEM_ADDR_BITS = `IMA;
    defparam uut.DMEM_ADDR_BITS = `DMA;
    always #5 clk = ~clk;

    initial begin
        clk = 1'b0; rst = 1'b0;
        #2 rst = 1'b1; #10 rst = 1'b0;
    end

    reg [4:0]  exp_rd  [0:53];
    reg [31:0] exp_val [0:53];

    initial begin
        exp_rd[0]=5'd1;  exp_val[0]=32'h00000000;
        exp_rd[1]=5'd4;  exp_val[1]=32'h00000050;
        exp_rd[2]=5'd5;  exp_val[2]=32'h00000004;
        exp_rd[3]=5'd1;  exp_val[3]=32'h00000010;
        exp_rd[4]=5'd6;  exp_val[4]=32'h00000000;
        exp_rd[5]=5'd9;  exp_val[5]=32'h000000f2;
        exp_rd[6]=5'd4;  exp_val[6]=32'h00000054;
        exp_rd[7]=5'd6;  exp_val[7]=32'h000000f2;
        exp_rd[8]=5'd5;  exp_val[8]=32'h00000003;
        exp_rd[9]=5'd9;  exp_val[9]=32'h0000000e;
        exp_rd[10]=5'd4; exp_val[10]=32'h00000058;
        exp_rd[11]=5'd6; exp_val[11]=32'h00000100;
        exp_rd[12]=5'd5; exp_val[12]=32'h00000002;
        exp_rd[13]=5'd9; exp_val[13]=32'h00000200;
        exp_rd[14]=5'd4; exp_val[14]=32'h0000005c;
        exp_rd[15]=5'd6; exp_val[15]=32'h00000300;
        exp_rd[16]=5'd5; exp_val[16]=32'h00000001;
        exp_rd[17]=5'd9; exp_val[17]=32'hffffffff;
        exp_rd[18]=5'd4; exp_val[18]=32'h00000060;
        exp_rd[19]=5'd6; exp_val[19]=32'h000002ff;
        exp_rd[20]=5'd5; exp_val[20]=32'h00000000;
        exp_rd[21]=5'd9; exp_val[21]=32'h000002ff;
        exp_rd[22]=5'd8; exp_val[22]=32'h0000029f;
        exp_rd[23]=5'd5; exp_val[23]=32'h00000003;
        exp_rd[24]=5'd5; exp_val[24]=32'h00000002;
        exp_rd[25]=5'd8; exp_val[25]=32'hffffffff;
        exp_rd[26]=5'd8; exp_val[26]=32'hfffffaaa;
        exp_rd[27]=5'd9; exp_val[27]=32'hffffffff;
        exp_rd[28]=5'd10; exp_val[28]=32'hffffffff;
        exp_rd[29]=5'd4;  exp_val[29]=32'hffffffff;
        exp_rd[30]=5'd8;  exp_val[30]=32'h00000000;
        exp_rd[31]=5'd7;  exp_val[31]=32'hffffffff;
        exp_rd[32]=5'd5;  exp_val[32]=32'h00000001;
        exp_rd[33]=5'd8;  exp_val[33]=32'hffffffff;
        exp_rd[34]=5'd8;  exp_val[34]=32'hfffffaaa;
        exp_rd[35]=5'd9;  exp_val[35]=32'hffffffff;
        exp_rd[36]=5'd10; exp_val[36]=32'hffffffff;
        exp_rd[37]=5'd4;  exp_val[37]=32'hffffffff;
        exp_rd[38]=5'd8;  exp_val[38]=32'h00000000;
        exp_rd[39]=5'd7;  exp_val[39]=32'hffffffff;
        exp_rd[40]=5'd5;  exp_val[40]=32'h00000000;
        exp_rd[41]=5'd8;  exp_val[41]=32'hffffffff;
        exp_rd[42]=5'd8;  exp_val[42]=32'hfffffaaa;
        exp_rd[43]=5'd9;  exp_val[43]=32'hffffffff;
        exp_rd[44]=5'd10; exp_val[44]=32'hffffffff;
        exp_rd[45]=5'd4;  exp_val[45]=32'hffffffff;
        exp_rd[46]=5'd8;  exp_val[46]=32'h00000000;
        exp_rd[47]=5'd7;  exp_val[47]=32'hffffffff;
        exp_rd[48]=5'd5;  exp_val[48]=32'hffffffff;
        exp_rd[49]=5'd8;  exp_val[49]=32'hffff8000;
        exp_rd[50]=5'd8;  exp_val[50]=32'h80000000;
        exp_rd[51]=5'd8;  exp_val[51]=32'hffff8000;
        exp_rd[52]=5'd8;  exp_val[52]=32'h0001ffff;
        exp_rd[53]=5'd3;  exp_val[53]=32'h00000001;
    end

    integer errors, checks, wn, mn, i, cyc, seen;
    initial begin cyc=0; seen=0; end
    always @(posedge clk) if (!rst) begin cyc=cyc+1; if (!seen && pc==32'h60) begin seen=1; $display("FIRST REACH of finish loop: cycle=%0d  I-acc=%0d I-hit=%0d (%0d%%)", cyc, uut.i_acc_cnt, uut.i_hit_cnt, (uut.i_hit_cnt*100)/uut.i_acc_cnt); end end

   // Fix the check32 task - add begin/end
task check32;
    input [255:0] name;
    input [31:0] actual;
    input [31:0] expected;
    begin
        checks = checks + 1;
        if (actual !== expected) begin
            errors = errors + 1;
            $display("FAIL  %-22s got=%h  exp=%h", name, actual, expected);
        end else begin
            $display("PASS  %-22s = %h", name, actual);
        end
    end
endtask

    always @(posedge clk) if (!rst) begin
        if (uut.w_wr_reg && uut.en && uut.w_rd != 5'd0) begin
            checks = checks + 1;
            if (wn >= 54) begin errors++; $display("%t FAIL extra REG write x%0d <= %h", $time, uut.w_rd, uut.wres); end
            else if (uut.w_rd !== exp_rd[wn] || uut.wres !== exp_val[wn]) begin
                errors++; $display("%t FAIL REG #%0d got x%0d<=%h exp x%0d<=%h", $time, wn, uut.w_rd, uut.wres, exp_rd[wn], exp_val[wn]);
            end else $display("%t REG x%0d <= %h", $time, uut.w_rd, uut.wres);
            wn++;
        end
        if (uut.m_wr_mem && uut.p_ready) begin
            checks++; mn++;
            if (uut.mal !== 32'h00000060 || uut.md !== 32'h000002ff) begin errors++; $display("%t FAIL MEM write [%h]<=%h", $time, uut.mal, uut.md); end
            else $display("%t MEM [%h] <= %h", $time, uut.mal, uut.md);
        end
    end

    initial begin
        errors=0; checks=0; wn=0; mn=0;
        repeat (SIM_CYCLES) @(posedge clk); #1;
        $display("\n========================================================");
        $display(" FINAL CHECKS @ %t", $time); $display("========================================================");

        checks++;
        if (uut.inst !== 32'h0000006f && pc !== 32'h00000060 && pc !== 32'h00000064) begin errors++; $display("FAIL finish trap not reached (pc=%h inst=%h)", pc, uut.inst); end
        else $display("PASS finish trap reached (pc=%h)", pc);

        checks++; if (wn!==54) begin errors++; $display("FAIL reg write count=%0d exp 54", wn); end else $display("PASS reg write count=%0d", wn);
        checks++; if (mn!==1) begin errors++; $display("FAIL mem write count=%0d exp 1", mn); end else $display("PASS mem write count=%0d", mn);

        check32("x1", uut.id_stage.reg_file.reg_file[1], 32'h00000010);
        check32("x3", uut.id_stage.reg_file.reg_file[3], 32'h00000001);
        check32("x4", uut.id_stage.reg_file.reg_file[4], 32'hffffffff);
        check32("x5", uut.id_stage.reg_file.reg_file[5], 32'hffffffff);
        check32("x6", uut.id_stage.reg_file.reg_file[6], 32'h000002ff);
        check32("x7", uut.id_stage.reg_file.reg_file[7], 32'hffffffff);
        check32("x8", uut.id_stage.reg_file.reg_file[8], 32'h0001ffff);
        check32("x9", uut.id_stage.reg_file.reg_file[9], 32'hffffffff);
        check32("x10", uut.id_stage.reg_file.reg_file[10], 32'hffffffff);

        // CORRECT PATH: uut.mem_stage.u_ram.ram
        check32("mem[0x50]", uut.mem_stage.u_ram.ram[5'h14], 32'h000000f2);
        check32("mem[0x54]", uut.mem_stage.u_ram.ram[5'h15], 32'h0000000e);
        check32("mem[0x58]", uut.mem_stage.u_ram.ram[5'h16], 32'h00000200);
        check32("mem[0x5c]", uut.mem_stage.u_ram.ram[5'h17], 32'hffffffff);
        check32("mem[0x60]", uut.mem_stage.u_ram.ram[5'h18], 32'h000002ff);

        $display("I-cache: acc=%0d hit=%0d", uut.i_acc_cnt, uut.i_hit_cnt);
        $display("\n========================================================\n");
        if (errors==0) $display(" ALL %0d CHECKS PASSED", checks); else $display(" %0d OF %0d FAILED", errors, checks);
        $display("========================================================\n"); if (errors==0) $display("RESULT: PASS"); else $display("RESULT: FAIL"); $finish;
    end

    initial begin
        $timeformat(-9,0," ns",7);
        $dumpfile("pl_computer.vcd"); $dumpvars(0, tb_pl_computer);
        // Register file
        for (i=0; i<32; i++) $dumpvars(0, uut.id_stage.reg_file.reg_file[i]);
        // Data RAM - CORRECT PATH: uut.mem_stage.u_ram.ram
        for (i=0; i<32; i++) $dumpvars(0, uut.mem_stage.u_ram.ram[i]);
        // Cache
        $dumpvars(0, uut.mem_stage.u_cache);
    end
endmodule
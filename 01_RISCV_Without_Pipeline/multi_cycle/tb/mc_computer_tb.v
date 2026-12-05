`include "mc_computer.v"
module mc_computer_tb;
    reg clk, rst;
    wire [31:0] pc, instr_out, mem_adr, alu_out, data_out;
    wire [3:0]  q;                          // FSM state, useful to watch

    wire signed [31:0] alu_out_s  = alu_out;   // $monitor can't take $signed(...) inline
    wire signed [31:0] data_out_s = data_out;

    mc_computer dut(.clk(clk),.rst(rst),.pc(pc),.instr_out(instr_out),
                     .mem_adr(mem_adr),.alu_out(alu_out),.data_out(data_out),.q(q));

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        rst = 1'b1;
        // preload the same RV32I test program directly into the unified memory
        dut.m1.ram[5'h00] = 32'h00000213; // addi x4, x0, 0
        dut.m1.ram[5'h01] = 32'h00a00313; // addi x6, x0, 10
        dut.m1.ram[5'h02] = 32'h00622023; // sw   x6, 0(x4)
        dut.m1.ram[5'h03] = 32'h01400313; // addi x6, x0, 20
        dut.m1.ram[5'h04] = 32'h00622223; // sw   x6, 4(x4)
        dut.m1.ram[5'h05] = 32'h01e00313; // addi x6, x0, 30
        dut.m1.ram[5'h06] = 32'h00622423; // sw   x6, 8(x4)
        dut.m1.ram[5'h07] = 32'h00300293; // addi x5, x0, 3
        dut.m1.ram[5'h08] = 32'h000003b3; // add  x7, x0, x0
        dut.m1.ram[5'h09] = 32'h00022483; // loop: lw x9, 0(x4)
        dut.m1.ram[5'h0a] = 32'h00420213; // addi x4, x4, 4
        dut.m1.ram[5'h0b] = 32'h009383b3; // add  x7, x7, x9
        dut.m1.ram[5'h0c] = 32'hfff28293; // addi x5, x5, -1
        dut.m1.ram[5'h0d] = 32'hfe0298e3; // bne  x5, x0, loop
        dut.m1.ram[5'h0e] = 32'h0000006f; // finish: jal x0, finish

        repeat(2) @(posedge clk);
        rst = 1'b0;
    end

    initial $monitor("%6t | %2h | %08h | %08h | %08h | %8d | %8d",
                      $time, q, pc, instr_out, mem_adr, alu_out_s, data_out_s);

    initial begin
        #2000;              // multi-cycle needs far more time than single-cycle
        if (pc === 32'd56)
            $display("PASS: Final PC = %0d (0x%08h)", pc, pc);
        else
            $display("FAIL: Final PC = %0d (0x%08h), expected 56", pc, pc);
        $display("x7 (sum) via reg_file = %0d", $signed(dut.m2.i2.reg_file[7]));
        $finish;
    end


initial begin
    $dumpfile("mc_computer.vcd");
    $dumpvars(0, mc_computer_tb);
end
endmodule
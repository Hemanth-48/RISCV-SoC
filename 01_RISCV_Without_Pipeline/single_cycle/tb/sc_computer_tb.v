`include "sc_computer.v"
// `timescale 1ns/1ps

//============================================================
// Testbench for RV32I Single-Cycle CPU
//============================================================
module sc_computer_tb;

    reg clk;
    reg rst;

    wire [31:0] alu_out;
    wire [31:0] instr;
    wire [31:0] mem;
    wire [31:0] pc;

    //========================================================
    // DUT
    //========================================================
    sc_computer dut (
        .clk     (clk),
        .rst     (rst),
        .alu_out (alu_out),
        .instr   (instr),
        .mem     (mem),
        .pc      (pc)
    );

    //========================================================
    // CLOCK
    //========================================================
    initial begin
        clk = 1'b0;
    end

    always #5 clk = ~clk;


    //========================================================
    // RESET
    //========================================================
    initial begin

        rst = 1'b1;

        // Reset for two clock cycles
        repeat(2) @(posedge clk);

        rst = 1'b0;

    end


    //========================================================
    // MONITOR
    //========================================================
    wire signed [31:0] alu_out_signed;
wire signed [31:0] mem_signed;

assign alu_out_signed = alu_out;
assign mem_signed = mem;
    initial begin

        $display("");
        $display("======================================================================");
        $display("                    RV32I SINGLE-CYCLE CPU");
        $display("======================================================================");
        $display(" Time |    PC    |   INSTR   |   ALU_OUT   |     MEM");
        $display("----------------------------------------------------------------------");

        $monitor("%5t | %08h | %08h | %10d | %10d",
         $time,
         pc,
         instr,
         alu_out_signed,
         mem_signed);

    end


    //========================================================
    // MAIN TEST
    //========================================================
    initial begin

        // Wait for CPU to execute instructions
        #400;

        $display("");
        $display("======================================================================");
        $display("                         FINAL RESULT");
        $display("======================================================================");

        //====================================================
        // Final PC
        //====================================================

        if (pc === 32'd120) begin

            $display("PASS: Final PC = %0d (0x%08h)", pc, pc);

        end
        else begin

            $display("FAIL: Final PC = %0d (0x%08h)", pc, pc);
            $display("      Expected PC = 120 (0x00000078)");

        end


        //====================================================
        // Final ALU output
        //====================================================

        $display("Final ALU output = %0d (0x%08h)",
                 $signed(alu_out),
                 alu_out);


        //====================================================
        // Final instruction
        //====================================================

        $display("Final instruction = 0x%08h", instr);


        //====================================================
        // Final memory output
        //====================================================

        $display("Final memory output = %0d (0x%08h)",
                 $signed(mem),
                 mem);


        $display("");
        $display("======================================================================");
        $display("                         TEST FINISHED");
        $display("======================================================================");

        $finish;

    end

initial begin
    $dumpfile("sc_computer.vcd");
    $dumpvars(0, sc_computer_tb);
end
endmodule
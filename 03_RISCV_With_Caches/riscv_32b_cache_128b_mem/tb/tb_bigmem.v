// Big-memory test: code in the top of the 4 KB ROM, RAM at 0x000/0x100/0xFFC, cache conflicts,
// load-use hazard.  Program is loaded from test.hex through IMEM_INIT_FILE.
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
`define IMA 10
`endif
`ifndef DMA
`define DMA 10
`endif
`include "pl_computer.v"
module tb_bigmem; reg clk=0,rst=0; wire [31:0] pc,inst,eal,mal,wres; wire [7:0] go,gd; wire tx;
pl_computer #(.IMEM_INIT_FILE("test.hex")) uut(.clk(clk),.rst(rst),.gpio_in_data(8'd0),.gpio_out(go),.gpio_direction(gd),.uart_tx_out(tx),.pc(pc),.inst(inst),.eal(eal),.mal(mal),.wres(wres));
defparam uut.I_INDEX_BITS=`IIDX; defparam uut.I_LAT=`ILAT; defparam uut.D_INDEX_BITS=`DIDX; defparam uut.IMEM_ADDR_BITS=`IMA; defparam uut.DMEM_ADDR_BITS=`DMA;
always #5 clk=~clk;
initial begin #2 rst=1; #10 rst=0; end
integer errors=0;
task chk(input [255:0] n, input [31:0] a, input [31:0] e); begin if (a!==e) begin errors=errors+1; $display("FAIL %-14s got=%h exp=%h",n,a,e); end end endtask
initial begin
  #20000;
  chk("x6",  uut.id_stage.reg_file.reg_file[6], 32'h123);
  chk("x7",  uut.id_stage.reg_file.reg_file[7], 32'h456);
  chk("x8",  uut.id_stage.reg_file.reg_file[8], 32'h123);
  chk("x9",  uut.id_stage.reg_file.reg_file[9], 32'h789);
  chk("x10", uut.id_stage.reg_file.reg_file[10], 32'h5a);
  chk("x11", uut.id_stage.reg_file.reg_file[11], 32'h5a);
  chk("x12", uut.id_stage.reg_file.reg_file[12], 32'hb4);
  chk("ram[0x000]", uut.mem_stage.u_ram.ram[0],   32'h123);
  chk("ram[0x100]", uut.mem_stage.u_ram.ram[64],  32'h456);
  chk("ram[0xFFC]", uut.mem_stage.u_ram.ram[1023],32'h789);
  chk("ram[0x7F0]", uut.mem_stage.u_ram.ram[508], 32'h5a);
  chk("pc region",  {pc[31:4],4'b0}, 32'h00000C10);
  if (errors==0) begin $display("PASS  all checks  (pc=%h)", pc); $display("RESULT: PASS"); end else begin $display("%0d FAILED", errors); $display("RESULT: FAIL"); end
  $finish;
end
endmodule

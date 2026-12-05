`include "alu.v"
`include "bra_adr.v"
`include "imme.v"
`include "jala_adr.v"
`include "jalra_adr.v"
`include "mux_2_to_1.v"
`include "mux_4_to_1.v"
`include "pc4.v"
`include "prog_counter.v"
`include "register_file.v"
`include "sc_control_unit.v"

module s_cpu(clk,rst,instr,mem,wr_mem,alu_out,data_out,pc);

input clk,rst;
input  [31:0] instr,mem;
output [31:0] pc,alu_out;
output [31:0] data_out;     ///q_b ---> reg_out  //data
output  wr_mem;

wire [31:0] a;
wire [31:0] b;
wire [3:0] aluc;
wire [1:0] alui;

wire bimm;
wire [31:0] bra;

wire call;

wire [31:0] d_in;  //d

wire [31:0] imm;
wire [31:0] jala;
wire [31:0] jalra;

wire m_to_reg;
wire [31:0] nxt_pc;
wire [31:0] pc_4;
wire [1:0] pcsrc;

wire [31:0] mem_reg_in;  //res
wire wr_reg;
wire z;

prog_counter i0(.clk(clk),.rst(rst),.nxt_pc(nxt_pc),.pc(pc));

pc4 i1(.pc(pc),.pc_4(pc_4));

sc_control_unit i10(.opcode(instr[6:0]),.fn_3(instr[14:12]),.fn_7(instr[31:25]),
                    .z(z),.bimm(bimm),.call(call),.m_to_reg(m_to_reg),
                    .wr_mem(wr_mem),.wr_reg(wr_reg),.pcsrc(pcsrc) ,.alui(alui),.aluc(aluc));

mux_2_to_1 i3(.a(pc_4),.b(mem_reg_in),.s(call),.op(d_in));

mux_2_to_1 i11(.a(imm),.b(data_out),.s(bimm),.op(b));

mux_2_to_1 i12(.a(mem),.b(alu_out),.s(m_to_reg),.op(mem_reg_in));

alu i5(.a(a),.b(b),.aluc(aluc),.alu_out(alu_out),.z(z));

register_file i2(.clk(clk),.rst(rst),.wr_reg(wr_reg),.rs1(instr[19:15]),
                 .rs2(instr[24:20]),.rd(instr[11:7]),.data_in(d_in),
                 .q_a(a),.q_b(data_out));

imme i4(.instr(instr),.alui(alui),.imm(imm));

mux_4_to_1 i6(.a(pc_4),.b(bra),.c(jalra),.d(jala),.s(pcsrc),.op(nxt_pc));

bra_adr i7(.pc(pc),.instr(instr),.bra(bra));

jalra_adr i8(.q_a(a),.instr(instr),.jalra(jalra));

jala_adr i9(.pc(pc),.instr(instr),.jala(jala));


endmodule
`include "alu.v"
`include "bra_adr.v"
`include "imme.v"
`include "jala_adr.v"
`include "jalra_adr.v"
`include "mux_2_to_1.v"
`include "mux_4_to_1.v"
`include "pc4.v"
`include "dff_e_32.v"
`include "register_file.v"
`include "mc_control_unit.v"
`include "d_ff_32.v"

module mc_cpu(clk,rst,fromm,pc,instr_out,mem_adr,alu_out,data_out,wr_mem,q);

input clk,rst;
input  [31:0] fromm;
output [31:0] pc,alu_out,instr_out,mem_adr;
output [31:0] data_out;     ///q_b after mux---> reg_out  //data
output  wr_mem;
output [3:0] q;

wire [31:0] a,q_a;
wire [31:0] b,q_b;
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
wire z,wpc;
wire iord,wir;
wire [31:0] c,dr;

dff_e_32 i0(.clk(clk),.rst(rst),.s(wpc),.a(nxt_pc),.op(pc));

pc4 i1(.pc(pc),.pc_4(pc_4));

mc_control_unit i10(.clk(clk),.rst(rst),.opcode(instr_out[6:0]),.fn_3(instr_out[14:12]),.fn_7(instr_out[31:25]),
                    .z(z),.bimm(bimm),.call(call),.m_to_reg(m_to_reg),
                    .wr_mem(wr_mem),.wr_reg(wr_reg),.pcsrc(pcsrc) ,.alui(alui),.aluc(aluc),.wpc(wpc),.iord(iord),.wir(wir),.state(q));

mux_2_to_1 i11(.a(imm),.b(data_out),.s(bimm),.op(b));  /// alu input b

mux_2_to_1 i12(.a(dr),.b(c),.s(m_to_reg),.op(mem_reg_in));   // mem to reg in   

mux_2_to_1 mem_adress(.a(c),.b(pc),.s(iord),.op(mem_adr));    //mem adrese

d_ff_32 reg_a(.clk(clk),.rst(rst),.a(q_a),.op(a));

d_ff_32 reg_b(.clk(clk),.rst(rst),.a(q_b),.op(data_out));

d_ff_32 reg_c(.clk(clk),.rst(rst),.a(alu_out),.op(c));

dff_e_32 inst_reg(.clk(clk),.rst(rst),.s(wir),.a(fromm),.op(instr_out));

d_ff_32 data_reg(.clk(clk),.rst(rst),.a(fromm),.op(dr));

register_file i2(.clk(clk),.rst(rst),.wr_reg(wr_reg),.rs1(instr_out[19:15]),
                 .rs2(instr_out[24:20]),.rd(instr_out[11:7]),.data_in(d_in),
                 .q_a(q_a),.q_b(q_b));

mux_2_to_1 i3(.a(pc_4),.b(mem_reg_in),.s(call),.op(d_in));    

imme i4(.instr(instr_out),.alui(alui),.imm(imm));

alu i5(.a(a),.b(b),.aluc(aluc),.alu_out(alu_out),.z(z));

mux_4_to_1 i6(.a(pc_4),.b(bra),.c(jalra),.d(jala),.s(pcsrc),.op(nxt_pc));

bra_adr i7(.pc(pc),.instr(instr_out),.bra(bra));

jalra_adr i8(.q_a(a),.instr(instr_out),.jalra(jalra));

jala_adr i9(.pc(pc),.instr(instr_out),.jala(jala));

endmodule
`include "pl_control_unit.v"
`include "register_file.v"
`include "bra_adr.v"
`include "imme.v"
`include "jala_adr.v"
`include "jalra_adr.v"
`include "mux_2_to_1.v"
`include "mux_4_to_1.v"

module pl_stage_id(m_rd,m_m_to_reg,m_wr_reg,e_rd,e_m_to_reg,e_wr_reg,e_cancel,dpc,inst,eal,mal,mm,w_rd,wres,w_wr_reg,
                   clk,rst,bra,jalra,jala,pcsrc,wpcir,cancel,wr_reg,m_to_reg,wr_mem,call,aluc,da,db,dd);
input m_m_to_reg,m_wr_reg,e_m_to_reg,e_wr_reg,e_cancel,w_wr_reg,clk,rst;
input [4:0] m_rd,e_rd,w_rd;
input [31:0] dpc,inst,eal,mal,mm,wres;
output wpcir,cancel,wr_reg,m_to_reg,wr_mem,call;
output [31:0] da,db,dd;
output [3:0] aluc;
output [1:0] pcsrc;
output [31:0] bra,jalra,jala;

wire z;  /////------------------------
wire bimm;
wire [1:0]fwda,fwdb;
wire[1:0] alui;

///control unit
pl_control_unit cs(.opcode(inst[6:0]),.fn_3(inst[14:12]),.fn_7(inst[31:25]),.rs1(inst[19:15]),
                 .rs2(inst[24:20]),.z(z),.cancel(cancel),.bimm(bimm),.call(call),.m_to_reg(m_to_reg),
                 .wr_mem(wr_mem),.wr_reg(wr_reg),
                 .pcsrc(pcsrc),.alui(alui),.aluc(aluc),.fwdb(fwdb),.fwda(fwda),
                 .m_rd(m_rd),.m_m_to_reg(m_m_to_reg),.m_wr_reg(m_wr_reg),.e_rd(e_rd),
                 .e_m_to_reg(e_m_to_reg),.e_wr_reg(e_wr_reg),.e_cancel(e_cancel),.wpcir(wpcir));

///register file        
wire [31:0] q_a,q_b;

register_file reg_file(.clk(clk),.rst(rst),.wr_reg(w_wr_reg),.rs1(inst[19:15]),
                 .rs2(inst[24:20]),.rd(w_rd),.data_in(wres),.q_a(q_a),.q_b(q_b));

// imme
wire [31:0] imm;
imme imme11(.instr(inst),.alui(alui),.imm(imm));

//bra jalra jala
bra_adr bra1(.pc(dpc),.instr(inst),.bra(bra));

jalra_adr jalra1(.q_a(da),.instr(inst),.jalra(jalra));

jala_adr jala1(.pc(dpc),.instr(inst),.jala(jala));

/// da and db
mux_4_to_1 for_da(.a(q_a),.b(eal),.c(mal),.d(mm),.s(fwda),.op(da));


mux_4_to_1 for_dd(.a(q_b),.b(eal),.c(mal),.d(mm),.s(fwdb),.op(dd));

mux_2_to_1 for_db(.a(imm),.b(dd),.s(bimm),.op(db));

////for z equ
assign z = (da == dd);

endmodule
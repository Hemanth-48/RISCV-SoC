`include "pl_reg_pc.v"
`include "pl_stage_if.v"
`include "pl_reg_ir.v"
`include "pl_stage_id.v"
`include "pl_reg_de.v"
`include "pl_stage_exe.v"
`include "pl_reg_em.v"
`include "pl_stage_mem.v"
`include "pl_reg_mw.v"
`include "pl_stage_wb.v"


module pl_computer(clk,rst,pc,inst,eal,mal,wres);

input clk,rst;
output [31:0] pc,inst,eal,mal,wres;

//IF stage 
wire [31:0] pc_4, ins, nxt_pc;
//ID stage
wire [31:0] dpc,dpc_4,bra,jalra,jala,da,db,dd;
wire [4:0] rd =inst[11:7];
wire [3:0] aluc;
wire [1:0] pcsrc;
wire wpcir,m_to_reg,wr_reg,wr_mem,call,cancel;
//EXE stage
wire [31:0] e_pc_4,ea,eb,ed;
wire [4:0]e_rd;
wire [3:0]e_aluc;
wire e_m_to_reg,e_wr_reg,e_wr_mem,e_call,e_cancel;
//MEM stage 
wire [31:0] mm,md;
wire [4:0] m_rd;
wire m_m_to_reg,m_wr_reg,m_wr_mem;
//WB stage 
wire [31:0] wal,wm;
wire [4:0] w_rd;
wire w_m_to_reg,w_wr_reg;

//program counter
pl_reg_pc prog_count(.nxt_pc(nxt_pc),.wpcir(wpcir),.clk(clk),.rst(rst),.pc(pc));

pl_stage_if if_stage(.pcsrc(pcsrc),.pc(pc),.bra(bra),.jalra(jalra),.jala(jala),.nxt_pc(nxt_pc),.pc_4(pc_4),.ins(ins));

//IF/ID pipeline stage 
pl_reg_ir fd_reg(.pc(pc),.pc_4(pc_4),.ins(ins),.wpcir(wpcir),.clk(clk),.rst(rst),.dpc(dpc),.dpc_4(dpc_4),.inst(inst));

pl_stage_id id_stage(.m_rd(m_rd),.m_m_to_reg(m_m_to_reg),.m_wr_reg(m_wr_reg),.e_rd(e_rd),.e_m_to_reg(e_m_to_reg),
                     .e_wr_reg(e_wr_reg),.e_cancel(e_cancel),.dpc(dpc),.inst(inst),.eal(eal),.mal(mal),.mm(mm),
                     .w_rd(w_rd),.wres(wres),.w_wr_reg(w_wr_reg),.clk(clk),.rst(rst),.bra(bra),.jalra(jalra),.jala(jala),
                     .pcsrc(pcsrc),.wpcir(wpcir),.cancel(cancel),.wr_reg(wr_reg),.m_to_reg(m_to_reg),.wr_mem(wr_mem),
                     .call(call),.aluc(aluc),.da(da),.db(db),.dd(dd));
//ID/EXE pipeline register
pl_reg_de de_reg(.cancel(cancel),.wr_reg(wr_reg),.m_to_reg(m_to_reg),.wr_mem(wr_mem),.call(call),.aluc(aluc),.rd(rd),.dpc_4(dpc_4),
                 .da(da),.db(db),.dd(dd),.clk(clk),.rst(rst),.e_cancel(e_cancel),.e_wr_reg(e_wr_reg),.e_m_to_reg(e_m_to_reg),
                 .e_wr_mem(e_wr_mem),.e_call(e_call),.e_aluc(e_aluc),.e_rd(e_rd),.e_pc_4(e_pc_4),.ea(ea),.eb(eb),.ed(ed));

pl_stage_exe exe_stage(.ea(ea),.eb(eb),.e_pc_4(e_pc_4),.e_aluc(e_aluc),.e_call(e_call),.eal(eal));
//EXE / MEM pipeline register 
pl_reg_em em_reg(.e_wr_reg(e_wr_reg),.e_m_to_reg(e_m_to_reg),.e_wr_mem(e_wr_mem),.eal(eal),.ed(ed),.e_rd(e_rd),
                 .clk(clk),.rst(rst),.m_wr_reg(m_wr_reg),.m_m_to_reg(m_m_to_reg),.m_wr_mem(m_wr_mem),.mal(mal),
                 .md(md),.m_rd(m_rd));

pl_stage_mem mem_stage(.m_wr_mem(m_wr_mem),.mal(mal),.md(md),.clk(clk),.mm(mm));

// MEM /WB pipeline register 
pl_reg_mw mw_rwg(.m_wr_reg(m_wr_reg),.m_m_to_reg(m_m_to_reg),.mm(mm),.mal(mal),.m_rd(m_rd),.clk(clk),
                  .rst(rst),.w_wr_reg(w_wr_reg),.w_m_to_reg(w_m_to_reg),.wm(wm),.wal(wal),.w_rd(w_rd));

pl_stage_wb wb_stage(.wal(wal),.wm(wm),.w_m_to_reg(w_m_to_reg),.wres(wres));
endmodule

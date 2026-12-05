

`include "pl_reg_pc.v"
`include "pl_stage_if.v"
`include "pl_reg_ir.v"
`include "pl_stage_id.v"
`include "pl_reg_de.v"
`include "pl_stage_exe.v"
`include "pl_reg_em.v"
`include "pipe_mem.v"
`include "pl_reg_mw.v"
`include "pl_stage_wb.v"


//////////############# new one
module pl_computer #(
    parameter UART_CLK_FREQ = 50_000_000,
    parameter UART_BAUD     = 9600,
    parameter RAM_LAT       = 3,                 // RAM access latency (1 = no stall)
    parameter I_INDEX_BITS  = 3,                 // I-cache: 2**I_INDEX_BITS lines (3 -> 8 lines = 32 B)
    parameter I_LAT         = 3,                 // I-cache: backing-store latency on a miss (>=1)
    parameter D_INDEX_BITS  = 3,                 // D-cache: 2**D_INDEX_BITS lines (3 -> 8 lines = 32 B)
    parameter IMEM_ADDR_BITS = 5,                // instruction ROM words = 2**IMEM_ADDR_BITS (5 -> 128 B)
    parameter DMEM_ADDR_BITS = 5,                // data RAM words        = 2**DMEM_ADDR_BITS (5 -> 128 B)
    parameter IMEM_INIT_FILE = ""                // optional $readmemh file for the ROM
)(
    input         clk,
    input         rst,

    // board pins
    input  [7:0]  gpio_in_data,
    output [7:0]  gpio_out,
    output [7:0]  gpio_direction,
    output        uart_tx_out,// ADD THESE:
    output [31:0] pc,
    output [31:0] inst,
    output [31:0] eal,
    output [31:0] mal,
    output [31:0] wres
);

/////##############

// wire [31:0] pc,inst,eal,mal,wres;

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

//#############################
// addded
wire        p_ready;
wire        mem_stall = (m_wr_mem | (m_wr_reg & m_m_to_reg)) & ~p_ready;
wire        en        = ~mem_stall;

// I-cache fetch status
wire        i_ready;
wire [31:0] i_acc_cnt, i_hit_cnt;

//###############################

//program counter
// PC advances only when IF has an instruction (i_ready), but a taken branch/jump may
// always redirect it, even while the I-cache is still refilling the wrong-path fetch.
pl_reg_pc prog_count(.nxt_pc(nxt_pc),.wpcir(wpcir & en & (i_ready | (pcsrc != 2'b00))),.clk(clk),.rst(rst),.pc(pc)); //added en

pl_stage_if #(.I_INDEX_BITS(I_INDEX_BITS), .I_LAT(I_LAT), .IMEM_ADDR_BITS(IMEM_ADDR_BITS), .IMEM_INIT_FILE(IMEM_INIT_FILE)) if_stage(.clk(clk),.rst(rst),.i_ready(i_ready),.i_acc_cnt(i_acc_cnt),.i_hit_cnt(i_hit_cnt),.pcsrc(pcsrc),.pc(pc),.bra(bra),.jalra(jalra),.jala(jala),.nxt_pc(nxt_pc),.pc_4(pc_4),.ins(ins));

//IF/ID pipeline stage 
// I-cache miss -> inject a bubble (all-zero instruction decodes as an inert NOP)
pl_reg_ir fd_reg(.pc(pc),.pc_4(pc_4),.ins(i_ready ? ins : 32'd0),.wpcir(wpcir & en),.clk(clk),.rst(rst),.dpc(dpc),.dpc_4(dpc_4),.inst(inst));//added en

pl_stage_id id_stage(.m_rd(m_rd),.m_m_to_reg(m_m_to_reg),.m_wr_reg(m_wr_reg),.e_rd(e_rd),.e_m_to_reg(e_m_to_reg),
                     .e_wr_reg(e_wr_reg),.e_cancel(e_cancel),.dpc(dpc),.inst(inst),.eal(eal),.mal(mal),.mm(mm),
                     .w_rd(w_rd),.wres(wres),.w_wr_reg(w_wr_reg),.clk(clk),.rst(rst),.bra(bra),.jalra(jalra),.jala(jala),
                     .pcsrc(pcsrc),.wpcir(wpcir),.cancel(cancel),.wr_reg(wr_reg),.m_to_reg(m_to_reg),.wr_mem(wr_mem),
                     .call(call),.aluc(aluc),.da(da),.db(db),.dd(dd));
//ID/EXE pipeline register
pl_reg_de de_reg(.en(en),.cancel(cancel),.wr_reg(wr_reg),.m_to_reg(m_to_reg),.wr_mem(wr_mem),.call(call),.aluc(aluc),.rd(rd),.dpc_4(dpc_4),
                 .da(da),.db(db),.dd(dd),.clk(clk),.rst(rst),.e_cancel(e_cancel),.e_wr_reg(e_wr_reg),.e_m_to_reg(e_m_to_reg),
                 .e_wr_mem(e_wr_mem),.e_call(e_call),.e_aluc(e_aluc),.e_rd(e_rd),.e_pc_4(e_pc_4),.ea(ea),.eb(eb),.ed(ed));

pl_stage_exe exe_stage(.ea(ea),.eb(eb),.e_pc_4(e_pc_4),.e_aluc(e_aluc),.e_call(e_call),.eal(eal));
//EXE / MEM pipeline register 
pl_reg_em em_reg(.en(en),.e_wr_reg(e_wr_reg),.e_m_to_reg(e_m_to_reg),.e_wr_mem(e_wr_mem),.eal(eal),.ed(ed),.e_rd(e_rd),
                 .clk(clk),.rst(rst),.m_wr_reg(m_wr_reg),.m_m_to_reg(m_m_to_reg),.m_wr_mem(m_wr_mem),.mal(mal),
                 .md(md),.m_rd(m_rd));


// pl_stage_mem mem_stage(.m_wr_mem(m_wr_mem),.mal(mal),.md(md),.clk(clk),.mm(mm));

//###############   new   #############
// wire  [7:0]  gpio_in_data,gpio_out,gpio_direction;
// wire uart_tx_out;
wire     [31:0] o_mal;
wire [4:0]o_m_rd;
wire o_m_wr_reg,o_m_m_to_reg;
pipe_mem #(.UART_CLK_FREQ(UART_CLK_FREQ), .UART_BAUD(UART_BAUD), .RAM_LAT(RAM_LAT), .DMEM_ADDR_BITS(DMEM_ADDR_BITS), .D_INDEX_BITS(D_INDEX_BITS)) mem_stage(
    . clk(clk),
    . rst(rst),
 // From EX/MEM
    . mal(mal),
    . md(md),
    . m_rd(m_rd),
    . m_wr_reg(m_wr_reg),
    . m_m_to_reg(m_m_to_reg),
    . m_wr_mem(m_wr_mem),

    // Board pins
    . gpio_in_data( gpio_in_data),
    . gpio_out(gpio_out),
    . gpio_direction(gpio_direction),
    . uart_tx_out(uart_tx_out),

    // To WB
     .mm(mm),
     .p_ready(p_ready),

     .o_mal(o_mal),
     .o_mrd(o_m_rd),
     .o_m_wr_reg(o_m_wr_reg),
     .o_m_m_to_reg(o_m_m_to_reg)
);


// MEM /WB pipeline register 
pl_reg_mw mw_rwg(.en(en),.m_wr_reg(o_m_wr_reg & en ),.m_m_to_reg(o_m_m_to_reg),.mm(mm),.mal(o_mal),.m_rd(o_m_rd),.clk(clk),
                  .rst(rst),.w_wr_reg(w_wr_reg),.w_m_to_reg(w_m_to_reg),.wm(wm),.wal(wal),.w_rd(w_rd));  //added en

pl_stage_wb wb_stage(.wal(wal),.wm(wm),.w_m_to_reg(w_m_to_reg),.wres(wres));

endmodule

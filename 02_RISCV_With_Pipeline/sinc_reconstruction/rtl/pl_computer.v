module pl_reg_pc(nxt_pc,wpcir,clk,rst,pc);

input clk,rst;
input [31:0] nxt_pc;
input wpcir;
output reg [31:0] pc;

always @(posedge clk or posedge rst) begin
    if(rst) pc<=0;
    else
    begin 
        if(wpcir) pc<= nxt_pc;
    end
    
end
endmodule
module pl_stage_if(pcsrc,pc,bra,jalra,jala,nxt_pc,pc_4,ins);

input [1:0] pcsrc;
input [31:0] pc;
output [31:0] nxt_pc,pc_4;
input [31:0] bra, jalra,jala;
output [31:0] ins;

assign pc_4 = pc + 32'h4; 

assign nxt_pc = (pcsrc==2'b00) ? pc_4 : (pcsrc==2'b01) ? bra :(pcsrc==2'b10) ? jalra : jala;

pl_instr_mem instr_mem(pc,ins);

endmodule
module pl_reg_ir(pc,pc_4,ins,wpcir,clk,rst,dpc,dpc_4,inst);

input [31:0] pc,pc_4,ins;
input clk,rst,wpcir;

output reg [31:0] dpc,dpc_4,inst;

always @(posedge clk or posedge rst) begin
    if(rst)begin
        dpc<=0;
        dpc_4 <=0;
        inst <=0;
    end
    else begin
        if(wpcir)  begin
            dpc<=pc;
            dpc_4 <=pc_4;
            inst <=ins;
        end

    end
end


endmodule
module pl_control_unit(opcode,fn_3,fn_7,rs1,rs2,z,cancel,bimm,call,m_to_reg,wr_mem,wr_reg, pcsrc ,alui,aluc,fwdb,fwda,
                       m_rd,m_m_to_reg,m_wr_reg,e_rd,e_m_to_reg,e_wr_reg,e_cancel,wpcir);

input [6:0] opcode,fn_7;
input [2:0] fn_3;
input [4:0] rs1,rs2;

input z;
output reg bimm,call,m_to_reg,wr_mem,wr_reg;
output reg [1:0]  pcsrc ,alui;
output reg [3:0] aluc;
output reg [1:0] fwda,fwdb;

output reg cancel;
output wpcir;
input [4:0] m_rd , e_rd ;
input m_m_to_reg,m_wr_reg,e_m_to_reg,e_wr_reg,e_cancel;


wire add_op = (opcode==7'b0110011) && (fn_3==3'b000) && (fn_7==7'b0000000);
wire sub_op = (opcode==7'b0110011) && (fn_3==3'b000) && (fn_7==7'b0100000);
wire slt_op = (opcode==7'b0110011) && (fn_3==3'b010) && (fn_7==7'b0000000);
wire xor_op = (opcode==7'b0110011) && (fn_3==3'b100) && (fn_7==7'b0000000);
wire  or_op = (opcode==7'b0110011) && (fn_3==3'b110) && (fn_7==7'b0000000);
wire and_op = (opcode==7'b0110011) && (fn_3==3'b111) && (fn_7==7'b0000000);

wire slli_op = (opcode==7'b0010011) && (fn_3==3'b001) && (fn_7==7'b0000000);
wire srli_op = (opcode==7'b0010011) && (fn_3==3'b101) && (fn_7==7'b0000000);
wire srai_op = (opcode==7'b0010011) && (fn_3==3'b101) && (fn_7==7'b0100000);

wire jalr_op = (opcode==7'b1100111) && (fn_3==3'b000);
wire addi_op = (opcode==7'b0010011) && (fn_3==3'b000);
wire xori_op = (opcode==7'b0010011) && (fn_3==3'b100);
wire  ori_op = (opcode==7'b0010011) && (fn_3==3'b110);
wire andi_op = (opcode==7'b0010011) && (fn_3==3'b111);
wire   lw_op = (opcode==7'b0000011) && (fn_3==3'b010);

wire   sw_op = (opcode==7'b0100011) && (fn_3==3'b010);

wire  beq_op = (opcode==7'b1100011) && (fn_3==3'b000);
wire  bne_op = (opcode==7'b1100011) && (fn_3==3'b001);

wire  jal_op = (opcode==7'b1101111);

wire  lui_op = (opcode==7'b0110111);


always @(*)begin
   cancel = 1'b0;
    case(1'b1)
         add_op: begin
            pcsrc = 2'b00; aluc = 4'bx000; bimm = 1'b0; alui = 2'bxx;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         sub_op: begin
            pcsrc = 2'b00; aluc = 4'bx001; bimm = 1'b0; alui = 2'bxx;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         slt_op: begin
            pcsrc = 2'b00; aluc = 4'bx010; bimm = 1'b0; alui = 2'bxx;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         xor_op: begin
            pcsrc = 2'b00; aluc = 4'b1011; bimm = 1'b0; alui = 2'bxx;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         or_op: begin
            pcsrc = 2'b00; aluc = 4'bx100; bimm = 1'b0; alui = 2'bxx;
            wr_reg =( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         and_op: begin
            pcsrc = 2'b00; aluc = 4'bx101; bimm = 1'b0; alui = 2'bxx;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         slli_op: begin
            pcsrc = 2'b00; aluc = 4'b0011; bimm = 1'b1; alui = 2'b01;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         srli_op: begin
            pcsrc = 2'b00; aluc = 4'b0111; bimm = 1'b1; alui = 2'b01;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         srai_op: begin
            pcsrc = 2'b00; aluc = 4'b1111; bimm = 1'b1; alui = 2'b01;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         jalr_op: begin
            pcsrc = 2'b10; aluc = 4'bxxxx; bimm = 1'bx; alui = 2'bxx;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b1; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b1;
         end
         addi_op: begin
            pcsrc = 2'b00; aluc = 4'bx000; bimm = 1'b1; alui = 2'b00;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         xori_op: begin
            pcsrc = 2'b00; aluc = 4'b1011; bimm = 1'b1; alui = 2'b00;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         ori_op: begin
            pcsrc = 2'b00; aluc = 4'bx100; bimm = 1'b1; alui = 2'b00;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         andi_op: begin
            pcsrc = 2'b00; aluc = 4'bx101; bimm = 1'b1; alui = 2'b00;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         lw_op: begin
            pcsrc = 2'b00; aluc = 4'bx000; bimm = 1'b1; alui = 2'b00;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b1; wr_mem = 1'b0; cancel = 1'b0;
         end
         sw_op: begin
            pcsrc = 2'b00; aluc = 4'bx000; bimm = 1'b1; alui = 2'b10;
            wr_reg = 1'b0; call = 1'b0; m_to_reg = 1'b0; wr_mem =( wpcir & ~e_cancel ); cancel = 1'b0;
            // m_to_reg was 1'bx in the original; forced to 0 (wr_reg=0 anyway) so X
            // never appears on wres and can't be mistaken for a real hazard.
         end
         beq_op: begin
            if(z == 0) begin
                pcsrc = 2'b00; aluc = 4'bx001; bimm = 1'b0; alui = 2'bxx;
                wr_reg = 1'b0; call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
            end
            if(z == 1) begin
                pcsrc = 2'b01; aluc = 4'bx001; bimm = 1'b0; alui = 2'bxx;
                wr_reg = 1'b0; call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b1;
            end  
         end
         bne_op: begin
            if(z == 0) begin
                pcsrc = 2'b01; aluc = 4'bx001; bimm = 1'b0; alui = 2'bxx;
                wr_reg = 1'b0; call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b1;
            end
            if(z == 1) begin
                pcsrc = 2'b00; aluc = 4'bx001; bimm = 1'b0; alui = 2'bxx;
                wr_reg = 1'b0; call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
            end
         end
         jal_op: begin
            pcsrc = 2'b11; aluc = 4'bxxxx; bimm = 1'bx; alui = 2'bxx;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b1; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b1;
         end
         lui_op: begin
            pcsrc = 2'b00; aluc = 4'bx110; bimm = 1'b1; alui = 2'b11;
            wr_reg = ( wpcir & ~e_cancel ); call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
         default: begin
            pcsrc = 2'b00; aluc = 4'b0000; bimm = 1'b0; alui = 2'b00;
            wr_reg = 1'b0; call = 1'b0; m_to_reg = 1'b0; wr_mem = 1'b0; cancel = 1'b0;
         end
    endcase

    if (e_cancel) begin
        pcsrc  = 2'b00; wr_reg = 1'b0; wr_mem = 1'b0; call = 1'b0; cancel = 1'b0;
    end
end


always @(*) begin
    fwda = 2'b00;
    fwdb = 2'b00;
    if(e_wr_reg & (e_rd !=0 ) & (e_rd == rs1) & ~e_m_to_reg)begin
        fwda = 2'b01;
    end
    else begin
        if(m_wr_reg & (m_rd !=0 ) & (m_rd == rs1) & ~m_m_to_reg)begin
            fwda=2'b10;
        end
        else begin
            if(m_wr_reg & (m_rd !=0 ) & (m_rd == rs1) & m_m_to_reg)begin
                fwda = 2'b11;
            end
        end
    end
      if(e_wr_reg & (e_rd !=0 ) & (e_rd == rs2) & ~e_m_to_reg)begin
        fwdb = 2'b01;
    end
    else begin
        if(m_wr_reg & (m_rd !=0 ) & (m_rd == rs2) & ~m_m_to_reg)begin
            fwdb=2'b10;
        end
        else begin
            if(m_wr_reg & (m_rd !=0 ) & (m_rd == rs2) & m_m_to_reg)begin
                fwdb = 2'b11;
            end
        end
    end
end

wire rs1_i,rs2_i;

assign rs1_i = jalr_op | beq_op | bne_op | lw_op | sw_op | addi_op | xori_op | ori_op |
               andi_op | slli_op | srli_op |srai_op | add_op | sub_op | slt_op | xor_op | or_op | and_op;

assign rs2_i = beq_op | bne_op | sw_op | add_op | sub_op | slt_op | xor_op | or_op | and_op;

assign wpcir = ~(e_wr_reg & e_m_to_reg &(e_rd != 0) & (rs1_i &(e_rd == rs1) | rs2_i & (e_rd == rs2)));

endmodule
// NOTE: register_file is defined in register_file_fixed.v (bypass added).
// NOTE: pl_instr_mem and pl_dmem are defined in pl_instr_mem_sinc.v and
//       pl_dmem_sinc.v (resized to fit the sinc program + its data layout).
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

wire z;
wire bimm;
wire [1:0] fwda,fwdb;
wire[1:0] alui;

pl_control_unit cs(.opcode(inst[6:0]),.fn_3(inst[14:12]),.fn_7(inst[31:25]),.rs1(inst[19:15]),
                 .rs2(inst[24:20]),.z(z),.cancel(cancel),.bimm(bimm),.call(call),.m_to_reg(m_to_reg),
                 .wr_mem(wr_mem),.wr_reg(wr_reg),
                 .pcsrc(pcsrc),.alui(alui),.aluc(aluc),.fwdb(fwdb),.fwda(fwda),
                 .m_rd(m_rd),.m_m_to_reg(m_m_to_reg),.m_wr_reg(m_wr_reg),.e_rd(e_rd),
                 .e_m_to_reg(e_m_to_reg),.e_wr_reg(e_wr_reg),.e_cancel(e_cancel),.wpcir(wpcir));

wire [31:0] q_a,q_b;

register_file reg_file(.clk(clk),.rst(rst),.wr_reg(w_wr_reg),.rs1(inst[19:15]),
                 .rs2(inst[24:20]),.rd(w_rd),.data_in(wres),.q_a(q_a),.q_b(q_b));

wire [31:0] imm;
imme imme11(.instr(inst),.alui(alui),.imm(imm));

bra_adr bra1(.pc(dpc),.instr(inst),.bra(bra));
jalra_adr jalra1(.q_a(da),.instr(inst),.jalra(jalra));
jala_adr jala1(.pc(dpc),.instr(inst),.jala(jala));

mux_4_to_1 for_da(.a(q_a),.b(eal),.c(mal),.d(mm),.s(fwda),.op(da));
mux_4_to_1 for_dd(.a(q_b),.b(eal),.c(mal),.d(mm),.s(fwdb),.op(dd));
mux_2_to_1 for_db(.a(imm),.b(dd),.s(bimm),.op(db));

assign z = (da == dd);

endmodule
module pl_reg_de(cancel,wr_reg,m_to_reg,wr_mem,call,aluc,rd,dpc_4,da,db,dd,clk,rst,
                e_cancel,e_wr_reg,e_m_to_reg,e_wr_mem,e_call,e_aluc,e_rd,e_pc_4,ea,eb,ed);

input cancel,wr_reg,m_to_reg,wr_mem,call,clk,rst;
input [3:0] aluc;
input [4:0] rd;
input [31:0] dpc_4,da,db,dd;

output reg e_cancel,e_wr_reg,e_m_to_reg,e_wr_mem,e_call;
output reg [3:0] e_aluc;
output reg [4:0] e_rd;
output reg [31:0] e_pc_4,ea,eb,ed;

always @(posedge clk or posedge rst) begin
    if(rst)begin
        e_cancel<=0; e_wr_reg <=0; e_m_to_reg <=0; e_wr_mem<=0; e_call <=0;
        e_aluc <=0; e_rd<=0; e_pc_4<=0; ea <=0; eb <=0; ed <=0;
    end
    else begin
        e_cancel<=cancel; e_wr_reg <=wr_reg; e_m_to_reg <=m_to_reg; e_wr_mem<=wr_mem; e_call <=call;
        e_aluc <=aluc; e_rd<=rd; e_pc_4<=dpc_4; ea <=da; eb <=db; ed <=dd;
    end
end
endmodule
module pl_alu(a,b,aluc,alu_out);
input [31:0] a,b;
input [3:0] aluc;
output reg [31:0] alu_out;

always @(*) begin
    alu_out=32'd0;
    case (aluc)
        4'bx000: alu_out = a + b;
        4'bx001: alu_out = a - b;
        4'bx010: alu_out =($signed(a) < $signed(b)) ? 31'd1 : 32'd0 ;
        4'b1011: alu_out = a ^ b;
        4'bx100: alu_out = a | b;
        4'bx101: alu_out = a & b;
        4'b0011: alu_out = a << b[4:0];
        4'b0111: alu_out = a >> b[4:0];
        4'b1111: alu_out = $signed(a) >>> b[4:0];
        4'bx110: alu_out = b;
    endcase
end
endmodule
module pl_stage_exe(ea,eb,e_pc_4,e_aluc,e_call,eal);
input [31:0] ea,eb,e_pc_4;
input e_call;
input [3:0] e_aluc;
output [31:0] eal;

wire [31:0] ealu;
pl_alu pl_alu11(.a(ea),.b(eb),.aluc(e_aluc),.alu_out(ealu));
assign eal = e_call ? e_pc_4 : ealu;
endmodule
module pl_reg_em(e_wr_reg,e_m_to_reg,e_wr_mem,eal,ed,e_rd,clk,rst,m_wr_reg,m_m_to_reg,m_wr_mem,mal,md,m_rd);
input clk,rst,e_wr_reg,e_m_to_reg,e_wr_mem;
output reg m_wr_reg,m_m_to_reg,m_wr_mem;
input [31:0] eal,ed;
input [4:0] e_rd;
output reg [31:0] mal,md;
output reg[4:0] m_rd;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        mal<=0; md<=0; m_rd<=0; m_wr_reg<=0; m_m_to_reg<=0; m_wr_mem<=0;
    end
    else begin
        mal<=eal; md<=ed; m_rd<=e_rd; m_wr_reg<=e_wr_reg; m_m_to_reg<=e_m_to_reg; m_wr_mem<=e_wr_mem;
    end
end
endmodule
module pl_stage_mem(m_wr_mem,mal,md,clk,mm);
input m_wr_mem,clk;
input [31:0] mal;
input [31:0] md;
output [31:0] mm;
pl_dmem pl_dmem1(.clk(clk),.addr(mal),.data_in(md),.wr_mem(m_wr_mem),.mem_out(mm));
endmodule
module pl_reg_mw(m_wr_reg,m_m_to_reg,mm,mal,m_rd,clk,rst,w_wr_reg,w_m_to_reg,wm,wal,w_rd);
input m_wr_reg,m_m_to_reg,clk,rst;
input [31:0] mm,mal;
input [4:0] m_rd;
output reg [31:0]  wm,wal;
output reg [4:0] w_rd;
output reg w_wr_reg,w_m_to_reg;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        w_rd<=0; wm<=0; wal<=0; w_wr_reg<=0; w_m_to_reg<=0;
    end
    else begin
        w_rd<=m_rd; wm<=mm; wal<=mal; w_wr_reg<=m_wr_reg; w_m_to_reg<=m_m_to_reg;
    end
end
endmodule
module pl_stage_wb(wal,wm,w_m_to_reg,wres);
input [31:0] wal,wm;
input w_m_to_reg;
output [31:0] wres;
assign wres = w_m_to_reg ? wm :wal;
endmodule
module pl_computer(clk,rst,pc,inst,eal,mal,wres);

input clk,rst;
output [31:0] pc,inst,eal,mal,wres;

wire [31:0] pc_4, ins, nxt_pc;
wire [31:0] dpc,dpc_4,bra,jalra,jala,da,db,dd;
wire [4:0] rd =inst[11:7];
wire [3:0] aluc;
wire [1:0] pcsrc;
wire wpcir,m_to_reg,wr_reg,wr_mem,call,cancel;
wire [31:0] e_pc_4,ea,eb,ed;
wire [4:0]e_rd;
wire [3:0]e_aluc;
wire e_m_to_reg,e_wr_reg,e_wr_mem,e_call,e_cancel;
wire [31:0] mm,md;
wire [4:0] m_rd;
wire m_m_to_reg,m_wr_reg,m_wr_mem;
wire [31:0] wal,wm;
wire [4:0] w_rd;
wire w_m_to_reg,w_wr_reg;

pl_reg_pc prog_count(.nxt_pc(nxt_pc),.wpcir(wpcir),.clk(clk),.rst(rst),.pc(pc));
pl_stage_if if_stage(.pcsrc(pcsrc),.pc(pc),.bra(bra),.jalra(jalra),.jala(jala),.nxt_pc(nxt_pc),.pc_4(pc_4),.ins(ins));
pl_reg_ir fd_reg(.pc(pc),.pc_4(pc_4),.ins(ins),.wpcir(wpcir),.clk(clk),.rst(rst),.dpc(dpc),.dpc_4(dpc_4),.inst(inst));
pl_stage_id id_stage(.m_rd(m_rd),.m_m_to_reg(m_m_to_reg),.m_wr_reg(m_wr_reg),.e_rd(e_rd),.e_m_to_reg(e_m_to_reg),
                     .e_wr_reg(e_wr_reg),.e_cancel(e_cancel),.dpc(dpc),.inst(inst),.eal(eal),.mal(mal),.mm(mm),
                     .w_rd(w_rd),.wres(wres),.w_wr_reg(w_wr_reg),.clk(clk),.rst(rst),.bra(bra),.jalra(jalra),.jala(jala),
                     .pcsrc(pcsrc),.wpcir(wpcir),.cancel(cancel),.wr_reg(wr_reg),.m_to_reg(m_to_reg),.wr_mem(wr_mem),
                     .call(call),.aluc(aluc),.da(da),.db(db),.dd(dd));
pl_reg_de de_reg(.cancel(cancel),.wr_reg(wr_reg),.m_to_reg(m_to_reg),.wr_mem(wr_mem),.call(call),.aluc(aluc),.rd(rd),.dpc_4(dpc_4),
                 .da(da),.db(db),.dd(dd),.clk(clk),.rst(rst),.e_cancel(e_cancel),.e_wr_reg(e_wr_reg),.e_m_to_reg(e_m_to_reg),
                 .e_wr_mem(e_wr_mem),.e_call(e_call),.e_aluc(e_aluc),.e_rd(e_rd),.e_pc_4(e_pc_4),.ea(ea),.eb(eb),.ed(ed));
pl_stage_exe exe_stage(.ea(ea),.eb(eb),.e_pc_4(e_pc_4),.e_aluc(e_aluc),.e_call(e_call),.eal(eal));
pl_reg_em em_reg(.e_wr_reg(e_wr_reg),.e_m_to_reg(e_m_to_reg),.e_wr_mem(e_wr_mem),.eal(eal),.ed(ed),.e_rd(e_rd),
                 .clk(clk),.rst(rst),.m_wr_reg(m_wr_reg),.m_m_to_reg(m_m_to_reg),.m_wr_mem(m_wr_mem),.mal(mal),
                 .md(md),.m_rd(m_rd));
pl_stage_mem mem_stage(.m_wr_mem(m_wr_mem),.mal(mal),.md(md),.clk(clk),.mm(mm));
pl_reg_mw mw_rwg(.m_wr_reg(m_wr_reg),.m_m_to_reg(m_m_to_reg),.mm(mm),.mal(mal),.m_rd(m_rd),.clk(clk),
                  .rst(rst),.w_wr_reg(w_wr_reg),.w_m_to_reg(w_m_to_reg),.wm(wm),.wal(wal),.w_rd(w_rd));
pl_stage_wb wb_stage(.wal(wal),.wm(wm),.w_m_to_reg(w_m_to_reg),.wres(wres));
endmodule

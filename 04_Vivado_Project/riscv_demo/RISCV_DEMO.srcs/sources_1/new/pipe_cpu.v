module dff_32(
    input [31:0] d,
    input enb,
    input clk,
    input rst,
    output reg [31:0] q
);
always @(posedge clk) begin
    if (rst) begin
        q <= 32'd0;
    end
    else if (enb) begin
        q <= d;
    end
end
endmodule

module mux_2x1(
    input [31:0]a0,
    input [31:0]a1,
    input sel,
    output [31:0] out_mux_2x1
);
assign out_mux_2x1= (sel==0)?a0:a1;
endmodule

module mux_4x1(
    input [31:0] a0, a1, a2, a3,
    input [1:0] sel,
    output [31:0] out_mux_4x1
);
    assign out_mux_4x1 = (sel == 2'b00) ? a0 :
                         (sel == 2'b01) ? a1 :
                         (sel == 2'b10) ? a2 : a3;
endmodule

module p4(
    input [31:0] pc,
    output [31:0] p4
);
assign p4=pc+32'd4;
endmodule

module alu(
    input  [31:0] a, b,
    input  [3:0]  aluc,
    output reg [31:0] r,
    output z
);
always @(*) begin
    casex (aluc)
        4'bx000: r = a + b;
        4'bx001: r = a - b;
        4'bx010: r = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
        4'b1011: r = a ^ b;
        4'bx100: r = a | b;
        4'bx101: r = a & b;
        4'b0011: r = a << b[4:0];
        4'b0111: r = a >> b[4:0];
        4'b1111: r = $signed(a) >>> b[4:0];
        4'bx110: r = b;
        default: r = 32'd0;
    endcase
end
assign z = ~|r;
endmodule

module equ(
    input [31:0] a,b,
    output z
);
assign z=(a==b)? 1:0;
endmodule

module imme(
    input [31:0] inst,
    input [1:0] alui,
    output reg  [31:0] imm
);
always@(*) begin
    case(alui)
        2'b00: imm={{21{inst[31]}},inst[30:20]};
        2'b01: imm={27'b0,inst[24:20]};
        2'b10: imm={{21{inst[31]}},inst[30:25],inst[11:7]};
        2'b11: imm={inst[31:12],12'b0};
        default: imm=32'd0;
    endcase
end
endmodule

module branch_addr(
    input [31:0] pc,
    input [31:0] inst,
    output [31:0] tgt_addr
);
wire [31:0] offset_addr= {{19{inst[31]}},inst[31],inst[7],inst[30:25],inst[11:8],1'b0};
assign tgt_addr=pc+offset_addr;
endmodule

module jal_addr(
    input [31:0] inst,
    input [31:0] pc,
    output [31:0] tgt_addr
);
wire [31:0] offset_addr= {{12{inst[31]}},inst[19:12],inst[20],inst[30:21],1'b0};
assign tgt_addr=pc+offset_addr;
endmodule

module jalr_addr(
    input [31:0] inst,
    input [31:0] rf_out,
    output [31:0] tgt_addr
);
wire [31:0] sign_value={{20{inst[31]}},inst[31:20]};
wire [31:0] addr=sign_value+rf_out;
assign tgt_addr={addr[31:1],1'b0};
endmodule

module regfile(
    input clk,
    input rst,
    input [4:0] rna,
    input [4:0] rnb,
    input [31:0] d,
    input [4:0] wn,
    input we,
    output [31:0] qa,
    output [31:0] qb
);
reg [31:0] registers [31:0];
integer i;

assign qa=(rna==5'd0)?0:registers[rna];
assign qb=(rnb==5'd0)?0:registers[rnb];

always@(posedge clk) begin
     if (rst) begin
        for (i = 0; i < 32; i = i + 1)
            registers[i] <= 32'd0;
    end
    else if((wn!=0)&&we) begin
        registers[wn]<=d;
    end
end
endmodule

module Dmem(
    input [31:0]addr,
    input [31:0] datain,
    input clk,
    input we,
    input rst,
    output [31:0] dataout
);
reg [31:0] mem [31:0];
integer i;

assign dataout=mem[addr[6:2]];

always@(posedge clk) begin
    if(rst) begin
        for(i=0;i<32;i=i+1) begin
            mem[i]<=0;
        end
    end
    else if(we) begin
        mem[addr[6:2]]<=datain;
    end
end
endmodule

module pip_instmem (a, inst);

input  [31:0] a;
output [31:0] inst;

reg [31:0] rom [0:31];

//initial begin
//    rom[5'h00] = 32'h100000B7;
//    rom[5'h01] = 32'h0FF00113;
//    rom[5'h02] = 32'h0020AA23;

//    rom[5'h03] = 32'h04100213;
//    rom[5'h04] = 32'h02000293;
//    rom[5'h05] = 32'h0041A023;
//    rom[5'h06] = 32'h00220213;
//    rom[5'h07] = 32'h00418193;
//    rom[5'h08] = 32'hFE519AE3;

//    rom[5'h09] = 32'h00000193;
//    rom[5'h0A] = 32'h00000313;
//    rom[5'h0B] = 32'h00000393;

//    rom[5'h0C] = 32'h0001A403;
//    rom[5'h0D] = 32'h00830333;
//    rom[5'h0E] = 32'h00138393;
//    rom[5'h0F] = 32'h00418193;

//    rom[5'h10] = 32'h00000493;
//    rom[5'h11] = 32'h00030533;
//    rom[5'h12] = 32'h40750533;
//    rom[5'h13] = 32'h00148493;
//    rom[5'h14] = 32'h007525B3;
//    rom[5'h15] = 32'hFE058AE3;

//    rom[5'h16] = 32'h0040A583;
//    rom[5'h17] = 32'hFE059EE3;
//    rom[5'h18] = 32'h0090A023;

//    rom[5'h19] = 32'h00164613;
//    rom[5'h1A] = 32'h00C0A823;

//    rom[5'h1B] = 32'h000016B7;
//    rom[5'h1C] = 32'hFFF68693;
//    rom[5'h1D] = 32'hFE069EE3;

//    rom[5'h1E] = 32'hFA519CE3;
//    rom[5'h1F] = 32'hFA9FF06F;
//end

initial begin
     $readmemh("riscv_1_demo.mem", rom);
end

assign inst = rom[a[6:2]];

endmodule


module pip_idcu(
    input  [6:0] opcode,
    input  [6:0] func7,
    input  [2:0] func3,
    input  [4:0] rs1, rs2,

    input  [4:0] mrd,
    input        mm2reg,
    input        mwreg,

    input  [4:0] erd,
    input        em2reg,
    input        ewreg,
    input        ecancel,

    input        z,

    output       wpcir,
    output       cancel,
    output       wreg,
    output       m2reg,
    output       wmem,
    output       call,
    output [1:0] pcsrc,
    output [3:0] aluc,
    output [1:0] alui,
    output       bimm,
    output reg [1:0] fwda,
    output reg [1:0] fwdb
);

wire i_add  = (opcode==7'b0110011) && (func3==3'b000) && (func7==7'b0000000);
wire i_sub  = (opcode==7'b0110011) && (func3==3'b000) && (func7==7'b0100000);
wire i_slt  = (opcode==7'b0110011) && (func3==3'b010) && (func7==7'b0000000);
wire i_xor  = (opcode==7'b0110011) && (func3==3'b100) && (func7==7'b0000000);
wire i_or   = (opcode==7'b0110011) && (func3==3'b110) && (func7==7'b0000000);
wire i_and  = (opcode==7'b0110011) && (func3==3'b111) && (func7==7'b0000000);

wire i_slli = (opcode==7'b0010011) && (func3==3'b001) && (func7==7'b0000000);
wire i_srli = (opcode==7'b0010011) && (func3==3'b101) && (func7==7'b0000000);
wire i_srai = (opcode==7'b0010011) && (func3==3'b101) && (func7==7'b0100000);

wire i_jalr = (opcode==7'b1100111) && (func3==3'b000);
wire i_addi = (opcode==7'b0010011) && (func3==3'b000);
wire i_xori = (opcode==7'b0010011) && (func3==3'b100);
wire i_ori  = (opcode==7'b0010011) && (func3==3'b110);
wire i_andi = (opcode==7'b0010011) && (func3==3'b111);
wire i_lw   = (opcode==7'b0000011) && (func3==3'b010);

wire i_sw   = (opcode==7'b0100011) && (func3==3'b010);

wire i_beq  = (opcode==7'b1100011) && (func3==3'b000);
wire i_bne  = (opcode==7'b1100011) && (func3==3'b001);

wire i_jal  = (opcode==7'b1101111);
wire i_lui  = (opcode==7'b0110111);

wire i_rs1 = i_jalr | i_beq | i_bne | i_lw | i_sw | i_addi |
             i_xori | i_ori | i_andi | i_slli | i_srli | i_srai |
             i_add  | i_sub | i_slt  | i_xor  | i_or   | i_and;

wire i_rs2 = i_beq | i_bne | i_sw |
             i_add | i_sub | i_slt | i_xor | i_or | i_and;

assign wpcir = ~(ewreg & em2reg & (erd != 5'd0) &
                 ((i_rs1 & (erd == rs1)) |
                  (i_rs2 & (erd == rs2))));

wire take = i_jal | i_jalr | (i_beq & z) | (i_bne & ~z);

assign cancel = take & wpcir & ~ecancel;

assign pcsrc[0] = (i_jal | (i_beq & z) | (i_bne & ~z)) & ~ecancel;
assign pcsrc[1] = (i_jal | i_jalr) & ~ecancel;

assign wmem  = i_sw & wpcir & ~ecancel;
assign m2reg = i_lw;
assign call  = i_jal | i_jalr;

assign wreg = (i_add  | i_sub  | i_slt  | i_xor  | i_or   | i_and  |
               i_slli | i_srli | i_srai | i_jalr | i_addi | i_xori |
               i_ori  | i_andi | i_lw   | i_jal  | i_lui) & wpcir & ~ecancel;

assign alui[0] = i_slli | i_srli | i_srai | i_lui;
assign alui[1] = i_sw   | i_lui;

assign bimm = i_slli | i_srai | i_srli | i_addi | i_xori | i_ori | i_andi |
              i_lw   | i_sw   | i_lui;

assign aluc[0] = i_sub | i_xor | i_and | i_slli | i_srli | i_srai | i_xori |
                 i_andi | i_beq | i_bne;
assign aluc[1] = i_slt | i_xor | i_slli | i_srli | i_srai | i_xori | i_lui;
assign aluc[2] = i_or | i_ori | i_and | i_andi | i_lui | i_srli | i_srai;
assign aluc[3] = i_xori | i_xor | i_srai;

always @(*) begin
    fwda = 2'b00;
    if (ewreg && !em2reg && (erd != 5'd0) && i_rs1 && (erd == rs1))
        fwda = 2'b01;
    else if (mwreg && !mm2reg && (mrd != 5'd0) && i_rs1 && (mrd == rs1))
        fwda = 2'b10;
    else if (mwreg &&  mm2reg && (mrd != 5'd0) && i_rs1 && (mrd == rs1))
        fwda = 2'b11;
end

always @(*) begin
    fwdb = 2'b00;
    if (ewreg && !em2reg && (erd != 5'd0) && i_rs2 && (erd == rs2))
        fwdb = 2'b01;
    else if (mwreg && !mm2reg && (mrd != 5'd0) && i_rs2 && (mrd == rs2))
        fwdb = 2'b10;
    else if (mwreg &&  mm2reg && (mrd != 5'd0) && i_rs2 && (mrd == rs2))
        fwdb = 2'b11;
end

endmodule

module pipe_pc(
    input clk,
    input rst,
    input wpcir,
    input [31:0] npc,
    output [31:0] pc
);
dff_32 prog_cntr(.d(npc),.q(pc),.clk(clk),.rst(rst),.enb(wpcir));
endmodule

module mem_latency #(parameter LAT = 3)(
    input  clk, rst,
    input  req,
    output ready
);
    reg [3:0] cnt;
    assign ready = req && (cnt == LAT-1);

    always @(posedge clk) begin
        if (rst || ready || !req) cnt <= 4'd0;
        else                      cnt <= cnt + 1'b1;
    end
endmodule

module i_cache(
    input clk,
    input rst,

    input  [31:0] p_a,
    output [31:0] p_din,
    input         p_strobe,
    input         p_adv,
    output        p_ready,

    output [31:0] m_a,
    input  [31:0] m_dout,
    output        m_strobe,
    input         m_ready,

    output reg [31:0] acc_cnt,
    output reg [31:0] hit_cnt
);

reg        i_valid [7:0];
reg [26:0] i_tag   [7:0];
reg [31:0] i_data  [7:0];

wire [26:0] tag;
wire [2:0]  index;
wire        valid;
wire [26:0] tag_out;
wire [31:0] c_dout;

wire cache_hit;
wire cache_miss;
wire c_write;

integer i;

assign tag   = p_a[31:5];
assign index = p_a[4:2];

assign valid   = i_valid[index];
assign tag_out = i_tag[index];
assign c_dout  = i_data[index];

assign cache_hit  = p_strobe && valid && (tag_out == tag);
assign cache_miss = p_strobe && !(valid && (tag_out == tag));

assign c_write = cache_miss && m_ready;

always @(posedge clk) begin
    if (rst) begin
        for (i = 0; i < 8; i = i + 1)
            i_valid[i] <= 1'b0;
        acc_cnt <= 32'b0;
        hit_cnt <= 32'b0;
    end
    else begin
        if (c_write) begin
            i_valid[index] <= 1'b1;
            i_tag[index]   <= tag;
            i_data[index]  <= m_dout;
        end

        if (p_strobe && p_ready && p_adv) begin
            acc_cnt <= acc_cnt + 1;
            if (cache_hit) hit_cnt <= hit_cnt + 1;
        end
    end
end

assign m_a      = p_a;
assign m_strobe = cache_miss;

assign p_ready = cache_hit | (cache_miss & m_ready);
assign p_din   = cache_hit ? c_dout : m_dout;

endmodule

module pipe_if #(
    parameter I_LAT = 3
)(
    input         clk,
    input         rst,
    input         redirect,
    input         adv,
    input  [1:0]  pcsrc,
    input  [31:0] bra, jalra, jala,
    input  [31:0] pc,
    output [31:0] npc,
    output [31:0] pc4,
    output [31:0] ins,
    output        i_ready,
    output [31:0] i_acc_cnt,
    output [31:0] i_hit_cnt
);

wire [31:0] m_a;
wire [31:0] m_dout;
wire        m_strobe;
wire        m_ready;

mux_4x1 mux_pipe_if(
    .a0(pc4), .a1(bra), .a2(jalra), .a3(jala),
    .sel(pcsrc), .out_mux_4x1(npc)
);

p4 pcplus4(.pc(pc), .p4(pc4));

mem_latency #(.LAT(I_LAT)) u_ilat(
    .clk   (clk),
    .rst   (rst | redirect),
    .req   (m_strobe),
    .ready (m_ready)
);

i_cache u_icache(
    .clk      (clk),
    .rst      (rst),

    .p_a      (pc),
    .p_din    (ins),
    .p_strobe (1'b1),
    .p_adv    (adv),
    .p_ready  (i_ready),

    .m_a      (m_a),
    .m_dout   (m_dout),
    .m_strobe (m_strobe),
    .m_ready  (m_ready),

    .acc_cnt  (i_acc_cnt),
    .hit_cnt  (i_hit_cnt)
);

pip_instmem ist_mem(.a(m_a), .inst(m_dout));

endmodule

module pipe_ir(
    input         clk,
    input         rst,
    input         wpcir,
    input  [31:0] pc,
    input  [31:0] pc4,
    input  [31:0] ins,
    output [31:0] inst,
    output [31:0] dpc,
    output [31:0] dpc4
);
dff_32 pc_reg  (.d(pc),  .enb(wpcir), .clk(clk), .rst(rst), .q(dpc));
dff_32 pc4_reg (.d(pc4), .enb(wpcir), .clk(clk), .rst(rst), .q(dpc4));
dff_32 ir_reg  (.d(ins), .enb(wpcir), .clk(clk), .rst(rst), .q(inst));
endmodule

module pipe_id(
    input         clk,
    input         rst,

    input  [31:0] inst,
    input  [31:0] dpc,

    input  [4:0]  erd,
    input         ewreg,
    input         em2reg,
    input         ecancel,
    input  [31:0] eal,

    input  [4:0]  mrd,
    input         mwreg,
    input         mm2reg,
    input  [31:0] mal,
    input  [31:0] mm,

    input         wwreg,
    input  [4:0]  wrd,
    input  [31:0] wres,

    output        wpcir,
    output [1:0]  pcsrc,
    output [31:0] bra,
    output [31:0] jalra,
    output [31:0] jala,

    output        wreg,
    output        m2reg,
    output        wmem,
    output        call,
    output [3:0]  aluc,
    output        cancel,
    output [31:0] da,
    output [31:0] db,
    output [31:0] dd
);

wire [6:0] opcode = inst[6:0];
wire [2:0] func3  = inst[14:12];
wire [6:0] func7  = inst[31:25];

wire [4:0] rs1 = inst[19:15];
wire [4:0] rs2 = inst[24:20];

wire [1:0] alui;
wire [1:0] fwda;
wire [1:0] fwdb;
wire bimm;
wire z;

wire [31:0] qa;
wire [31:0] qb;
wire [31:0] imm;
wire [31:0] out_mux2;

pip_idcu cu_id(
    .opcode  (opcode),
    .func7   (func7),
    .func3   (func3),
    .rs1     (rs1),
    .rs2     (rs2),

    .mrd     (mrd),
    .mm2reg  (mm2reg),
    .mwreg   (mwreg),

    .erd     (erd),
    .em2reg  (em2reg),
    .ewreg   (ewreg),
    .ecancel (ecancel),

    .z       (z),

    .wpcir   (wpcir),
    .cancel  (cancel),
    .wreg    (wreg),
    .m2reg   (m2reg),
    .wmem    (wmem),
    .call    (call),
    .pcsrc   (pcsrc),
    .aluc    (aluc),
    .alui    (alui),
    .bimm    (bimm),
    .fwda    (fwda),
    .fwdb    (fwdb)
);

imme pip_immeid(
    .inst(inst),
    .alui(alui),
    .imm(imm)
);

regfile pip_regfileid(
    .clk(~clk),
    .rst(rst),
    .rna(rs1),
    .rnb(rs2),
    .d(wres),
    .wn(wrd),
    .we(wwreg),
    .qa(qa),
    .qb(qb)
);

mux_4x1 pip_mux1_4x1(
    .a0(qa),
    .a1(eal),
    .a2(mal),
    .a3(mm),
    .sel(fwda),
    .out_mux_4x1(da)
);

mux_4x1 pip_mux2_4x1(
    .a0(qb),
    .a1(eal),
    .a2(mal),
    .a3(mm),
    .sel(fwdb),
    .out_mux_4x1(out_mux2)
);

equ equ_pip(
    .a(da),
    .b(out_mux2),
    .z(z)
);

branch_addr bra_i(
    .pc(dpc),
    .inst(inst),
    .tgt_addr(bra)
);

jal_addr jala_i(
    .inst(inst),
    .pc(dpc),
    .tgt_addr(jala)
);

jalr_addr jalra_i(
    .inst(inst),
    .rf_out(da),
    .tgt_addr(jalra)
);

mux_2x1 pip_mux1_2x1(
    .a0(out_mux2),
    .a1(imm),
    .sel(bimm),
    .out_mux_2x1(db)
);

assign dd = out_mux2;

endmodule

module pipe_exe(
    input  [31:0] ea, eb,
    input  [31:0] ed,
    input  [4:0]  erd,
    input  [31:0] epc4,
    input         ewreg,
    input         em2reg,
    input         ewmem,
    input         ecall,
    input  [3:0]  ealuc,

    output [31:0] eal,
    output [31:0] eed,
    output [4:0]  eerd,
    output        eewreg,
    output        eem2reg,
    output        eewmem
);

wire [31:0] ealu;
wire        unused_z;

alu u_alu(
    .a    (ea),
    .b    (eb),
    .aluc (ealuc),
    .r    (ealu),
    .z    (unused_z)
);

mux_2x1 u_result_mux(
    .a0          (ealu),
    .a1          (epc4),
    .sel         (ecall),
    .out_mux_2x1 (eal)
);

assign eewreg  = ewreg;
assign eewmem  = ewmem;
assign eem2reg = em2reg;
assign eerd    = erd;
assign eed     = ed;

endmodule

module pipe_dex(
    input         clk,
    input         rst,
    input         en,

    input         cancel,
    input         wreg,
    input         m2reg,
    input         wmem,
    input         call,
    input  [3:0]  aluc,
    input  [4:0]  rd,
    input  [31:0] dpc4,
    input  [31:0] da,
    input  [31:0] db,
    input  [31:0] dd,

    output reg        ecancel,
    output reg        ewreg,
    output reg        em2reg,
    output reg        ewmem,
    output reg        ecall,
    output reg [3:0]  ealuc,
    output reg [4:0]  erd,
    output reg [31:0] epc4,
    output reg [31:0] ea,
    output reg [31:0] eb,
    output reg [31:0] ed
);

always @(posedge clk) begin
    if (rst) begin
        ecancel <= 1'b0;
        ewreg   <= 1'b0;
        em2reg  <= 1'b0;
        ewmem   <= 1'b0;
        ecall   <= 1'b0;
        ealuc   <= 4'b0;
        erd     <= 5'b0;
        epc4    <= 32'b0;
        ea      <= 32'b0;
        eb      <= 32'b0;
        ed      <= 32'b0;
    end else if (en) begin
        ecancel <= cancel;
        ewreg   <= wreg;
        em2reg  <= m2reg;
        ewmem   <= wmem;
        ecall   <= call;
        ealuc   <= aluc;
        erd     <= rd;
        epc4    <= dpc4;
        ea      <= da;
        eb      <= db;
        ed      <= dd;
    end
end

endmodule

module pipe_emem(
    input         clk,
    input         rst,
    input         en,

    input  [31:0] eal,
    input  [31:0] eed,
    input  [4:0]  eerd,
    input         eewreg,
    input         eem2reg,
    input         eewmem,

    output reg [31:0] mal,
    output reg [31:0] md,
    output reg [4:0]  mrd,
    output reg        mwreg,
    output reg        mm2reg,
    output reg        mwmem
);

always @(posedge clk) begin
    if (rst) begin
        mal    <= 32'd0;
        md     <= 32'd0;
        mrd    <= 5'd0;
        mwreg  <= 1'b0;
        mm2reg <= 1'b0;
        mwmem  <= 1'b0;
    end
    else if (en) begin
        mal    <= eal;
        md     <= eed;
        mrd    <= eerd;
        mwreg  <= eewreg;
        mm2reg <= eem2reg;
        mwmem  <= eewmem;
    end
end

endmodule

module pipe_mem #(
    parameter UART_CLK_FREQ = 100_000_000,
    parameter UART_BAUD     = 9600,
    parameter RAM_LAT       = 3
) (
    input         clk,
    input         rst,

    input  [31:0] mal,
    input  [31:0] md,
    input  [4:0]  mrd,
    input         mwreg,
    input         mm2reg,
    input         mwmem,

    input  [7:0]  gpio_in_data,
    output [7:0]  gpio_out,
    output [7:0]  gpio_direction,

    output        uart_tx_out,

    output [31:0] mm,
    output        p_ready,

    output [31:0] mmal,
    output [4:0]  mmrd,
    output        mmwreg,
    output        mmm2reg
);

wire        p_strobe = mwmem | (mwreg & mm2reg);

wire uart_sel, gpio_sel, mem_sel;

address_decoder u_dec(
    .address  (mal),
    .valid    (p_strobe),
    .uart_sel (uart_sel),
    .gpio_sel (gpio_sel),
    .mem_sel  (mem_sel)
);

wire uncached = p_strobe & ~mem_sel;

wire [31:0] m_a, m_din, m_dout;
wire        m_strobe, m_rw;
wire [31:0] acc_cnt, hit_cnt;

wire [31:0] ram_dout;
wire [31:0] gpio_rdata;
wire [31:0] uart_rdata;

wire ram_req   = m_strobe & mem_sel;
wire ram_ready;
wire m_ready   = ram_req ? ram_ready : 1'b1;

mem_latency #(.LAT(RAM_LAT)) u_lat(
    .clk   (clk),
    .rst   (rst),
    .req   (ram_req),
    .ready (ram_ready)
);

assign m_dout = mem_sel  ? ram_dout   :
                gpio_sel ? gpio_rdata :
                uart_sel ? uart_rdata :
                           32'd0;

d_cache u_dcache(
    .clk      (clk),
    .rst      (rst),

    .p_a      (mal),
    .p_dout   (md),
    .p_din    (mm),
    .p_strobe (p_strobe),
    .p_rw     (mwmem),
    .uncached (uncached),
    .p_ready  (p_ready),

    .m_a      (m_a),
    .m_din    (m_din),
    .m_dout   (m_dout),
    .m_strobe (m_strobe),
    .m_rw     (m_rw),
    .m_ready  (m_ready),

    .acc_cnt  (acc_cnt),
    .hit_cnt  (hit_cnt)
);

Dmem u_dmem(
    .addr    (m_a),
    .datain  (m_din),
    .clk     (clk),
    .we      (m_strobe & m_rw & mem_sel & m_ready),
    .rst     (rst),
    .dataout (ram_dout)
);

gpio_controller u_gpio(
    .clk            (clk),
    .rst            (rst),
    .wr_en          (m_strobe & m_rw & gpio_sel),
    .address        (m_a),
    .write_data     (m_din),
    .gpio_in_data   (gpio_in_data),
    .gpio_out       (gpio_out),
    .gpio_direction (gpio_direction),
    .read_data      (gpio_rdata)
);

uart_mmio #(.CLK_FREQ(UART_CLK_FREQ), .BAUD(UART_BAUD)) u_uart(
    .clk        (clk),
    .rst        (rst),
    .wr_en      (m_strobe & m_rw & uart_sel),
    .address    (m_a),
    .write_data (m_din),
    .read_data  (uart_rdata),
    .tx         (uart_tx_out)
);

assign mmal    = mal;
assign mmrd    = mrd;
assign mmwreg  = mwreg;
assign mmm2reg = mm2reg;

endmodule

module pipe_mwb(
    input         clk,
    input         rst,

    input  [31:0] mmal,
    input  [31:0] mm,
    input  [4:0]  mmrd,
    input         mmwreg,
    input         mmm2reg,

    output reg [31:0] wal,
    output reg [31:0] wm,
    output reg [4:0]  wrd,
    output reg        wwreg,
    output reg        wm2reg
);

always @(posedge clk) begin
    if (rst) begin
        wal    <= 32'd0;
        wm     <= 32'd0;
        wrd    <= 5'd0;
        wwreg  <= 1'b0;
        wm2reg <= 1'b0;
    end
    else begin
        wal    <= mmal;
        wm     <= mm;
        wrd    <= mmrd;
        wwreg  <= mmwreg;
        wm2reg <= mmm2reg;
    end
end

endmodule

module pipe_wb(
    input  [31:0] wal, wm,
    input  [4:0]  wrd,
    input         wm2reg,
    input         wwreg,

    output [4:0]  wrd_out,
    output        we_out,
    output [31:0] wres
);

mux_2x1 u_wb_mux(
    .a0          (wal),
    .a1          (wm),
    .sel         (wm2reg),
    .out_mux_2x1 (wres)
);

assign wrd_out = wrd;
assign we_out  = wwreg;

endmodule

module pipe_cpu #(
    parameter UART_CLK_FREQ = 50_000_000,
    parameter UART_BAUD     = 9600,
    parameter RAM_LAT       = 3,
    parameter I_LAT         = 3
)(
    input         clk,
    input         rst,

    input  [7:0]  gpio_in_data,
    output [7:0]  gpio_out,
    output [7:0]  gpio_direction,
    output        uart_tx_out
);

wire [31:0] npc, pc, pc4, ins;
wire        wpcir;

wire [31:0] inst, dpc, dpc4;

wire [1:0]  pcsrc;
wire [31:0] bra, jalra, jala;
wire        wreg, m2reg, wmem, call, cancel;
wire [3:0]  aluc;
wire [31:0] da, db, dd;
wire [4:0]  rd_id = inst[11:7];

wire        ecancel, ewreg, em2reg, ewmem, ecall;
wire [3:0]  ealuc;
wire [4:0]  erd;
wire [31:0] epc4, ea, eb, ed;

wire [31:0] eal, eed;
wire [4:0]  eerd;
wire        eewreg, eem2reg, eewmem;

wire [31:0] mal, md;
wire [4:0]  mrd;
wire        mwreg, mm2reg, mwmem;

wire [31:0] mm;
wire [31:0] mmal;
wire [4:0]  mmrd;
wire        mmwreg, mmm2reg;

wire [31:0] wal, wm;
wire [4:0]  wrd;
wire        wwreg, wm2reg;

wire [4:0]  wrd_out;
wire        we_out;
wire [31:0] wres;

wire        p_ready;
wire        mem_stall = (mwmem | (mwreg & mm2reg)) & ~p_ready;
wire        en        = ~mem_stall;

wire        i_ready;
wire [31:0] i_acc_cnt, i_hit_cnt;
wire        ir_en     = wpcir & en;
wire        redirect  = (|pcsrc) & ir_en;
wire        pc_en     = ir_en & (i_ready | redirect);
wire [31:0] ins_ir    = i_ready ? ins : 32'd0;

pipe_pc u_pc(
    .clk   (clk),
    .rst   (rst),
    .wpcir (pc_en),
    .npc   (npc),
    .pc    (pc)
);

pipe_if #(.I_LAT(I_LAT)) u_if(
    .clk       (clk),
    .rst       (rst),
    .redirect  (redirect),
    .adv       (ir_en),
    .pcsrc     (pcsrc),
    .bra       (bra),
    .jalra     (jalra),
    .jala      (jala),
    .pc        (pc),
    .npc       (npc),
    .pc4       (pc4),
    .ins       (ins),
    .i_ready   (i_ready),
    .i_acc_cnt (i_acc_cnt),
    .i_hit_cnt (i_hit_cnt)
);

pipe_ir u_ir(
    .clk   (clk),
    .rst   (rst),
    .wpcir (ir_en),
    .pc    (pc),
    .pc4   (pc4),
    .ins   (ins_ir),
    .inst  (inst),
    .dpc   (dpc),
    .dpc4  (dpc4)
);

pipe_id u_id(
    .clk     (clk),
    .rst     (rst),

    .inst    (inst),
    .dpc     (dpc),

    .erd     (erd),
    .ewreg   (ewreg),
    .em2reg  (em2reg),
    .ecancel (ecancel),
    .eal     (eal),

    .mrd     (mrd),
    .mwreg   (mwreg),
    .mm2reg  (mm2reg),
    .mal     (mal),
    .mm      (mm),

    .wwreg   (we_out),
    .wrd     (wrd_out),
    .wres    (wres),

    .wpcir   (wpcir),
    .pcsrc   (pcsrc),
    .bra     (bra),
    .jalra   (jalra),
    .jala    (jala),

    .wreg    (wreg),
    .m2reg   (m2reg),
    .wmem    (wmem),
    .call    (call),
    .aluc    (aluc),
    .cancel  (cancel),
    .da      (da),
    .db      (db),
    .dd      (dd)
);

pipe_dex u_dex(
    .clk     (clk),
    .rst     (rst),
    .en      (en),

    .cancel  (cancel),
    .wreg    (wreg),
    .m2reg   (m2reg),
    .wmem    (wmem),
    .call    (call),
    .aluc    (aluc),
    .rd      (rd_id),
    .dpc4    (dpc4),
    .da      (da),
    .db      (db),
    .dd      (dd),

    .ecancel (ecancel),
    .ewreg   (ewreg),
    .em2reg  (em2reg),
    .ewmem   (ewmem),
    .ecall   (ecall),
    .ealuc   (ealuc),
    .erd     (erd),
    .epc4    (epc4),
    .ea      (ea),
    .eb      (eb),
    .ed      (ed)
);

pipe_exe u_exe(
    .ea      (ea),
    .eb      (eb),
    .ed      (ed),
    .erd     (erd),
    .epc4    (epc4),
    .ewreg   (ewreg),
    .em2reg  (em2reg),
    .ewmem   (ewmem),
    .ecall   (ecall),
    .ealuc   (ealuc),

    .eal     (eal),
    .eed     (eed),
    .eerd    (eerd),
    .eewreg  (eewreg),
    .eem2reg (eem2reg),
    .eewmem  (eewmem)
);

pipe_emem u_emem(
    .clk     (clk),
    .rst     (rst),
    .en      (en),

    .eal     (eal),
    .eed     (eed),
    .eerd    (eerd),
    .eewreg  (eewreg),
    .eem2reg (eem2reg),
    .eewmem  (eewmem),

    .mal     (mal),
    .md      (md),
    .mrd     (mrd),
    .mwreg   (mwreg),
    .mm2reg  (mm2reg),
    .mwmem   (mwmem)
);

pipe_mem #(.UART_CLK_FREQ(UART_CLK_FREQ), .UART_BAUD(UART_BAUD), .RAM_LAT(RAM_LAT)) u_mem(
    .clk     (clk),
    .rst     (rst),

    .mal     (mal),
    .md      (md),
    .mrd     (mrd),
    .mwreg   (mwreg),
    .mm2reg  (mm2reg),
    .mwmem   (mwmem),

    .mm      (mm),
    .p_ready (p_ready),
    .gpio_in_data   (gpio_in_data),
    .gpio_out       (gpio_out),
    .gpio_direction (gpio_direction),
    .uart_tx_out    (uart_tx_out),

    .mmal    (mmal),
    .mmrd    (mmrd),
    .mmwreg  (mmwreg),
    .mmm2reg (mmm2reg)
);

pipe_mwb u_mwb(
    .clk     (clk),
    .rst     (rst),

    .mmal    (mmal),
    .mm      (mm),
    .mmrd    (mmrd),
    .mmwreg  (mmwreg & en),
    .mmm2reg (mmm2reg),

    .wal     (wal),
    .wm      (wm),
    .wrd     (wrd),
    .wwreg   (wwreg),
    .wm2reg  (wm2reg)
);

pipe_wb u_wb(
    .wal     (wal),
    .wm      (wm),
    .wrd     (wrd),
    .wm2reg  (wm2reg),
    .wwreg   (wwreg),

    .wrd_out (wrd_out),
    .we_out  (we_out),
    .wres    (wres)
);

endmodule

module d_cache(
    input clk,
    input rst,

    input  [31:0] p_a,
    input  [31:0] p_dout,
    output [31:0] p_din,
    input         p_strobe,
    input         p_rw,
    input         uncached,
    output        p_ready,

    output [31:0] m_a,
    output [31:0] m_din,
    input  [31:0] m_dout,
    output        m_strobe,
    output        m_rw,
    input         m_ready,

    output reg [31:0] acc_cnt,
    output reg [31:0] hit_cnt
);

reg        d_valid [7:0];
reg [26:0] d_tag   [7:0];
reg [31:0] d_data  [7:0];

wire [26:0] tag;
wire [2:0]  index;
wire        valid;
wire [26:0] tag_out;
wire [31:0] c_dout;

wire cache_hit;
wire cache_miss;

reg        c_write;
reg [31:0] c_din;

integer i;

assign tag   = p_a[31:5];
assign index = p_a[4:2];

always @(posedge clk) begin
    if (rst) begin
        for (i = 0; i < 8; i = i + 1)
            d_valid[i] <= 1'b0;
        acc_cnt <= 32'b0;
        hit_cnt <= 32'b0;
    end
    else begin
        if (c_write) begin
            d_valid[index] <= 1'b1;
            d_tag[index]   <= tag;
            d_data[index]  <= c_din;
        end

        if (p_strobe && p_ready && !uncached) begin
            acc_cnt <= acc_cnt + 1;
            if (cache_hit) hit_cnt <= hit_cnt + 1;
        end
    end
end

assign valid   = d_valid[index];
assign tag_out = d_tag[index];
assign c_dout  = d_data[index];

assign cache_hit =
    p_strobe && !uncached && valid && (tag_out == tag);

assign cache_miss =
    p_strobe && !uncached && (!valid || (tag_out != tag));

assign m_a   = p_a;
assign m_din = p_dout;
assign m_rw  = p_rw;

assign m_strobe =
    p_strobe && (uncached || p_rw || cache_miss);

assign p_ready =
    (~p_rw & cache_hit) |
    (~p_rw & cache_miss & m_ready) |
    ( p_rw & cache_hit & m_ready) |
    ( p_rw & cache_miss & m_ready) |
    ( p_strobe & uncached & m_ready);

assign p_din =
    (cache_hit && !uncached) ? c_dout : m_dout;

always @(*) begin
    c_din = 32'b0;

    if (p_rw && cache_hit && !uncached)
        c_din = p_dout;
    else if (!p_rw && cache_miss && m_ready && !uncached)
        c_din = m_dout;
end

always @(*) begin
    c_write = 1'b0;

    if (p_strobe && !uncached) begin
        if (p_rw && cache_hit && m_ready)
            c_write = 1'b1;
        else if (!p_rw && cache_miss && m_ready)
            c_write = 1'b1;
    end
end

endmodule

module address_decoder(
    input [31:0] address,
    input valid,
    output uart_sel,
    output gpio_sel,
    output mem_sel
);

assign uart_sel= valid && (address>=32'h1000_000_0 && address<=32'h1000_000_c);
assign gpio_sel= valid&&(address>=32'h1000_001_0 && address<=32'h1000_001_c);
assign mem_sel= valid&&(address<=32'h0000007F);
endmodule

module gpio_controller(
    input clk,
    input rst,
    input wr_en,
    input [31:0] address,
    input [31:0] write_data,
    input [7:0] gpio_in_data,
    output reg  [7:0] gpio_out,
    output reg [7:0]gpio_direction,
    output reg [31:0] read_data
);

reg [7:0] gpio_in_meta;
reg [7:0] gpio_in_sync;

always @(posedge clk) begin
    if (rst) begin
        gpio_in_meta <= 8'd0;
        gpio_in_sync <= 8'd0;
    end
    else begin
        gpio_in_meta <= gpio_in_data;
        gpio_in_sync <= gpio_in_meta;
    end
end

always @(posedge clk) begin
    if(rst) begin
        gpio_out<=8'd0;
        gpio_direction<=8'd0;
    end
    else if(wr_en) begin
        case(address)
        32'h10000010: begin
            gpio_out<=write_data[7:0];
        end
        32'h10000014: begin
            gpio_direction <= write_data[7:0];
        end
        default: begin
        end
        endcase
    end
end


always@(*) begin
    case(address)
    32'h10000010: begin
        read_data={24'd0,gpio_out};
    end
    32'h10000014: begin
        read_data={24'd0,gpio_direction};
    end
    32'h10000018: begin
        read_data={24'd0,gpio_in_sync};
    end
    default : begin
        read_data=32'd0;
    end
    endcase
end
endmodule

module uart_mmio #(
    parameter CLK_FREQ = 50_000_000,
    parameter BAUD     = 9600
) (
    input         clk,
    input         rst,
    input         wr_en,
    input  [31:0] address,
    input  [31:0] write_data,
    output [31:0] read_data,
    output        tx
);

    wire en;

    baud_rate_gen #(.clk_freq(CLK_FREQ), .baud(BAUD)) u_baud (
        .clk    (clk),
        .rst    (rst),
        .tx_enb (en),
        .rx_enb ()
    );

    wire busy;

    wire tx_wr = wr_en && (address == 32'h10000000);

    uart_tx u_tx (
        .clk     (clk),
        .rst     (rst),
        .wr_en   (tx_wr),
        .en      (en),
        .data_in (write_data[7:0]),
        .tx      (tx),
        .busy    (busy)
    );

    assign read_data = (address == 32'h10000004) ? {31'd0, busy} : 32'd0;

endmodule

module uart_tx (
    input clk,
    input wr_en,
    input rst,
    input en,
    input [7:0] data_in,
    output reg tx,
    output busy
);

    parameter IDLE  = 2'b00;
    parameter START = 2'b01;
    parameter DATA  = 2'b10;
    parameter STOP  = 2'b11;

    reg [7:0] data;
    reg [2:0] index;
    reg [1:0] state;
    reg       wr_d;

    wire wr_pulse = wr_en & ~wr_d;

    always @(posedge clk) begin
        if (rst) begin
            tx    <= 1'b1;
            state <= IDLE;
            index <= 3'd0;
            data  <= 8'd0;
            wr_d  <= 1'b0;
        end
        else begin
            wr_d <= wr_en;

            case (state)
                IDLE: begin
                    if (wr_pulse) begin
                        state <= START;
                        data  <= data_in;
                        index <= 3'b000;
                    end
                end

                START: begin
                    if (en) begin
                        tx    <= 1'b0;
                        state <= DATA;
                    end
                end

                DATA: begin
                    if (en) begin
                        tx <= data[index];
                        if (index == 3'h7) begin
                            state <= STOP;
                        end
                        else begin
                            index <= index + 1'b1;
                        end
                    end
                end

                STOP: begin
                    if (en) begin
                        tx    <= 1'b1;
                        state <= IDLE;
                    end
                end

                default: begin
                    tx    <= 1'b1;
                    state <= IDLE;
                end
            endcase
        end
    end

    assign busy = (state != IDLE);

endmodule

module baud_rate_gen #(
    parameter clk_freq =50_000_000,
    parameter baud=9600,
    parameter oversample=16
)
(
    input clk,
    input rst,
    output reg tx_enb,
    output reg rx_enb
);


localparam  TX_LIMIT =clk_freq/baud ;
localparam RX_LIMIT= clk_freq/(baud*oversample);

reg [$clog2(TX_LIMIT)-1:0] counter_tx;
reg [$clog2(RX_LIMIT)-1:0] counter_rx;


always@(posedge clk ) begin
    if(rst) begin
        tx_enb<=1'd0;
        rx_enb<=1'd0;
        counter_tx<=0;
        counter_rx<=0;
    end
    else begin
    if( counter_tx==TX_LIMIT-1) begin
        tx_enb<=1'b1;
        counter_tx<=0;
    end
    else begin
        tx_enb<=1'd0;
         counter_tx<=counter_tx+1'b1;
    end
    if( counter_rx==RX_LIMIT-1) begin
         rx_enb<=1'd1;
         counter_rx<=0;
    end
    else begin
        rx_enb<=1'd0;
        counter_rx<=counter_rx+1'b1;
    end
    end
end


endmodule

// Top-level wrapper for ZedBoard: 100 MHz board clock -> MMCM -> 50 MHz SoC clock
// Set this module as the Vivado top. Your existing file (pipe_cpu and all other modules) stays unchanged.

module top (
    input         clk,              // 100 MHz, ZedBoard Y9
    input         rst,              // BTNC, active high
    input  [7:0]  gpio_in_data,     // SW0-SW7
    output [7:0]  gpio_out,         // LD0-LD7
    output [7:0]  gpio_direction,   // JB Pmod
    output        uart_tx_out       // JA1
);

    // ------------------------------------------------------------
    // 100 MHz -> 50 MHz with MMCME2_BASE
    // VCO = 100 MHz * 10 / 1 = 1000 MHz (legal range 600-1200 MHz)
    // CLKOUT0 = 1000 / 20 = 50 MHz
    // ------------------------------------------------------------
    wire clkfb, clkfb_buf;
    wire clk_50_raw, clk_50;
    wire locked;

    MMCME2_BASE #(
        .BANDWIDTH        ("OPTIMIZED"),
        .CLKIN1_PERIOD    (10.0),
        .DIVCLK_DIVIDE    (1),
        .CLKFBOUT_MULT_F  (10.0),
        .CLKFBOUT_PHASE   (0.0),
        .CLKOUT0_DIVIDE_F (20.0),
        .CLKOUT0_DUTY_CYCLE(0.5),
        .CLKOUT0_PHASE    (0.0),
        .STARTUP_WAIT     ("FALSE")
    ) u_mmcm (
        .CLKIN1   (clk),
        .CLKFBIN  (clkfb_buf),
        .CLKFBOUT (clkfb),
        .CLKOUT0  (clk_50_raw),
        .LOCKED   (locked),
        .PWRDWN   (1'b0),
        .RST      (1'b0)
    );

    BUFG u_bufg_fb  (.I(clkfb),       .O(clkfb_buf));
    BUFG u_bufg_clk (.I(clk_50_raw),  .O(clk_50));

    // ------------------------------------------------------------
    // Reset: synchronise the button to clk_50, and hold reset
    // until the MMCM has locked
    // ------------------------------------------------------------
    (* ASYNC_REG = "TRUE" *) reg [1:0] rst_sync = 2'b11;

    always @(posedge clk_50)
        rst_sync <= {rst_sync[0], rst};

    wire rst_s = rst_sync[1] | ~locked;

    // ------------------------------------------------------------
    // SoC (UART_CLK_FREQ must match clk_50)
    // ------------------------------------------------------------
    pipe_cpu #(
        .UART_CLK_FREQ (50_000_000),
        .UART_BAUD     (9600),
        .RAM_LAT       (3),
        .I_LAT         (3)
    ) u_cpu (
        .clk            (clk_50),
        .rst            (rst_s),
        .gpio_in_data   (gpio_in_data),
        .gpio_out       (gpio_out),
        .gpio_direction (gpio_direction),
        .uart_tx_out    (uart_tx_out)
    );

endmodule
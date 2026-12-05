module mc_control_unit(clk,rst,opcode,fn_3,fn_7,z,bimm,call,m_to_reg,wr_mem,wr_reg, pcsrc ,alui,aluc,wpc,iord,wir,state);

input clk,rst;
output reg wpc,iord,wir;

input [6:0] opcode,fn_7;
input [2:0] fn_3;

///control unit
input z;
output reg bimm,call,m_to_reg,wr_mem,wr_reg;
output reg [1:0]  pcsrc ,alui;
output reg [3:0] aluc;

//r-type 
wire add_op = (opcode==7'b0110011) && (fn_3==3'b000) && (fn_7==7'b0000000);
wire sub_op = (opcode==7'b0110011) && (fn_3==3'b000) && (fn_7==7'b0100000);
wire slt_op = (opcode==7'b0110011) && (fn_3==3'b010) && (fn_7==7'b0000000);
wire xor_op = (opcode==7'b0110011) && (fn_3==3'b100) && (fn_7==7'b0000000);
wire  or_op = (opcode==7'b0110011) && (fn_3==3'b110) && (fn_7==7'b0000000);
wire and_op = (opcode==7'b0110011) && (fn_3==3'b111) && (fn_7==7'b0000000);

//h-type
wire slli_op = (opcode==7'b0010011) && (fn_3==3'b001) && (fn_7==7'b0000000);
wire srli_op = (opcode==7'b0010011) && (fn_3==3'b101) && (fn_7==7'b0000000);
wire srai_op = (opcode==7'b0010011) && (fn_3==3'b101) && (fn_7==7'b0100000);

//i-type
wire jalr_op = (opcode==7'b1100111) && (fn_3==3'b000);
wire addi_op = (opcode==7'b0010011) && (fn_3==3'b000);
wire xori_op = (opcode==7'b0010011) && (fn_3==3'b100);
wire  ori_op = (opcode==7'b0010011) && (fn_3==3'b110);
wire andi_op = (opcode==7'b0010011) && (fn_3==3'b111);
wire   lw_op = (opcode==7'b0000011) && (fn_3==3'b010);

//s-type
wire   sw_op = (opcode==7'b0100011) && (fn_3==3'b010);

//b-type
wire  beq_op = (opcode==7'b1100011) && (fn_3==3'b000);
wire  bne_op = (opcode==7'b1100011) && (fn_3==3'b001);

//j-type
wire  jal_op = (opcode==7'b1101111);

//u-type
wire  lui_op = (opcode==7'b0110111);

output reg [3:0] state; // state
reg [3:0] nxt_state; // next state
parameter [3:0] sif = 4'b0000, // IF state
                sid = 4'b0001, // ID state
                seal = 4'b1000, // EXE Arithmetic Logic state
                sebr = 4'b0100, // EXE Branch state
                sels = 4'b0010, // EXE Load/Store state
                smld = 4'b0011, // MEM Load state
                smst = 4'b0101, // MEM Store state
                swal = 4'b1001, // WB Arithmetic Logic state
                swld = 4'b0110; // WB Load state

always @(*)begin
    aluc = 4'bx000; // alu operation: add
    alui = 2'h0; // select imm[11:0]
    pcsrc = 2'h0; // select pc+4;
    m_to_reg = 0; // select reg c
    bimm = 0; // select a;
    call = 0; // neither jalr nor jal
    wr_reg = 0; // do not write regfile
    wr_mem = 0; // do not write memory
    wpc = 0; // do not write pc
    wir = 0; // do not write ir
    iord = 0;
    case(state)
        sif:begin
            wir=1'b1;
            nxt_state = sid;
        end
        sid:begin
            case(1'b1)
                beq_op| bne_op | jalr_op | jal_op :nxt_state =sebr;
                lw_op | sw_op : nxt_state =sels;
                default :nxt_state = seal ;
            endcase
        end
        seal : begin
            bimm = slli_op | srli_op | srai_op | addi_op | xori_op | ori_op | andi_op | lw_op | sw_op | lui_op ;
            alui[0] = slli_op | srli_op | srai_op | lui_op;
            alui[1] = sw_op | lui_op;
            aluc[0] = sub_op | xor_op | and_op | slli_op | srli_op | srai_op |xori_op | andi_op |beq_op |bne_op ;
            aluc[1] = slt_op | xor_op | slli_op | srli_op | srai_op |xori_op |lui_op;
            aluc[2] = or_op | and_op | srli_op | srai_op | ori_op |andi_op |lui_op;
            aluc[3] =xor_op | srai_op |xori_op ;
            nxt_state =swal;
        end
        swal : begin
            nxt_state = sif;
            pcsrc[0] = jal_op | (beq_op & z) |( bne_op & ~z);
            pcsrc[1] = jalr_op |jal_op;
            wpc = 1'b1;
            wr_reg =  add_op | sub_op | slt_op | xor_op | or_op | and_op | slli_op | srli_op | srai_op |jalr_op | addi_op | xori_op | ori_op | andi_op | lw_op | jal_op| lui_op;
            call = jalr_op |jal_op;
            m_to_reg = lw_op ;
        end
        sebr : begin
            nxt_state = sif;
            wpc = 1'b1;
            call = jalr_op |jal_op;
            bimm = slli_op | srli_op | srai_op | addi_op | xori_op | ori_op | andi_op | lw_op | sw_op | lui_op ;
            wr_reg =  add_op | sub_op | slt_op | xor_op | or_op | and_op | slli_op | srli_op | srai_op |jalr_op | addi_op | xori_op | ori_op | andi_op | lw_op | jal_op| lui_op;
            aluc[0] = sub_op | xor_op | and_op | slli_op | srli_op | srai_op |xori_op | andi_op |beq_op |bne_op ;
            aluc[1] = slt_op | xor_op | slli_op | srli_op | srai_op |xori_op |lui_op;
            aluc[2] = or_op | and_op | srli_op | srai_op | ori_op |andi_op |lui_op;
            aluc[3] =xor_op | srai_op |xori_op ;
            pcsrc[0] = jal_op | (beq_op & z) |( bne_op & ~z);
            pcsrc[1] = jalr_op |jal_op;
        end
        sels : begin
            case (1'b1)
                 lw_op : begin
                    nxt_state = smld;
                 end
                 sw_op : begin
                    nxt_state=smst;
                 end
                 default:nxt_state = sif;
            endcase
            aluc[0] = sub_op | xor_op | and_op | slli_op | srli_op | srai_op |xori_op | andi_op |beq_op |bne_op ;
            aluc[1] = slt_op | xor_op | slli_op | srli_op | srai_op |xori_op |lui_op;
            aluc[2] = or_op | and_op | srli_op | srai_op | ori_op |andi_op |lui_op;
            aluc[3] =xor_op | srai_op |xori_op ;
            bimm = slli_op | srli_op | srai_op | addi_op | xori_op | ori_op | andi_op | lw_op | sw_op | lui_op ;
            alui[0] = slli_op | srli_op | srai_op | lui_op;
            alui[1] = sw_op | lui_op;
        end
        smld : begin
            nxt_state = swld;
            iord = 1'b1;
        end
        swld : begin
            nxt_state = sif;
            wpc = 1'b1;
            call = jalr_op |jal_op;
            m_to_reg = lw_op ;
            pcsrc[0] = jal_op | (beq_op & z) |( bne_op & ~z);
            pcsrc[1] = jalr_op |jal_op;
            wr_reg =  add_op | sub_op | slt_op | xor_op | or_op | and_op | slli_op | srli_op | srai_op |jalr_op | addi_op | xori_op | ori_op | andi_op | lw_op | jal_op| lui_op;
        end
        smst : begin
            nxt_state = sif;
            iord = 1'b1;
            wpc = 1'b1;
            wr_mem =sw_op;
            pcsrc[0] = jal_op | (beq_op & z) |( bne_op & ~z);
            pcsrc[1] = jalr_op |jal_op;
        end
        default : begin
            nxt_state = sif;
        end
    endcase
end

always @(posedge clk or posedge rst) begin
    if(rst) begin
        state <=sif;
    end
    else begin
        state <= nxt_state;
    end
end

endmodule
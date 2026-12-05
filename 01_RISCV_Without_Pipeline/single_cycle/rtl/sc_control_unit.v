module sc_control_unit(opcode,fn_3,fn_7,z,bimm,call,m_to_reg,wr_mem,wr_reg, pcsrc ,alui,aluc);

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


always @(*)begin
    case(1'b1)
         add_op: begin
            pcsrc = 2'b00;
            aluc  = 4'bx000;
            bimm  = 1'b0;
            alui  = 2'bxx;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end
         sub_op: begin
            pcsrc = 2'b00;
            aluc  = 4'bx001;
            bimm  = 1'b0;
            alui  = 2'bxx;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end
         slt_op: begin
            pcsrc = 2'b00;
            aluc  = 4'bx010;
            bimm  = 1'b0;
            alui  = 2'bxx;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end
         xor_op: begin
            pcsrc = 2'b00;
            aluc  = 4'b1011;
            bimm  = 1'b0;
            alui  = 2'bxx;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end
         or_op: begin
            pcsrc = 2'b00;
            aluc  = 4'bx100;
            bimm  = 1'b0;
            alui  = 2'bxx;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end
         and_op: begin
            pcsrc = 2'b00;
            aluc  = 4'bx101;
            bimm  = 1'b0;
            alui  = 2'bxx;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end
         slli_op: begin
            pcsrc = 2'b00;
            aluc  = 4'b0011;
            bimm  = 1'b1;
            alui  = 2'b01;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end
         srli_op: begin
            pcsrc = 2'b00;
            aluc  = 4'b0111;
            bimm  = 1'b1;
            alui  = 2'b01;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end
         srai_op: begin
            pcsrc = 2'b00;
            aluc  = 4'b1111;
            bimm  = 1'b1;
            alui  = 2'b01;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end
         jalr_op: begin
            pcsrc = 2'b10;
            aluc  = 4'bxxxx;
            bimm  = 1'bx;
            alui  = 2'bxx;
            wr_reg = 1'b1;
            call = 1'b1;
            m_to_reg = 1'bx;
            wr_mem = 1'b0;
         end
         addi_op: begin
            pcsrc = 2'b00;
            aluc  = 4'bx000;
            bimm  = 1'b1;
            alui  = 2'b00;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end
         xori_op: begin
            pcsrc = 2'b00;
            aluc  = 4'b1011;
            bimm  = 1'b1;
            alui  = 2'b00;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end
         ori_op: begin
            pcsrc = 2'b00;
            aluc  = 4'bx100;
            bimm  = 1'b1;
            alui  = 2'b00;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end
         andi_op: begin
            pcsrc = 2'b00;
            aluc  = 4'bx101;
            bimm  = 1'b1;
            alui  = 2'b00;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end
         lw_op: begin
            pcsrc = 2'b00;
            aluc  = 4'bx000;
            bimm  = 1'b1;
            alui  = 2'b00;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b1;
            wr_mem = 1'b0;
         end
         sw_op: begin
            pcsrc = 2'b00;
            aluc  = 4'bx000;
            bimm  = 1'b1;
            alui  = 2'b10;
            wr_reg = 1'b0;
            call = 1'b0;
            m_to_reg = 1'bx;
            wr_mem = 1'b1;
         end
         beq_op: begin
            if(z == 0) begin
                pcsrc = 2'b00;
                aluc  = 4'bx001;
                bimm  = 1'b0;
                alui  = 2'bxx;
                wr_reg = 1'b0;
                call = 1'b0;
                m_to_reg = 1'bx;
                wr_mem = 1'b0;
            end
            if(z == 1) begin
                pcsrc = 2'b01;
                aluc  = 4'bx001;
                bimm  = 1'b0;
                alui  = 2'bxx;
                wr_reg = 1'b0;
                call = 1'b0;
                m_to_reg = 1'bx;
                wr_mem = 1'b0;
            end  
         end
         bne_op: begin
            if(z == 0) begin
                pcsrc = 2'b01;
                aluc  = 4'bx001;
                bimm  = 1'b0;
                alui  = 2'bxx;
                wr_reg = 1'b0;
                call = 1'b0;
                m_to_reg = 1'bx;
                wr_mem = 1'b0;
            end
            if(z == 1) begin
                pcsrc = 2'b00;
                aluc  = 4'bx001;
                bimm  = 1'b0;
                alui  = 2'bxx;
                wr_reg = 1'b0;
                call = 1'b0;
                m_to_reg = 1'bx;
                wr_mem = 1'b0;
            end
         end
         jal_op: begin
            pcsrc = 2'b11;
            aluc  = 4'bxxxx;
            bimm  = 1'bx;
            alui  = 2'bxx;
            wr_reg = 1'b1;
            call = 1'b1;
            m_to_reg = 1'bx;
            wr_mem = 1'b0;
         end
         lui_op: begin
            pcsrc = 2'b00;
            aluc  = 4'bx110;
            bimm  = 1'b1;
            alui  = 2'b11;
            wr_reg = 1'b1;
            call = 1'b0;
            m_to_reg = 1'b0;
            wr_mem = 1'b0;
         end




    endcase
end

endmodule
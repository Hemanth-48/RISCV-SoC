module alu(a,b,aluc,alu_out,z);

input [31:0] a,b;
input [3:0] aluc;
output reg z;
output reg [31:0] alu_out;

always @(*) begin
    alu_out=32'd0;
    casex (aluc)

        //r-type
        4'bx000: begin                  ////add, addi, lw, sw
            alu_out = a + b;
        end
        4'bx001: begin                 //// sub, beq, bne
            alu_out = a - b;
        end
        4'bx010: begin                 ////slt
            alu_out =($signed(a) < $signed(b)) ? 31'd1 : 32'd0 ;
        end
        4'b1011: begin               ////xor, xori
            alu_out = a ^ b;
        end
        4'bx100: begin             //// or, ori
            alu_out = a | b;
        end
        4'bx101: begin           ////and, andi
            alu_out = a & b;
        end
        //h-type
        4'b0011: begin          ////slli
            alu_out = a << b[4:0];
        end
        4'b0111: begin      //// srli
            alu_out = a >> b[4:0];
        end
        4'b1111: begin      ////srai
            alu_out = a >>> b[4:0];
        end
        4'bx110:begin     /////lui
            alu_out = b;
        end
         
    endcase
        z = (alu_out == 32'b0);
end
endmodule
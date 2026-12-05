module imme(instr,alui,imm);

input [31:0] instr;
input [1:0] alui;
output reg [31:0] imm;


always @(*)  begin
    case(alui)
         2'b00 : imm = {{21{instr[31]}},instr[30:20]};
         2'b01 : imm = {27'b0,instr[24:20]};
         2'b10 : imm = {{21{instr[31]}},instr[30:25],instr[11:7]};
         2'b11 : imm = {instr[31:12],12'b0};
    endcase
end
endmodule
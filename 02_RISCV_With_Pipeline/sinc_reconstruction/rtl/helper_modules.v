// Reconstructed from how pl_stage_id.v instantiates these (not given by the
// user as standalone files). alui encoding from pl_control_unit: 00=I-type,
// 01=shamt, 10=S-type, 11=U-type.
module imme(instr, alui, imm);
input  [31:0] instr;
input  [1:0]  alui;
output reg [31:0] imm;
always @(*) begin
    case (alui)
        2'b00: imm = {{20{instr[31]}}, instr[31:20]};
        2'b01: imm = {27'b0, instr[24:20]};
        2'b10: imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
        2'b11: imm = {instr[31:12], 12'b0};
        default: imm = 32'bx;
    endcase
end
endmodule

module bra_adr(pc, instr, bra);
input  [31:0] pc, instr;
output [31:0] bra;
wire [31:0] b_imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
assign bra = pc + b_imm;
endmodule

module jala_adr(pc, instr, jala);
input  [31:0] pc, instr;
output [31:0] jala;
wire [31:0] j_imm = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
assign jala = pc + j_imm;
endmodule

module jalra_adr(q_a, instr, jalra);
input  [31:0] q_a, instr;
output [31:0] jalra;
wire [31:0] i_imm = {{20{instr[31]}}, instr[31:20]};
assign jalra = (q_a + i_imm) & ~32'b1;
endmodule

module mux_2_to_1(a, b, s, op);
input  [31:0] a, b;
input  s;
output [31:0] op;
assign op = s ? a : b;
endmodule

module mux_4_to_1(a, b, c, d, s, op);
input  [31:0] a, b, c, d;
input  [1:0]  s;
output reg [31:0] op;
always @(*) begin
    case (s)
        2'b00: op = a;
        2'b01: op = b;
        2'b10: op = c;
        2'b11: op = d;
    endcase
end
endmodule

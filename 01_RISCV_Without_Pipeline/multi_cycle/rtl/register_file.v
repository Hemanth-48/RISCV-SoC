module register_file(clk,rst,wr_reg,rs1,rs2,rd,data_in,q_a,q_b);

input wr_reg , clk , rst ;      ///write enable in register file
input [31:0] data_in;
input [4:0] rs1,rs2,rd;
output [31:0] q_a,q_b;

reg [31:0] reg_file [0:31];


assign q_a  = (rs1==0) ? 0 :reg_file[rs1];
assign q_b  = (rs2==0) ? 0 :reg_file[rs2];


// assign q_a = (rs1==0) ? 0 : (wr_reg && rd==rs1) ? data_in : reg_file[rs1];
// assign q_b = (rs2==0) ? 0 : (wr_reg && rd==rs2) ? data_in : reg_file[rs2];

///bypass version if we use posedge these comment version is good

integer i;
always @(negedge clk or posedge rst)    
begin
    if(rst) begin
        for(i=0;i<32;i=i+1)
        begin
            reg_file[i]<=32'd0;
        end
    end
    else begin
        if(wr_reg  && (rd!==5'd0) )
            reg_file[rd]<=data_in;
    end
end

endmodule

module pl_stage_wb(wal,wm,w_m_to_reg,wres);

input [31:0] wal,wm;
input w_m_to_reg;
output [31:0] wres;

assign wres = w_m_to_reg ? wm :wal;

endmodule
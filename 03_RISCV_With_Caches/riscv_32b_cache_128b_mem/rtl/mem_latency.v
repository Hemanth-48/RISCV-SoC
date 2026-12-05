module mem_latency #(parameter LAT = 3)(input clk, input rst, input req, output ready);
reg [$clog2(LAT):0] cnt;
    assign ready = req && (cnt == LAT-1);
    always @(posedge clk or posedge rst) begin
        if (rst) cnt <= 0;
        else begin
            if (ready || !req) cnt <= 0;
            else cnt <= cnt + 1'b1;
        end
    end
endmodule

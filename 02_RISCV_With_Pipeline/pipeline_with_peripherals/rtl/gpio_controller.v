module gpio_controller(
    input clk, input rst, input wr_en, input [31:0] address, input [31:0] write_data, input [7:0] gpio_in_data,
    output reg [7:0] gpio_out, output reg [7:0] gpio_direction, output reg [31:0] read_data
);
    reg [7:0] gpio_in_meta;
    reg [7:0] gpio_in_sync;
    always @(posedge clk or posedge rst) begin
        if (rst) begin gpio_in_meta <= 8'd0; gpio_in_sync <= 8'd0; end
        else begin gpio_in_meta <= gpio_in_data; gpio_in_sync <= gpio_in_meta; end
    end
    always @(posedge clk or posedge rst) begin
        if (rst) begin gpio_out <= 8'd0; gpio_direction <= 8'd0; end
        else if (wr_en) begin
            case (address)
                32'h1000_0010: gpio_out       <= write_data[7:0];
                32'h1000_0014: gpio_direction <= write_data[7:0];
                default: ;
            endcase
        end
    end
    always @(*) begin
        case (address)
            32'h1000_0010: read_data = {24'd0, gpio_out};
            32'h1000_0014: read_data = {24'd0, gpio_direction};
            32'h1000_0018: read_data = {24'd0, gpio_in_sync};
            default:       read_data = 32'd0;
        endcase
    end
endmodule

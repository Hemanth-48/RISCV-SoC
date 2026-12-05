
module pipe_cpu_tb;

parameter NBYTES     = 10;
parameter MAX_EVENTS = 64;
parameter RAM_LAT    = 3;
parameter I_LAT      = 3;

reg clk = 0;
reg rst = 1;

wire [7:0] gout;
wire [7:0] gdir;
wire utx;

pipe_cpu #(.RAM_LAT(RAM_LAT), .I_LAT(I_LAT)) dut (
    .clk(clk),
    .rst(rst),
    .gpio_in_data(8'h00),
    .gpio_out(gout),
    .gpio_direction(gdir),
    .uart_tx_out(utx)
);

always #5 clk = ~clk;

localparam integer BIT        = 52080;
localparam integer TIMEOUT_NS = 50_000_000;

integer nb = 0;
integer k, i;
integer errors = 0;
integer frame_err = 0;
integer ntog = 0;
integer cycle_count = 0;

integer pc70_count = 0;
integer pc74_count = 0;
integer pc78_count = 0;

reg [7:0] rxb;
reg [7:0] got [0:MAX_EVENTS-1];

time t_byte [0:MAX_EVENTS-1];
time t_led [0:MAX_EVENTS-1];

reg [7:0] last_g = 0;

initial begin
    $dumpfile("pipe_cpu.vcd");
    $dumpvars(0, pipe_cpu_tb);
end

initial begin
    forever begin
        @(negedge utx);

        if (nb < MAX_EVENTS) begin
            t_byte[nb] = $time;

            #(BIT + BIT/2);

            for (k = 0; k < 8; k = k + 1) begin
                rxb[k] = utx;
                #BIT;
            end

            if (utx !== 1'b1) begin
                frame_err = frame_err + 1;
                $display("[FAIL] UART stop-bit error at %0t", $time);
            end

            got[nb] = rxb;

            $display("[UART] byte %0d = 0x%02h (%c) at %0t",
                     nb, rxb, rxb, t_byte[nb]);

            nb = nb + 1;
        end
    end
end

always @(posedge clk) begin
    if (rst) begin
        last_g <= gout;
    end
    else if (gout !== last_g) begin
        if (ntog < MAX_EVENTS) begin
            t_led[ntog] = $time;
            ntog = ntog + 1;
        end

        $display("[GPIO] gpio_out=0x%02h at %0t", gout, $time);
        last_g <= gout;
    end
end

always @(posedge clk) begin
    if (rst) begin
        cycle_count <= 0;
        pc70_count <= 0;
        pc74_count <= 0;
        pc78_count <= 0;
    end
    else begin
        cycle_count <= cycle_count + 1;

        if (dut.pc == 32'h00000070)
            pc70_count <= pc70_count + 1;

        if (dut.pc == 32'h00000074)
            pc74_count <= pc74_count + 1;

        if (dut.pc == 32'h00000078)
            pc78_count <= pc78_count + 1;

        if ((cycle_count % 20000) == 0) begin
            $display(
                "[DEBUG] time=%0t cycle=%0d PC=%h INST=%h TX=%b GPIO=%h",
                $time, cycle_count, dut.pc, dut.inst, utx, gout
            );

            $display(
                "[LOOP COUNTS] PC70=%0d PC74=%0d PC78=%0d",
                pc70_count, pc74_count, pc78_count
            );
        end
    end
end

initial begin
    repeat (4) @(posedge clk);
    #1 rst = 0;

    $display("[INFO] Reset released at %0t (RAM_LAT=%0d I_LAT=%0d)", $time, RAM_LAT, I_LAT);

    wait (nb >= NBYTES);

    #(BIT * 2);

    $display("");
    $display("========================================");
    $display("       PIPE CPU DEMO TEST REPORT");
    $display("========================================");

    $display("GPIO direction = 0x%02h", gdir);

    $write("UART output (%0d bytes): ", nb);
    for (i = 0; i < NBYTES; i = i + 1)
        $write("%c", got[i]);
    $write("\n");

    for (i = 0; i < NBYTES; i = i + 1) begin
        if (got[i] !== (8'h41 + (i % 8))) begin
            errors = errors + 1;
            $display(
                "[FAIL] byte %0d got=0x%02h expected=0x%02h",
                i, got[i], (8'h41 + (i % 8))
            );
        end
    end

    if (frame_err != 0) begin
        errors = errors + 1;
        $display("[FAIL] UART frame errors=%0d", frame_err);
    end

    $display("GPIO transitions = %0d", ntog);

    $display(
        "[FINAL LOOP COUNTS] PC70=%0d PC74=%0d PC78=%0d",
        pc70_count, pc74_count, pc78_count
    );

    if (dut.u_mem.u_dcache.acc_cnt > 0) begin
        $display(
            "D-cache accesses=%0d hits=%0d hit rate=%0d%%",
            dut.u_mem.u_dcache.acc_cnt,
            dut.u_mem.u_dcache.hit_cnt,
            dut.u_mem.u_dcache.hit_cnt * 100 /
            dut.u_mem.u_dcache.acc_cnt
        );
    end
    else begin
        $display("D-cache: no accesses recorded");
    end

    if (dut.i_acc_cnt > 0) begin
        $display(
            "I-cache accesses=%0d hits=%0d hit rate=%0d%%",
            dut.i_acc_cnt,
            dut.i_hit_cnt,
            dut.i_hit_cnt * 100 / dut.i_acc_cnt
        );
    end
    else begin
        $display("I-cache: no accesses recorded");
    end

    if (nb >= 2)
        $display("UART spacing = %0d cycles",
                 (t_byte[1] - t_byte[0]) / 10);

    if (errors == 0)
        $display("DEMO CHECK PASSED");
    else
        $display("DEMO CHECK FAILED: %0d error(s)", errors);

    $display("========================================");
    $finish;
end

initial begin
    #TIMEOUT_NS;

    $display("");
    $display("========================================");
    $display("[TIMEOUT] Simulation time = %0t", $time);
    $display("UART bytes received = %0d / %0d", nb, NBYTES);
    $display("GPIO transitions = %0d", ntog);
    $display("PC = %h INST = %h TX = %b", dut.pc, dut.inst, utx);

    $display(
        "[FINAL LOOP COUNTS] PC70=%0d PC74=%0d PC78=%0d",
        pc70_count, pc74_count, pc78_count
    );

    $display("========================================");
    $finish;
end

endmodule
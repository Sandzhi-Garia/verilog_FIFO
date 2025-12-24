//Made by Sandzhi-Garia Ochirov
`timescale 1ns/1ns

module fifo_TB #(
    parameter DATA_WIDTH = 8, 
    parameter DEPTH = 8
);
    reg clk, rst, wr_en, rd_en;
    reg [DATA_WIDTH-1:0] data_in;
    wire [DATA_WIDTH-1:0] data_out;
    wire empty, full;

fifo #(// Instantiate the FIFO module and connect testbench signals
    .DATA_WIDTH(DATA_WIDTH),
    .DEPTH(DEPTH)
) dut(  //Device Under Test
    .clk(clk),
    .rst(rst),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .data_in(data_in),
    .data_out(data_out),
    .empty(empty),
    .full(full)
);

always #5 clk = ~clk; //clock step of 5ns

always @(posedge clk) begin  // Assertions (error handling)
    if (wr_en && full)
        $fatal(1, "WRITE when FIFO FULL"); // cannot write when full

    if (rd_en && empty && !wr_en)
        $fatal(1, "READ when FIFO EMPTY"); // cannot read when empty
end

initial begin
    $dumpfile("fifo.vcd");
    $dumpvars(0, fifo_TB);
    clk = 0;
    rst = 1; //reset
    wr_en = 0;
    rd_en = 0;
    data_in = 0;

    #20;
    rst = 0;

    repeat(8) begin @(negedge clk);// WRITE
        wr_en = 1;
        data_in = data_in + 8'h11;
        @(negedge clk);
        wr_en = 0;
    end

    repeat(8) begin @(negedge clk);// READ
        if (!empty)
            rd_en = 1;//if not empty READ enabled
        else
            rd_en = 0;
        @(negedge clk);
        rd_en = 0;// READ disable
    end

    @(posedge clk); // Simultaneous READ & WRITE
    wr_en = 1;
    rd_en = 1;
    data_in = 8'h11; //Although the last value written to the FIFO is 8'h88, data_in is
// reassigned to 8'h11 during the simultaneous read/write case. Since wr_en
// is deasserted afterward, data_in remains at 8'h11 and is ignored by the FIFO.

    @(posedge clk);
    wr_en = 0;
    rd_en = 0;

    #20;
    $finish;

end

endmodule
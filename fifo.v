// FIFO made by Sandzhi-Garia Ochirov
module fifo #(parameter DATA_WIDTH = 8, DEPTH = 8, ADDR_WIDTH = $clog2(DEPTH)) 
(
    input wire clk, rst,// clock, reset
    input wire wr_en, rd_en, // write enable, read enable
    input wire [DATA_WIDTH -1 :0] data_in, //inputs
    output reg [DATA_WIDTH -1 : 0] data_out, //outputs
    output wire full, empty //conditions of the queue
);

reg [DATA_WIDTH-1:0] mem [0:DEPTH-1]; //memory of FIFO

reg [ADDR_WIDTH:0] rd_ptr, wr_ptr; //pointers

assign empty = (wr_ptr == rd_ptr); // EMPTY CONDITION: pointers are equal

assign full = (wr_ptr[ADDR_WIDTH] != rd_ptr[ADDR_WIDTH] && //FULL CONDITION: MSBs are different
            wr_ptr[ADDR_WIDTH-1:0] == rd_ptr[ADDR_WIDTH-1:0]);// and the rest bits are the same

always @(posedge clk) begin
    if (rst) begin //reset pointers and outputs, FIFO is empty
        wr_ptr <= 0;
        rd_ptr <= 0;
        data_out <= 0;
    end else begin
    if (wr_en && !full) begin //WRITE to FIFO
        mem[wr_ptr[ADDR_WIDTH-1:0]] <= data_in; //write to the memory cell selected by the write pointer
        wr_ptr <=  wr_ptr + 1; // adding 1 to wrap around (from 7 to 0), MSB incremented
    end

    if (rd_en && !empty) begin //READ from FIFO
        data_out <= mem[rd_ptr[ADDR_WIDTH-1:0]];//read data from the memory cell selected by the read pointer
        rd_ptr <= rd_ptr + 1;// adding 1 to wrap around (from 7 to 0), MSB incremented
    end

    end 
end

endmodule
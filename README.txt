8-bit FIFO (Queue) implemented on Verilog & Icarus in VS Code.

The FIFO supports basic write and read operations, along with status flags
indicating whether the queue is empty or full. A synchronous testbench is
included to verify correct behavior under normal operating conditions.

It is recommended to look at the schematic to understand the signals and data flow.


Inputs:
- clk      : System clock
- rst      : Reset signal (resets pointers and output)
- wr_en    : Write enable
- rd_en    : Read enable
- data_in  : Input data written into the FIFO

Outputs:
- data_out : Output data read from the FIFO
- empty    : Asserted when FIFO is empty
- full     : Asserted when FIFO is full

Internal:
- mem[]    : Memory array used to store FIFO data
- wr_ptr   : Write pointer indicating the next write location
- rd_ptr   : Read pointer indicating the next read location


After reset, both pointers are set to 0, indicating an empty FIFO.
A WRITE operation stores data_in at the location pointed to by wr_ptr and then increments the write pointer.
A READ operation outputs data from the location pointed to by rd_ptr and then increments the read pointer.
WRITE operations are ignored when the FIFO is full.
READ operations are ignored when the FIFO is empty.
Simultaneous READ and WRITE are supported and do not change FIFO depth.

Empty condition:
empty = 1 when wr_ptr == rd_ptr

Full condition:
full = 1 when the MSBs of the pointers different and the lower address bits are equal


TESTBENCH
The testbench performs the following steps:
1. Initializes all signals and applies reset.
2. Generates a clock with a 10 ns period.
3. Writes 8 values into the FIFO (h'11 increments).
4. Reads all values from the FIFO while checking correct order.
5. Tests simultaneous read and write behavior.
6. Uses assertions to detect illegal operations:
   - WRITE when full
   - READ when empty
7. Generates a waveform file (fifo.vcd) for visualization in GTKWave.


SIMULATION
To compile and run using Icarus Verilog:

    iverilog -g2012 fifo.v fifo_TB.v -o fifo.vvp
    vvp fifo.vvp

View waveforms using GTKWave:

    gtkwave fifo.vcd


ADDITIONAL NOTES
- This FIFO uses pointer MSB comparison for full detection.
- Parameters DATA_WIDTH and DEPTH can be adjusted for scalability.
- The project is intended for learning and verification practice only.
- The input signal data_in may retain its last assigned value after the final
operation. This is expected behavior, as data_in is only sampled by the FIFO
when wr_en is asserted.
- Icarus and GTKWave need to be installed prior to running the files.

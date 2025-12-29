`timescale 1ns / 1ps

module tb_top_pynq();

    reg clk;
    reg reset;
    wire [3:0] led;

    // instantiate design under test
    top_pynq dut (
        .clk(clk),
        .reset(reset),
        .led(led)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;

        #50 reset = 0;

        #2000 $stop;
    end

endmodule

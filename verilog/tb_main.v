`timescale 1ns/1ps
module tb_main();
    reg clk, reset;
    main uut (.clk(clk), .reset(reset));
    initial begin
	$readmemh("output.hex", uut.instr_mem);
        clk = 0; reset = 1; #20 reset = 0;
        #5000 $stop;
    end
    always #5 clk = ~clk;
endmodule

`timescale 1ns / 1ps

module top_tb;
logic clk=0;
logic rst=1;
logic Green_m, Red_m, Yellow_m, Green_s, Red_s, Yellow_s;
top dut(.*);
always#5 clk=~clk;
initial begin 
#20;
rst=0;
#800;
$finish;
end
endmodule

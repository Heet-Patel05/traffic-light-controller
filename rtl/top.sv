module top(
input logic clk,rst,
output logic Green_m,Red_m,Yellow_m,
output logic Green_s,Red_s,Yellow_s
);
logic [3:0]count;
logic done,clear;

counter dut1(.clk(clk),.rst(rst),.clear(clear),.out(count));
fsm dut2 (.clk(clk), .rst(rst), .done(done),
           .Green_m(Green_m), .Red_m(Red_m), .Yellow_m(Yellow_m),
           .Green_s(Green_s), .Red_s(Red_s), .Yellow_s(Yellow_s),
           .clear(clear));

assign done=(Green_m||Green_s)?count==9:count==1;
endmodule

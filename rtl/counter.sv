module counter(
input logic clk,rst,clear,
output logic [3:0] out
    );
    
    always@(posedge clk)begin 
    if(rst || clear)
    out<=0;
    else
    out<=out+1;
    end
endmodule

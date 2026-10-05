module fsm(
output logic Green_m,Red_m,Yellow_m,Green_s,Red_s,Yellow_s,clear,
input logic clk,rst,done
    );
    parameter s0=2'b00;
    parameter s1=2'b10;
    parameter s2=2'b01;
    parameter s3=2'b11;
    logic [1:0]cs,ns;
    always@(posedge clk)begin 
    if(rst)
    cs<=s0;
    else cs<=ns;
    end
    
    always@(*)begin 
    ns=cs;
    if(done)
    if(cs==s0)
    ns=s1;
    else if(cs==s1)
    ns=s2;
    else if(cs==s2)
    ns=s3;
    else if(cs==s3)
    ns=s0;
    else
    ns=s0;
    end
    
   always@(*)begin 
   Green_m=0;
   Red_m=0;
   Yellow_m=0;
   Green_s=0;
   Red_s=0;
   Yellow_s=0;
   
   if(cs==s0)begin 
   Green_m=1;Red_s=1;
   end
   else if (cs==s1)begin
   Yellow_m=1;Red_s=1; end
   
   else if (cs==s2)begin
   Red_m=1;Green_s=1;end
  
   else if (cs==s3)begin
   Yellow_s=1;Red_m=1; end
   
   else begin 
   Red_m=1;Red_s=1;
   end
   end
   assign clear=done;
    endmodule

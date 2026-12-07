module PC_Module(clk,rst,trap_taken,is_mret,mtvec,PC,PC_next,mepc);
input clk;
input rst;
input [31:0] PC_next;
// inputs for interrupt
input trap_taken;//high when interrupt is taken
input is_mret;// hign when returning from an interrupt
input [31:0]mtvec;
input [31:0]mepc;

output [31:0] PC;
reg [31:0] PC;

always @(posedge clk)
begin
if(rst==1'b1)
PC <= 32'b0;

else if(trap_taken == 1'b1)
PC <= mtvec;

else if(is_mret == 1'b1)
PC <= mepc;

else
PC <= PC_next;
end

endmodule

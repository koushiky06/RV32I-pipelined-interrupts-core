module writeback_cycle(clk, rst, ResultSrcW, PCPlus4W, ALU_ResultW, ReadDataW, ResultW,CSRReadDataW);

input clk, rst; 
input [1:0]ResultSrcW;
input [31:0] PCPlus4W, ALU_ResultW, ReadDataW;
input [31:0]CSRReadDataW;
output [31:0] ResultW;

assign ResultW = (ResultSrcW == 2'b00) ? ALU_ResultW :
                     (ResultSrcW == 2'b01) ? ReadDataW :
                     (ResultSrcW == 2'b10) ? CSRReadDataW :
                     (ResultSrcW == 2'b11) ? PCPlus4W : 32'h00000000;
endmodule
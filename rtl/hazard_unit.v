module Hazard_Unit(rst, RegWriteM, RegWriteW, RD_M, RD_W, Rs1_E, Rs2_E,trap_taken,is_mret, ForwardAE, ForwardBE,FlushD,FlushE,FlushM);

    // Declaration of I/Os
    input rst, RegWriteM, RegWriteW;
    input [4:0] RD_M, RD_W, Rs1_E, Rs2_E;
    //new inputs for interrupts
    input trap_taken;
    input is_mret;
    //new output for interrupts
    output FlushE;// Flushes ID/EX pipeline register
    output FlushD;// Flushes IF/ID pipeline register
    output FlushM;// Flushes EX/MEM pipeline register
    output [1:0] ForwardAE, ForwardBE;
    
   assign ForwardAE = (rst == 1'b1) ? 2'b00 : 
                   ((RegWriteM == 1'b1) & (RD_M != 5'h00) & (RD_M == Rs1_E)) ? 2'b10 :
                   ((RegWriteW == 1'b1) & (RD_W != 5'h00) & (RD_W == Rs1_E) & ~(RegWriteM & (RD_M != 5'h00) & (RD_M == Rs1_E))) ? 2'b01 : 2'b00;

   assign ForwardBE = (rst == 1'b1) ? 2'b00 : 
                   ((RegWriteM == 1'b1) & (RD_M != 5'h00) & (RD_M == Rs2_E)) ? 2'b10 :
                   ((RegWriteW == 1'b1) & (RD_W != 5'h00) & (RD_W == Rs2_E) & ~(RegWriteM & (RD_M != 5'h00) & (RD_M == Rs2_E))) ? 2'b01 : 2'b00;
   wire squash_pipeline = trap_taken | is_mret;
   
   assign FlushD = squash_pipeline;
   assign FlushE = squash_pipeline;
   assign FlushM = squash_pipeline;
endmodule
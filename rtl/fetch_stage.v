module Fetch_Cycle(clk,rst,FlushD,trap_taken,is_mret,mtvec,mepc,PCSrcE, PCTargetE, InstrD, PCD, PCPlus4D);

input clk,rst;
input PCSrcE;
input [31:0] PCTargetE;
//new input for interrupts
input trap_taken;
input is_mret;
input [31:0]mtvec;
input [31:0]mepc;
input FlushD;

output [31:0] InstrD;
output [31:0] PCD, PCPlus4D;

wire [31:0] PC_F, PCF, PCPlus4F;
wire [31:0] InstrF;

reg [31:0] InstrF_reg;
reg [31:0] PCF_reg, PCPlus4F_reg;

 Mux PC_MUX (.a(PCPlus4F),
                .b(PCTargetE),
                .s(PCSrcE),
                .c(PC_F)
                );

    // Declare PC Counter
    PC_Module Program_Counter (
                .clk(clk),
                .rst(rst),
                .PC(PCF),
                .PC_next(PC_F),
                .trap_taken(trap_taken),
                .is_mret(is_mret),
                .mepc(mepc),
                .mtvec(mtvec)
                );

    // Declare Instruction Memory
    instr_mem instruction_mem(
                .rst(rst),
                .A(PCF),
                .RD(InstrF)
                );

    // Declare PC adder
    PC_Adder PC_adder (
                .a(PCF),
                .b(32'h00000004),
                .c(PCPlus4F)
                );

    // Fetch Cycle Register Logic
    always @(posedge clk or posedge rst) begin
    if (rst) begin
        InstrF_reg   <= 32'h00000000;
        PCF_reg      <= 32'h00000000;
        PCPlus4F_reg <= 32'h00000000;
    end
    else if(FlushD) begin
        InstrF_reg   <= 32'h00000000;//insert NOP
        PCF_reg      <= 32'h00000000;//clearing the pc
        PCPlus4F_reg <= 32'h00000000;
    end
    else begin
        InstrF_reg   <= InstrF;
        PCF_reg      <= PCF;
        PCPlus4F_reg <= PCPlus4F;
    end
end


    // Assigning Registers Value to the Output port
    assign  InstrD = (rst == 1'b1) ? 32'h00000000 : InstrF_reg;
    assign  PCD = (rst == 1'b1) ? 32'h00000000 : PCF_reg;
    assign  PCPlus4D = (rst == 1'b1) ? 32'h00000000 : PCPlus4F_reg;


endmodule

  
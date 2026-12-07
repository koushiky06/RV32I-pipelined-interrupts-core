module control_unit_top(Opcode,RegWrite,ImmSrc,ALUSrc,MemWrite,ResultSrc,Branch,funct3,funct7,funct12,ALUControl,is_mret,CSR_WE);

input [6:0]Opcode;
input [2:0] funct3;
input [6:0] funct7;
input [11:0] funct12;
output RegWrite,ALUSrc,MemWrite,Branch;
output [1:0]ResultSrc;
output [1:0] ImmSrc;
output [2:0] ALUControl;
//new ouputs for interrupts
output is_mret;
output CSR_WE;
wire [1:0] ALUOp;

   Main_Decoder Main_Decoder(
                .Opcode(Opcode),
                .funct3(funct3),
                .funct12(funct12),
                .RegWrite(RegWrite),
                .ImmSrc(ImmSrc),
                .MemWrite(MemWrite),
                .ResultSrc(ResultSrc),
                .Branch(Branch),
                .ALUSrc(ALUSrc),
                .ALUOp(ALUOp),
                .is_mret(is_mret),
                .CSR_WE(CSR_WE)
    );

    ALU_Decoder ALU_Decoder(
                            .ALUOp(ALUOp),
                            .funct3(funct3),
                            .funct7(funct7),
                            .op(Opcode),
                            .ALUControl(ALUControl)
    );
endmodule

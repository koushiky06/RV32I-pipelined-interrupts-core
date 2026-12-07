module Main_Decoder(Opcode,funct3,funct12,RegWrite,ImmSrc,ALUSrc,MemWrite,ResultSrc,Branch,ALUOp,is_mret,CSR_WE);

input [6:0]Opcode;
input [2:0] funct3;
input [11:0] funct12;
output [1:0]ResultSrc;
output RegWrite,MemWrite,Branch,ALUSrc;
output [1:0] ImmSrc;
output [1:0]ALUOp;
//new outputs for interrupts
output is_mret;//tells the hazard unit/pc mux to return from trap
output CSR_WE; //tells the csr unit to write data

wire is_system= (Opcode == 7'b1110011);
assign is_mret= is_system & (funct3 == 3'h000) & (funct12 == 12'h302);
assign CSR_WE= is_system & (funct3 != 3'h000);

assign RegWrite = (Opcode == 7'b0000011 | Opcode == 7'b0110011 | Opcode == 7'b0010011 | CSR_WE ) ? 1'b1 :1'b0 ;
assign ImmSrc = (Opcode == 7'b0100011) ? 2'b01 : (Opcode == 7'b1100011) ? 2'b10 : 2'b00 ;
assign ALUSrc = (Opcode == 7'b0000011 | Opcode == 7'b0100011 | Opcode == 7'b0010011) ? 1'b1 : 1'b0 ;
assign MemWrite = (Opcode == 7'b0100011) ? 1'b1 : 1'b0 ;
assign ResultSrc = (Opcode == 7'b0000011) ? 2'b01 : (CSR_WE) ? 2'b10 : 2'b00 ;
assign Branch = (Opcode == 7'b1100011) ? 1'b1 : 1'b0 ;
assign ALUOp = (Opcode == 7'b0110011) ? 2'b10 : (Opcode == 7'b1100011) ? 2'b01 : 2'b00 ;

endmodule
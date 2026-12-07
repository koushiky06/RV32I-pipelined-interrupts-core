module ALU(
input [31:0] A,
input [31:0] B,
input [2:0] ALUcontrol,

output reg [31:0] result,
output reg zero
);
always@(*)
begin
case(ALUcontrol)
3'b000: result=A+B;                           //ADD
3'b001: result = A - B;                       // SUB
3'b010: result = A & B;                       // AND
3'b011: result = A | B;                       // OR
3'b100: result = A ^ B;                       // XOR
3'b101: result = (A < B) ? 32'b1 : 32'b0;    // SLT
3'b110: result = A << B[4:0];                // SLL
3'b111: result = A >> B[4:0];                // SRL

default:result=32'b0;
endcase

zero = (result == 32'b0);
end

endmodule
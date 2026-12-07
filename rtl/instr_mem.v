module instr_mem(
    input rst,
    input [31:0] A,
    output [31:0] RD
);

    // 256 words of 32-bit instructions (addresses 0 to 31)
    reg [31:0] mem [0:255];

    initial begin
        $readmemh("memfile.hex", mem);
    end

    assign RD = (rst) ? 32'h00000000 : mem[A[9:2]];

endmodule
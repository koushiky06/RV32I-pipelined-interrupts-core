module memory_cycle(
    clk, rst, RegWriteM, MemWriteM, ResultSrcM, RD_M, PCPlus4M, WriteDataM, 
    ALU_ResultM, RegWriteW, ResultSrcW, RD_W, PCPlus4W, ALU_ResultW, ReadDataW,
    
    // --- NEW INPUTS/OUTPUTS FOR INTERRUPTS ---
    is_mretM,      // From EX Stage
    CSR_WEM,       // From EX Stage (Used if you implement CSR software writes)
    PCM,           // From EX Stage: The PC of the current instruction
    ext_intr,      // External interrupt pin (e.g., from a button or device)
    timer_intr,    // Timer interrupt pin
    
    trap_taken,    // To Fetch and Hazard Units: Tells them to flush & jump
    mtvec,         // To Fetch Unit: Address of the interrupt handler
    mepc,          // To Fetch Unit: Return address for mret
    CSRReadDataW,
    csr_addr_M   // To WB Stage: Data read from CSR to write to registers
);
    
    // Declaration of I/Os
    input clk, rst, RegWriteM, MemWriteM;
    input [1:0] ResultSrcM; // CHANGED: Expanded to 2 bits
    input [4:0] RD_M; 
    input [31:0] PCPlus4M, WriteDataM, ALU_ResultM;
    input [11:0] csr_addr_M;
    
    // NEW Interrupt Inputs
    input is_mretM, CSR_WEM;
    input [31:0] PCM;
    input ext_intr, timer_intr;

    output RegWriteW;
    output [1:0] ResultSrcW; // CHANGED: Expanded to 2 bits
    output [4:0] RD_W;
    output [31:0] PCPlus4W, ALU_ResultW, ReadDataW;
    
    // NEW Interrupt Outputs
    output trap_taken;
    output [31:0] mtvec, mepc;
    output [31:0] CSRReadDataW;

    // Declaration of Interim Wires
    wire [31:0] ReadDataM;
    wire [31:0] CSRReadDataM;
    wire trap_taken_internal;

    // Declaration of Interim Registers (MEM/WB Pipeline Register)
    reg RegWriteM_r;
    reg [1:0] ResultSrcM_r; // CHANGED: Expanded to 2 bits
    reg [4:0] RD_M_r;
    reg [31:0] PCPlus4M_r, ALU_ResultM_r, ReadDataM_r;
    reg [31:0] CSRReadDataM_r; // NEW: Pipeline register for CSR data

    // Data Memory Instantiation
    Data_mem dmem (
        .clk(clk),
        .WE(MemWriteM),
        .WD(WriteDataM),
        .A(ALU_ResultM),
        .RD(ReadDataM)
    );

    // CSR Unit Instantiation (NEW)
    csr csr_inst (
        .clk(clk),
        .rst(rst),
        .ext_intr(ext_intr),
        .timer_intr(timer_intr),
        .commit_trap(trap_taken_internal), 
        .trap_pc(PCM),              // Save the PC of the instruction being interrupted
        .trap_cause(32'h8000000B),  // Example: Machine External Interrupt code
        .is_mret(is_mretM),
        .csr_we(CSR_WEM),
        .csr_addr(csr_addr_M),
        .csr_wdata(ALU_ResultM),
        .mtvec(mtvec),
        .mepc(mepc),
        .trap_taken(trap_taken_internal)
    );
    
    assign trap_taken = trap_taken_internal;
    
    // If you expand your CSR unit to support software reads (csrrw), 
    // hook its output to CSRReadDataM. For now, we tie it to 0.
    assign CSRReadDataM = 32'h00000000; 

    // Memory Stage Register Logic (MEM/WB Pipeline Register)
    always @(posedge clk or posedge rst) begin
        if (rst == 1'b1) begin
            RegWriteM_r <= 1'b0; 
            ResultSrcM_r <= 2'b00; // Updated to 2 bits
            RD_M_r <= 5'h00;
            PCPlus4M_r <= 32'h00000000; 
            ALU_ResultM_r <= 32'h00000000; 
            ReadDataM_r <= 32'h00000000;
            CSRReadDataM_r <= 32'h00000000; // NEW
        end
        else begin
            RegWriteM_r <= RegWriteM; 
            ResultSrcM_r <= ResultSrcM;
            RD_M_r <= RD_M;
            PCPlus4M_r <= PCPlus4M; 
            ALU_ResultM_r <= ALU_ResultM; 
            ReadDataM_r <= ReadDataM;
            CSRReadDataM_r <= CSRReadDataM; // NEW
        end
    end 

    // Declaration of output assignments
    assign RegWriteW = RegWriteM_r;
    assign ResultSrcW = ResultSrcM_r;
    assign RD_W = RD_M_r;
    assign PCPlus4W = PCPlus4M_r;
    assign ALU_ResultW = ALU_ResultM_r;
    assign ReadDataW = ReadDataM_r;
    
    assign CSRReadDataW = CSRReadDataM_r; // NEW

endmodule
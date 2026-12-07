module pipeline_top(
    input clk, 
    input rst,
    // --- NEW INPUTS FOR INTERRUPTS ---
    input ext_intr,
    input timer_intr
);

    // Declaration of Interim Wires
    wire PCSrcE, RegWriteW, RegWriteE, ALUSrcE, MemWriteE, BranchE, RegWriteM, MemWriteM;
    
    // CHANGED: ResultSrc wires expanded to 2 bits
    wire [1:0] ResultSrcE, ResultSrcM, ResultSrcW; 

    wire [2:0] ALUControlE;
    wire [4:0] RD_E, RD_M, RDW;
    wire [31:0] PCTargetE, InstrD, PCD, PCPlus4D, ResultW, RD1_E, RD2_E, Imm_Ext_E, PCE, PCPlus4E, PCPlus4M, WriteDataM, ALU_ResultM;
    wire [31:0] PCPlus4W, ALU_ResultW, ReadDataW;
    wire [4:0] RS1_E, RS2_E;
    wire [1:0] ForwardBE, ForwardAE;
    
    // --- NEW INTERIM WIRES FOR INTERRUPTS ---
    wire trap_taken;
    wire [31:0] mtvec, mepc;
    wire is_mretE, CSR_WEE;
    wire is_mretM, CSR_WEM;
    wire [31:0] PCM;
    wire [31:0] CSRReadDataW;
    wire FlushD, FlushE, FlushM;
    
    wire [11:0] csr_addr_E, csr_addr_M;

    // Module Initiation
    // Fetch Stage
    Fetch_Cycle Fetch (
        .clk(clk), 
        .rst(rst), 
        .PCSrcE(PCSrcE), 
        .PCTargetE(PCTargetE), 
        .InstrD(InstrD), 
        .PCD(PCD), 
        .PCPlus4D(PCPlus4D),
        
        // NEW INTERRUPT CONNECTIONS
        .trap_taken(trap_taken),
        .is_mret(is_mretM),      // Use the MEM stage mret for precise timing
        .mtvec(mtvec),
        .mepc(mepc),
        .FlushD(FlushD)
    );

    // Decode Stage
    decode_cycle Decode (
        .clk(clk), 
        .rst(rst), 
        .InstrD(InstrD), 
        .PCD(PCD), 
        .PCPlus4D(PCPlus4D), 
        .RegWriteW(RegWriteW), 
        .RDW(RDW), 
        .ResultW(ResultW), 
        .RegWriteE(RegWriteE), 
        .ALUSrcE(ALUSrcE), 
        .MemWriteE(MemWriteE), 
        .ResultSrcE(ResultSrcE),
        .BranchE(BranchE),  
        .ALUControlE(ALUControlE), 
        .RD1_E(RD1_E), 
        .RD2_E(RD2_E), 
        .Imm_Ext_E(Imm_Ext_E), 
        .RD_E(RD_E), 
        .PCE(PCE), 
        .PCPlus4E(PCPlus4E),
        .RS1_E(RS1_E),
        .RS2_E(RS2_E),
        
        // NEW INTERRUPT CONNECTIONS
        .FlushE(FlushE),
        .is_mretE(is_mretE),
        .CSR_WEE(CSR_WEE),
        .csr_addr_E(csr_addr_E)
    );

    // Execute Stage
    execute_cycle Execute (
        .clk(clk), 
        .rst(rst), 
        .RegWriteE(RegWriteE), 
        .ALUSrcE(ALUSrcE), 
        .MemWriteE(MemWriteE), 
        .ResultSrcE(ResultSrcE), 
        .BranchE(BranchE), 
        .ALUControlE(ALUControlE), 
        .RD1_E(RD1_E), 
        .RD2_E(RD2_E), 
        .Imm_Ext_E(Imm_Ext_E), 
        .RD_E(RD_E), 
        .PCE(PCE), 
        .PCPlus4E(PCPlus4E), 
        .PCSrcE(PCSrcE), 
        .PCTargetE(PCTargetE), 
        .RegWriteM(RegWriteM), 
        .MemWriteM(MemWriteM), 
        .ResultSrcM(ResultSrcM), 
        .RD_M(RD_M), 
        .PCPlus4M(PCPlus4M), 
        .WriteDataM(WriteDataM), 
        .ALU_ResultM(ALU_ResultM),
        .ResultW(ResultW),
        .ForwardA_E(ForwardAE),
        .ForwardB_E(ForwardBE),
        
        // NEW INTERRUPT CONNECTIONS
        .FlushM(FlushM),
        .is_mretE(is_mretE),
        .CSR_WEE(CSR_WEE),
        .is_mretM(is_mretM),
        .CSR_WEM(CSR_WEM),
        .PCM(PCM),
        .csr_addr_E(csr_addr_E),
        .csr_addr_M(csr_addr_M)
    );
    
    // Memory Stage
    memory_cycle Memory (
        .clk(clk), 
        .rst(rst), 
        .RegWriteM(RegWriteM), 
        .MemWriteM(MemWriteM), 
        .ResultSrcM(ResultSrcM), 
        .RD_M(RD_M), 
        .PCPlus4M(PCPlus4M), 
        .WriteDataM(WriteDataM), 
        .ALU_ResultM(ALU_ResultM), 
        .RegWriteW(RegWriteW), 
        .ResultSrcW(ResultSrcW), 
        .RD_W(RDW), 
        .PCPlus4W(PCPlus4W), 
        .ALU_ResultW(ALU_ResultW), 
        .ReadDataW(ReadDataW),
        
        // NEW INTERRUPT CONNECTIONS
        .is_mretM(is_mretM),
        .CSR_WEM(CSR_WEM),
        .PCM(PCM),
        .ext_intr(ext_intr),
        .timer_intr(timer_intr),
        .trap_taken(trap_taken),
        .mtvec(mtvec),
        .mepc(mepc),
        .CSRReadDataW(CSRReadDataW),
        .csr_addr_M(csr_addr_M)
    );

    // Write Back Stage
    writeback_cycle WriteBack (
        .clk(clk), 
        .rst(rst), 
        .ResultSrcW(ResultSrcW), 
        .PCPlus4W(PCPlus4W), 
        .ALU_ResultW(ALU_ResultW), 
        .ReadDataW(ReadDataW), 
        .ResultW(ResultW),
        
        // NEW INTERRUPT CONNECTIONS
        .CSRReadDataW(CSRReadDataW)
    );

    // Hazard Unit
    Hazard_Unit Forwarding_block (
        .rst(rst), 
        .RegWriteM(RegWriteM), 
        .RegWriteW(RegWriteW), 
        .RD_M(RD_M), 
        .RD_W(RDW), 
        .Rs1_E(RS1_E), 
        .Rs2_E(RS2_E), 
        .ForwardAE(ForwardAE), 
        .ForwardBE(ForwardBE),
        
        // NEW INTERRUPT CONNECTIONS
        .trap_taken(trap_taken),
        .is_mret(is_mretM),      // Flushes the pipeline when returning from trap
        .FlushD(FlushD),
        .FlushE(FlushE),
        .FlushM(FlushM)
    );

endmodule
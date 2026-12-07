module csr (
    input clk,
    input rst,
    
    // --- Hardware Interrupt Lines ---
    input ext_intr,         // External interrupt from PLIC or outside world
    input timer_intr,       // Timer interrupt from CLINT
    
    // --- Interface with Processor Datapath (Memory Stage) ---
    input commit_trap,      // High when the CPU acknowledges and takes the trap
    input is_mret,          // High when the CPU is returning from a trap
    input [31:0] trap_pc,   // PC of the instruction being interrupted (from PCM)
    input [31:0] trap_cause,// Hardware-supplied trap cause (e.g., Timer vs External)
    
    // --- Software Read/Write Interface ---
    input csr_we,           // High if the current instruction is writing to a CSR
    input [11:0] csr_addr,  // 12-bit CSR address (from Instr[31:20])
    input [31:0] csr_wdata, // Data to write (usually from ALU_ResultM)
    
    // --- Outputs ---
    output [31:0] csr_rdata,// Data read from CSR (goes to Writeback Mux)
    output trap_taken,      // High when an interrupt is pending and enabled
    output reg [31:0] mtvec,// Trap handler address (goes to Fetch PC Mux)
    output reg [31:0] mepc  // Return address (goes to Fetch PC Mux)
);

    // --- Standard RISC-V CSR Addresses ---
    localparam MSTATUS = 12'h300; // Machine Status
    localparam MIE     = 12'h304; // Machine Interrupt Enable
    localparam MTVEC   = 12'h305; // Machine Trap-Vector Base-Address
    localparam MEPC    = 12'h341; // Machine Exception Program Counter
    localparam MCAUSE  = 12'h342; // Machine Cause
    localparam MIP     = 12'h344; // Machine Interrupt Pending

    // --- Internal Registers ---
    reg [31:0] mstatus; 
    reg [31:0] mie;
    reg [31:0] mip;
    reg [31:0] mcause;

    // --- 1. Interrupt Evaluation Logic (Combinational) ---
    // An interrupt fires if it is Pending (mip), Enabled (mie), and Global Interrupts are On (mstatus[3])
    wire external_interrupt_ready = mip[11] & mie[11];
    wire timer_interrupt_ready    = mip[7]  & mie[7];
    
    assign trap_taken = (external_interrupt_ready | timer_interrupt_ready) & mstatus[3];

    // --- 2. Software CSR Read Logic (Combinational) ---
    assign csr_rdata = (csr_addr == MSTATUS) ? mstatus :
                       (csr_addr == MIE)     ? mie :
                       (csr_addr == MTVEC)   ? mtvec :
                       (csr_addr == MEPC)    ? mepc :
                       (csr_addr == MCAUSE)  ? mcause :
                       (csr_addr == MIP)     ? mip : 32'h00000000;

    // --- 3. CSR Write & Hardware Update Logic (Sequential) ---
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            mstatus <= 32'h00000000;
            mie     <= 32'h00000000;
            mtvec   <= 32'h00000000;
            mepc    <= 32'h00000000;
            mcause  <= 32'h00000000;
            mip     <= 32'h00000000;
        end else begin
            // Hardware continuously updates the Pending (MIP) register
            mip[11] <= ext_intr;
            mip[7]  <= timer_intr;

            // Scenario A: A hardware trap is actively being taken this cycle
            if (commit_trap) begin
                mepc <= trap_pc;           // 1. Save the interrupted PC
                mcause <= trap_cause;      // 2. Save the reason for the trap
                mstatus[7] <= mstatus[3];  // 3. Save current MIE to MPIE (Previous Interrupt Enable)
                mstatus[3] <= 1'b0;        // 4. Disable global interrupts (MIE = 0)
            end 
            // Scenario B: Returning from a trap using 'mret'
            else if (is_mret) begin
                mstatus[3] <= mstatus[7];  // Restore MIE from MPIE
                mstatus[7] <= 1'b1;        // Set MPIE back to 1
            end 
            // Scenario C: Software is writing to a CSR (e.g., using csrrw)
            else if (csr_we) begin
                case (csr_addr)
                    MSTATUS: mstatus <= csr_wdata;
                    MIE:     mie     <= csr_wdata;
                    MTVEC:   mtvec   <= csr_wdata;
                    MEPC:    mepc    <= csr_wdata;
                    MCAUSE:  mcause  <= csr_wdata;
                    // Note: MIP is usually read-only for software in simple cores, 
                    // as it represents physical hardware pins.
                endcase
            end
        end
    end

endmodule
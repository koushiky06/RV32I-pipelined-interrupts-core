`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.10.2026 10:21:27
// Design Name: 
// Module Name: tb_pipeline_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns / 1ps

module tb_pipeline_top;
    reg clk;
    reg rst;
    reg ext_intr;
    reg timer_intr;

    // Instantiate the Unit Under Test (UUT)
    pipeline_top uut (
        .clk(clk),
        .rst(rst),
        .ext_intr(ext_intr),
        .timer_intr(timer_intr)
    );

    // Clock generation: 10ns period (100 MHz)
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        ext_intr = 0;
        timer_intr = 0;

        // Hold reset for 20ns
        #20;
        rst = 0;

        // Allow normal instructions to fetch and execute
        #150;

        // Trigger an external interrupt
        // Simulates a peripheral pulling the interrupt line high
        ext_intr = 1;
        #10; // Hold high for one clock cycle
        ext_intr = 0;

        // Wait for the processor to jump to mtvec, execute the ISR, and return via mret
        #300;

        // Trigger a timer interrupt
        timer_intr = 1;
        #10;
        timer_intr = 0;

        // Wait for the second ISR to finish
        #300;
        $finish;
    end
endmodule


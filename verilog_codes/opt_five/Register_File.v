`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// FIXED Register File with Internal Write-to-Read Bypass
// 
// Bug Fix: Added internal forwarding to handle same-cycle write-then-read
// When a register is written in WB stage and read in ID stage on the same
// clock cycle, the write data is bypassed directly to the read port.
//
// This prevents the read-after-write hazard that was causing incorrect
// Fibonacci sequence computation.
//////////////////////////////////////////////////////////////////////////////////

module Register_File(clk, rst, WE3, WD3, A1, A2, A3, RD1, RD2);

    input clk, rst, WE3;
    input [4:0] A1, A2, A3;
    input [31:0] WD3;
    output [31:0] RD1, RD2;
    
    integer i;
    reg [31:0] Register [31:0];
    
    // Write logic - executes on positive clock edge
    always @(posedge clk) begin
        if (!rst) begin
            // Reset all registers to 0
            for(i = 0; i < 32; i = i + 1)
                Register[i] <= 32'd0;
        end
        else if (WE3 && (A3 != 5'd0)) begin
            // Write to register (non-blocking assignment)
            Register[A3] <= WD3;
        end
    end

    // ========================================================================
    // READ LOGIC WITH INTERNAL BYPASS (FIX)
    // ========================================================================
    // 
    // Problem: When writing to a register on posedge clk and reading it on
    //          the same cycle, the read gets the OLD value because non-blocking
    //          assignment updates at end of time step.
    //
    // Solution: Check if we're writing to the same register we're reading.
    //           If yes, bypass the write data directly to the read output.
    //
    // Condition for bypass:
    //   1. Write enable is active (WE3 = 1)
    //   2. Read address matches write address (A1 == A3 or A2 == A3)
    //   3. Register is not x0 (which is hardwired to 0)
    //
    // If bypass condition is met: forward WD3
    // Otherwise: read from register array
    // ========================================================================
    
    assign RD1 = (!rst) ? 32'd0 : 
                 ((WE3 && (A1 == A3) && (A1 != 5'd0)) ? WD3 : Register[A1]);
                 
    assign RD2 = (!rst) ? 32'd0 : 
                 ((WE3 && (A2 == A3) && (A2 != 5'd0)) ? WD3 : Register[A2]);

    // Initialize x0 to 0 (though it should never be written due to A3 != 0 check)
    initial begin
        Register[0] = 32'h00000000;
    end

endmodule
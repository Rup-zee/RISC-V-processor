module RISCV_Top_Tb;

    reg clk, rst;
    
    // Instantiate the RISC-V processor
    RISCV_Top UUT (
        .clk(clk), 
        .rst(rst)
    );

    // Clock generation - 100MHz (10ns period)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test sequence
    initial begin
        $display("\n==============================================================");
        $display("  RISC-V Single Cycle Processor Comprehensive Test");
        $display("==============================================================\n");
        
        // Apply reset
        rst = 1;
        #12;
        rst = 0;
        
        $display("Time\t\tPC\t\tInstruction\tRegWrite  Rd  WB_Data");
        $display("----------------------------------------------------------------");
        
        // Run for enough cycles to execute all test instructions
        #700;
        
        $display("\n==============================================================");
        $display("  Final Register State");
        $display("==============================================================");
        $display("x0  (zero) = %d (should always be 0)", UUT.RF.Registers[0]);
        $display("x1  = %d (expected: 10)", UUT.RF.Registers[1]);
        $display("x2  = %d (expected: 5)", UUT.RF.Registers[2]);
        $display("x3  = %d (expected: 3)", UUT.RF.Registers[3]);
        $display("x4  = %d (expected: -1)", $signed(UUT.RF.Registers[4]));
        $display("x5  = %d (expected: 15, from add)", UUT.RF.Registers[5]);
        $display("x6  = %d (expected: 5, from sub)", UUT.RF.Registers[6]);
        $display("x7  = %d (expected: 0, from and)", UUT.RF.Registers[7]);
        $display("x8  = %d (expected: 15, from or)", UUT.RF.Registers[8]);
        $display("x9  = %d (expected: 15, from xor)", UUT.RF.Registers[9]);
        $display("x10 = %d (expected: 80, from sll)", UUT.RF.Registers[10]);
        $display("x11 = %d (expected: 1, from srl)", UUT.RF.Registers[11]);
        $display("x12 = %d (expected: 1, from sra)", UUT.RF.Registers[12]);
        $display("x13 = %d (expected: 0, from slt)", UUT.RF.Registers[13]);
        $display("x14 = %d (expected: 1, from slt)", UUT.RF.Registers[14]);
        $display("x15 = %d (expected: 30, from addi)", UUT.RF.Registers[15]);
        $display("x16 = %d (expected: 6, from xori)", UUT.RF.Registers[16]);
        $display("x17 = %d (expected: 14, from ori)", UUT.RF.Registers[17]);
        $display("x18 = %d (expected: 10, from andi)", UUT.RF.Registers[18]);
        $display("x19 = %d (expected: 40, from slli)", UUT.RF.Registers[19]);
        $display("x20 = %d (expected: 2, from srli)", UUT.RF.Registers[20]);
        $display("x21 = %d (expected: 10, from lw)", UUT.RF.Registers[21]);
        $display("x22 = %d (expected: 3, from lw)", UUT.RF.Registers[22]);
        $display("x23 = %d (expected: 15, from lw)", UUT.RF.Registers[23]);
        $display("x24 = %d (expected: 10, before beq)", UUT.RF.Registers[24]);
        $display("x25 = %d (expected: 0, skipped by beq)", UUT.RF.Registers[25]);
        $display("x26 = %d (expected: 0, skipped by beq)", UUT.RF.Registers[26]);
        $display("x27 = %d (expected: 40, after beq)", UUT.RF.Registers[27]);
        
        $display("\n==============================================================");
        $display("  Data Memory State");
        $display("==============================================================");
        $display("Mem[1] = %d (expected: 10, from sw x1)", UUT.DM.D_Mem[1]);
        $display("Mem[2] = %d (expected: 3, from sw x3)", UUT.DM.D_Mem[2]);
        $display("Mem[3] = %d (expected: 15, from sw x5)", UUT.DM.D_Mem[3]);
        
        // Automated verification
        $display("\n==============================================================");
        $display("  Automated Test Verification");
        $display("==============================================================");
        
        if (UUT.RF.Registers[0] != 0) begin
            $display("FAIL: x0 is not zero!");
        end else if (UUT.RF.Registers[1] != 10) begin
            $display("FAIL: x1 incorrect (got %d, expected 10)", UUT.RF.Registers[1]);
        end else if (UUT.RF.Registers[5] != 15) begin
            $display("FAIL: x5 (add) incorrect (got %d, expected 15)", UUT.RF.Registers[5]);
        end else if (UUT.RF.Registers[6] != 5) begin
            $display("FAIL: x6 (sub) incorrect (got %d, expected 5)", UUT.RF.Registers[6]);
        end else if (UUT.RF.Registers[7] != 0) begin
            $display("FAIL: x7 (and) incorrect (got %d, expected 0)", UUT.RF.Registers[7]);
        end else if (UUT.RF.Registers[8] != 15) begin
            $display("FAIL: x8 (or) incorrect (got %d, expected 15)", UUT.RF.Registers[8]);
        end else if (UUT.RF.Registers[9] != 15) begin
            $display("FAIL: x9 (xor) incorrect (got %d, expected 15)", UUT.RF.Registers[9]);
        end else if (UUT.RF.Registers[10] != 80) begin
            $display("FAIL: x10 (sll) incorrect (got %d, expected 80)", UUT.RF.Registers[10]);
        end else if (UUT.RF.Registers[21] != 10) begin
            $display("FAIL: x21 (lw) incorrect (got %d, expected 10)", UUT.RF.Registers[21]);
        end else if (UUT.RF.Registers[22] != 3) begin
            $display("FAIL: x22 (lw) incorrect (got %d, expected 3)", UUT.RF.Registers[22]);
        end else if (UUT.RF.Registers[25] != 0) begin
            $display("FAIL: x25 should be 0 (skipped by branch)");
        end else if (UUT.RF.Registers[27] != 40) begin
            $display("FAIL: x27 incorrect (got %d, expected 40)", UUT.RF.Registers[27]);
        end else begin
            $display("\n*** ALL TESTS PASSED! ***");
            $display("The RISC-V processor is working correctly!");
        end
        
        $display("\n==============================================================\n");
        $finish;
    end

    // Monitor instruction execution
    always @(posedge clk) begin
        if (!rst && UUT.RegWrite) begin
            $display("%0t\t%h\t%h\t    %b     %02d  %h", 
                     $time, UUT.pc_out, UUT.instruction, 
                     UUT.RegWrite, UUT.instruction[11:7], UUT.wb_data);
        end
    end

    // Generate VCD file for GTKWave
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, RISCV_Top_Tb);
        
        // Dump specific registers for easier viewing
        $dumpvars(1, UUT.RF.Registers[1]);
        $dumpvars(1, UUT.RF.Registers[2]);
        $dumpvars(1, UUT.RF.Registers[3]);
        $dumpvars(1, UUT.RF.Registers[5]);
        $dumpvars(1, UUT.RF.Registers[21]);
    end

endmodule
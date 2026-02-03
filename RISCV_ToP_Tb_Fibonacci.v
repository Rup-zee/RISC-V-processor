module RISCV_Top_Tb_Fibonacci;

    reg clk, rst;
    
    // Instantiate the RISC-V processor
    RISCV_Top UUT (
        .clk(clk), 
        .rst(rst)
    );

    // Expected Fibonacci values
    integer expected_fib [0:9];
    
    // Clock generation - 100MHz (10ns period)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test sequence
    initial begin
        // Initialize expected Fibonacci values
        expected_fib[0] = 0;
        expected_fib[1] = 1;
        expected_fib[2] = 1;
        expected_fib[3] = 2;
        expected_fib[4] = 3;
        expected_fib[5] = 5;
        expected_fib[6] = 8;
        expected_fib[7] = 13;
        expected_fib[8] = 21;
        expected_fib[9] = 34;
        
        $display("\n==================================================================");
        $display("  RISC-V Processor - Fibonacci Sequence Calculator");
        $display("==================================================================");
        $display("  Calculating first 10 Fibonacci numbers...");
        $display("==================================================================\n");
        
        // Apply reset
        rst = 1;
        #12;
        rst = 0;
        
        // Run long enough for loop to complete
        // Loop runs 8 times (i=2 to i=9), each iteration ~7 cycles
        // Plus initialization and load instructions
        // Total: ~150 cycles should be enough
        #1500;
        
        $display("\n==================================================================");
        $display("  RESULTS - Fibonacci Numbers (from Memory)");
        $display("==================================================================");
        $display("  Index  |  Expected  |  Calculated  |  Status");
        $display("------------------------------------------------------------------");
        
        // Check memory contents
        if (UUT.DM.D_Mem[0] == expected_fib[0])
            $display("  fib[0] |     %3d    |      %3d     |   ✓ PASS", expected_fib[0], UUT.DM.D_Mem[0]);
        else
            $display("  fib[0] |     %3d    |      %3d     |   ✗ FAIL", expected_fib[0], UUT.DM.D_Mem[0]);
            
        if (UUT.DM.D_Mem[1] == expected_fib[1])
            $display("  fib[1] |     %3d    |      %3d     |   ✓ PASS", expected_fib[1], UUT.DM.D_Mem[1]);
        else
            $display("  fib[1] |     %3d    |      %3d     |   ✗ FAIL", expected_fib[1], UUT.DM.D_Mem[1]);
            
        if (UUT.DM.D_Mem[2] == expected_fib[2])
            $display("  fib[2] |     %3d    |      %3d     |   ✓ PASS", expected_fib[2], UUT.DM.D_Mem[2]);
        else
            $display("  fib[2] |     %3d    |      %3d     |   ✗ FAIL", expected_fib[2], UUT.DM.D_Mem[2]);
            
        if (UUT.DM.D_Mem[3] == expected_fib[3])
            $display("  fib[3] |     %3d    |      %3d     |   ✓ PASS", expected_fib[3], UUT.DM.D_Mem[3]);
        else
            $display("  fib[3] |     %3d    |      %3d     |   ✗ FAIL", expected_fib[3], UUT.DM.D_Mem[3]);
            
        if (UUT.DM.D_Mem[4] == expected_fib[4])
            $display("  fib[4] |     %3d    |      %3d     |   ✓ PASS", expected_fib[4], UUT.DM.D_Mem[4]);
        else
            $display("  fib[4] |     %3d    |      %3d     |   ✗ FAIL", expected_fib[4], UUT.DM.D_Mem[4]);
            
        if (UUT.DM.D_Mem[5] == expected_fib[5])
            $display("  fib[5] |     %3d    |      %3d     |   ✓ PASS", expected_fib[5], UUT.DM.D_Mem[5]);
        else
            $display("  fib[5] |     %3d    |      %3d     |   ✗ FAIL", expected_fib[5], UUT.DM.D_Mem[5]);
            
        if (UUT.DM.D_Mem[6] == expected_fib[6])
            $display("  fib[6] |     %3d    |      %3d     |   ✓ PASS", expected_fib[6], UUT.DM.D_Mem[6]);
        else
            $display("  fib[6] |     %3d    |      %3d     |   ✗ FAIL", expected_fib[6], UUT.DM.D_Mem[6]);
            
        if (UUT.DM.D_Mem[7] == expected_fib[7])
            $display("  fib[7] |     %3d    |      %3d     |   ✓ PASS", expected_fib[7], UUT.DM.D_Mem[7]);
        else
            $display("  fib[7] |     %3d    |      %3d     |   ✗ FAIL", expected_fib[7], UUT.DM.D_Mem[7]);
            
        if (UUT.DM.D_Mem[8] == expected_fib[8])
            $display("  fib[8] |     %3d    |      %3d     |   ✓ PASS", expected_fib[8], UUT.DM.D_Mem[8]);
        else
            $display("  fib[8] |     %3d    |      %3d     |   ✗ FAIL", expected_fib[8], UUT.DM.D_Mem[8]);
            
        if (UUT.DM.D_Mem[9] == expected_fib[9])
            $display("  fib[9] |     %3d    |      %3d     |   ✓ PASS", expected_fib[9], UUT.DM.D_Mem[9]);
        else
            $display("  fib[9] |     %3d    |      %3d     |   ✗ FAIL", expected_fib[9], UUT.DM.D_Mem[9]);
        
        $display("==================================================================\n");
        
        $display("==================================================================");
        $display("  RESULTS - Fibonacci Numbers (from Registers)");
        $display("==================================================================");
        $display("  Register |  Expected  |  Value  |  Status");
        $display("------------------------------------------------------------------");
        $display("  x10      |     %3d    |   %3d   |   %s", expected_fib[0], UUT.RF.Registers[10], 
                 (UUT.RF.Registers[10] == expected_fib[0]) ? "✓ PASS" : "✗ FAIL");
        $display("  x11      |     %3d    |   %3d   |   %s", expected_fib[1], UUT.RF.Registers[11],
                 (UUT.RF.Registers[11] == expected_fib[1]) ? "✓ PASS" : "✗ FAIL");
        $display("  x12      |     %3d    |   %3d   |   %s", expected_fib[2], UUT.RF.Registers[12],
                 (UUT.RF.Registers[12] == expected_fib[2]) ? "✓ PASS" : "✗ FAIL");
        $display("  x13      |     %3d    |   %3d   |   %s", expected_fib[3], UUT.RF.Registers[13],
                 (UUT.RF.Registers[13] == expected_fib[3]) ? "✓ PASS" : "✗ FAIL");
        $display("  x14      |     %3d    |   %3d   |   %s", expected_fib[4], UUT.RF.Registers[14],
                 (UUT.RF.Registers[14] == expected_fib[4]) ? "✓ PASS" : "✗ FAIL");
        $display("  x15      |     %3d    |   %3d   |   %s", expected_fib[5], UUT.RF.Registers[15],
                 (UUT.RF.Registers[15] == expected_fib[5]) ? "✓ PASS" : "✗ FAIL");
        $display("  x16      |     %3d    |   %3d   |   %s", expected_fib[6], UUT.RF.Registers[16],
                 (UUT.RF.Registers[16] == expected_fib[6]) ? "✓ PASS" : "✗ FAIL");
        $display("  x17      |     %3d    |   %3d   |   %s", expected_fib[7], UUT.RF.Registers[17],
                 (UUT.RF.Registers[17] == expected_fib[7]) ? "✓ PASS" : "✗ FAIL");
        $display("  x18      |     %3d    |   %3d   |   %s", expected_fib[8], UUT.RF.Registers[18],
                 (UUT.RF.Registers[18] == expected_fib[8]) ? "✓ PASS" : "✗ FAIL");
        $display("  x19      |     %3d    |   %3d   |   %s", expected_fib[9], UUT.RF.Registers[19],
                 (UUT.RF.Registers[19] == expected_fib[9]) ? "✓ PASS" : "✗ FAIL");
        $display("==================================================================\n");
        
        // Overall pass/fail
        if (UUT.DM.D_Mem[0] == 0 && UUT.DM.D_Mem[1] == 1 && 
            UUT.DM.D_Mem[2] == 1 && UUT.DM.D_Mem[3] == 2 &&
            UUT.DM.D_Mem[4] == 3 && UUT.DM.D_Mem[5] == 5 &&
            UUT.DM.D_Mem[6] == 8 && UUT.DM.D_Mem[7] == 13 &&
            UUT.DM.D_Mem[8] == 21 && UUT.DM.D_Mem[9] == 34 &&
            UUT.RF.Registers[10] == 0 && UUT.RF.Registers[11] == 1 &&
            UUT.RF.Registers[12] == 1 && UUT.RF.Registers[13] == 2 &&
            UUT.RF.Registers[14] == 3 && UUT.RF.Registers[15] == 5 &&
            UUT.RF.Registers[16] == 8 && UUT.RF.Registers[17] == 13 &&
            UUT.RF.Registers[18] == 21 && UUT.RF.Registers[19] == 34) begin
            $display("==================================================================");
            $display("             ✓✓✓ ALL FIBONACCI TESTS PASSED! ✓✓✓");
            $display("==================================================================");
            $display("  Your RISC-V processor correctly calculated the first 10");
            $display("  Fibonacci numbers using loops and memory operations!");
            $display("==================================================================\n");
        end else begin
            $display("==================================================================");
            $display("             ✗✗✗ SOME TESTS FAILED ✗✗✗");
            $display("==================================================================");
            $display("  Please check the waveform for debugging.");
            $display("==================================================================\n");
        end
        
        $display("\nLoop iterations completed: %d (expected: 8)\n", UUT.RF.Registers[3] - 2);
        
        $finish;
    end

    // Monitor loop iterations
    integer last_counter;
    initial begin
        last_counter = 0;
        #20; // Wait for reset
        forever begin
            @(posedge clk);
            if (UUT.RF.Registers[3] != last_counter && UUT.RF.Registers[3] >= 2) begin
                $display("[Cycle %0t] Loop iteration: i=%0d, fib[%0d]=%0d", 
                         $time, UUT.RF.Registers[3], UUT.RF.Registers[3], UUT.RF.Registers[2]);
                last_counter = UUT.RF.Registers[3];
            end
        end
    end

    // Generate VCD file for GTKWave
    initial begin
        $dumpfile("waveform_fibonacci.vcd");
        $dumpvars(0, RISCV_Top_Tb_Fibonacci);
        
        // Dump specific signals for easier debugging
        $dumpvars(1, UUT.pc_out);
        $dumpvars(1, UUT.instruction);
        $dumpvars(1, UUT.RF.Registers[1]);  // fib[i-2]
        $dumpvars(1, UUT.RF.Registers[2]);  // fib[i-1]
        $dumpvars(1, UUT.RF.Registers[3]);  // counter i
        $dumpvars(1, UUT.RF.Registers[5]);  // current fib
        $dumpvars(1, UUT.DM.D_Mem[0]);
        $dumpvars(1, UUT.DM.D_Mem[1]);
        $dumpvars(1, UUT.DM.D_Mem[2]);
        $dumpvars(1, UUT.DM.D_Mem[3]);
        $dumpvars(1, UUT.DM.D_Mem[4]);
        $dumpvars(1, UUT.DM.D_Mem[5]);
        $dumpvars(1, UUT.DM.D_Mem[6]);
        $dumpvars(1, UUT.DM.D_Mem[7]);
        $dumpvars(1, UUT.DM.D_Mem[8]);
        $dumpvars(1, UUT.DM.D_Mem[9]);
    end

endmodule
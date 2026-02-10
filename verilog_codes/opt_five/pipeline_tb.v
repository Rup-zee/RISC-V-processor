`timescale 1ns / 1ps

module pipeline_tb;

    // Clock and reset
    reg clk;
    reg rst;

    // Enable signals
    reg IFID_en;
    reg IDEX_en;
    reg EXMEM_en;
    reg alu_en;
    
    // Debug output
    wire [31:0] debug_pc;

    // Clock generation: 100 ns period (10 MHz)
    initial clk = 0;
    always #50 clk = ~clk;

    // DUT
    Pipeline_top dut (
        .clk(clk),
        .rst(rst),
        .IFID_en(IFID_en),
        .IDEX_en(IDEX_en),
        .EXMEM_en(EXMEM_en),
        .alu_en(alu_en),
        .debug_pc(debug_pc)
    );

    // Test sequence
    initial begin
        $display("========================================");
        $display("FIBONACCI LOOP TEST - 10 Numbers");
        $display("========================================");
        
        // Initial state
        rst = 0;
        IFID_en  = 0;
        IDEX_en  = 0;
        EXMEM_en = 0;
        alu_en   = 0;

        // Hold reset
        #100;
        
        // Release reset
        @(posedge clk);
        rst = 1;
        #10;
        
        // Enable pipeline
        @(posedge clk);
        IFID_en  = 1;
        IDEX_en  = 1;
        EXMEM_en = 1;
        alu_en   = 1;

        $display("\nPipeline enabled - Computing Fibonacci...");

        // Wait for loop to complete (need more cycles for loop execution)
        // Loop runs 8 times + setup + overhead = ~100 cycles should be enough
        repeat (100) @(posedge clk);
        
        // Display results
        $display("\n========================================");
        $display("REGISTER VALUES:");
        $display("========================================");
        $display("x5  (counter)  = %d (expected: 10)", dut.Decode.RF.Register[5]);
        $display("x6  (fib[n-2]) = %d", dut.Decode.RF.Register[6]);
        $display("x7  (fib[n-1]) = %d", dut.Decode.RF.Register[7]);
        $display("x8  (last fib) = %d", dut.Decode.RF.Register[8]);
        $display("x9  (limit)    = %d (expected: 10)", dut.Decode.RF.Register[9]);
        $display("x10 (const 1)  = %d (expected: 1)", dut.Decode.RF.Register[10]);
        
        $display("\n========================================");
        $display("FIBONACCI SEQUENCE IN DATA MEMORY:");
        $display("========================================");
        $display("fib[0] = %d (mem[0x00]) = %h", dut.Memory.dmem.mem[0], dut.Memory.dmem.mem[0]);
        $display("fib[1] = %d (mem[0x04]) = %h", dut.Memory.dmem.mem[1], dut.Memory.dmem.mem[1]);
        $display("fib[2] = %d (mem[0x08]) = %h", dut.Memory.dmem.mem[2], dut.Memory.dmem.mem[2]);
        $display("fib[3] = %d (mem[0x0C]) = %h", dut.Memory.dmem.mem[3], dut.Memory.dmem.mem[3]);
        $display("fib[4] = %d (mem[0x10]) = %h", dut.Memory.dmem.mem[4], dut.Memory.dmem.mem[4]);
        $display("fib[5] = %d (mem[0x14]) = %h", dut.Memory.dmem.mem[5], dut.Memory.dmem.mem[5]);
        $display("fib[6] = %d (mem[0x18]) = %h", dut.Memory.dmem.mem[6], dut.Memory.dmem.mem[6]);
        $display("fib[7] = %d (mem[0x1C]) = %h", dut.Memory.dmem.mem[7], dut.Memory.dmem.mem[7]);
        $display("fib[8] = %d (mem[0x20]) = %h", dut.Memory.dmem.mem[8], dut.Memory.dmem.mem[8]);
        $display("fib[9] = %d (mem[0x24]) = %h", dut.Memory.dmem.mem[9], dut.Memory.dmem.mem[9]);
        
        $display("\n========================================");
        $display("EXPECTED FIBONACCI SEQUENCE:");
        $display("========================================");
        $display("fib[0] = 0");
        $display("fib[1] = 1");
        $display("fib[2] = 1");
        $display("fib[3] = 2");
        $display("fib[4] = 3");
        $display("fib[5] = 5");
        $display("fib[6] = 8");
        $display("fib[7] = 13");
        $display("fib[8] = 21");
        $display("fib[9] = 34");
        
        // Check results
        $display("\n========================================");
        if (dut.Memory.dmem.mem[0] == 32'd0 &&
            dut.Memory.dmem.mem[1] == 32'd1 &&
            dut.Memory.dmem.mem[2] == 32'd1 &&
            dut.Memory.dmem.mem[3] == 32'd2 &&
            dut.Memory.dmem.mem[4] == 32'd3 &&
            dut.Memory.dmem.mem[5] == 32'd5 &&
            dut.Memory.dmem.mem[6] == 32'd8 &&
            dut.Memory.dmem.mem[7] == 32'd13 &&
            dut.Memory.dmem.mem[8] == 32'd21 &&
            dut.Memory.dmem.mem[9] == 32'd34) begin
            $display("*** TEST PASSED! ***");
            $display("All 10 Fibonacci numbers computed correctly!");
        end else begin
            $display("*** TEST FAILED! ***");
            $display("Check memory values above");
        end
        $display("========================================\n");

        #50;
        $finish;
    end

endmodule
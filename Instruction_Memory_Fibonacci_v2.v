module Instruction_Memory (
    input [31:0] read_address,
    output [31:0] instruction_out
);
    reg [31:0] I_Mem [0:127];

    assign instruction_out = I_Mem[read_address >> 2];

    initial begin
        // Initialize all memory to NOP
        integer i;
        for (i = 0; i < 128; i = i + 1) begin
            I_Mem[i] = 32'h00000013; // NOP (addi x0, x0, 0)
        end

        // ================================================================
        // FIBONACCI SEQUENCE CALCULATOR - First 10 Numbers
        // ================================================================
        // This program calculates the first 10 Fibonacci numbers:
        //   fib[0] = 0
        //   fib[1] = 1  
        //   fib[2] = 1
        //   fib[3] = 2
        //   fib[4] = 3
        //   fib[5] = 5
        //   fib[6] = 8
        //   fib[7] = 13
        //   fib[8] = 21
        //   fib[9] = 34
        //
        // Results stored in:
        //   - Memory: Mem[0] through Mem[9]
        //   - Registers: x10 through x19 (for easy verification)
        // ================================================================

        // --- Initialize variables ---
        I_Mem[0]  = 32'h00000093; // addi x1, x0, 0      -> x1 = 0 (fib_prev_prev)
        I_Mem[1]  = 32'h00100113; // addi x2, x0, 1      -> x2 = 1 (fib_prev)
        I_Mem[2]  = 32'h00000193; // addi x3, x0, 0      -> x3 = 0 (counter i)
        I_Mem[3]  = 32'h00A00213; // addi x4, x0, 10     -> x4 = 10 (loop limit)
        
        // --- Store first two Fibonacci numbers ---
        I_Mem[4]  = 32'h00102023; // sw x1, 0(x0)        -> Mem[0] = 0
        I_Mem[5]  = 32'h00202223; // sw x2, 4(x0)        -> Mem[1] = 1
        
        // --- Initialize loop counter to 2 (start from fib[2]) ---
        I_Mem[6]  = 32'h00200193; // addi x3, x0, 2      -> x3 = 2 (i = 2)
        
        // ================================================================
        // LOOP START - Address 0x1C (PC = 28, instruction index 7)
        // ================================================================
        
        // --- Calculate next Fibonacci: fib[i] = fib[i-1] + fib[i-2] ---
        I_Mem[7]  = 32'h002082B3; // add x5, x1, x2      -> x5 = fib[i-2] + fib[i-1]
        
        // --- Calculate memory address: addr = i * 4 ---
        I_Mem[8]  = 32'h00219313; // slli x6, x3, 2      -> x6 = i * 4
        
        // --- Store fib[i] to memory ---
        I_Mem[9]  = 32'h00532023; // sw x5, 0(x6)        -> Mem[i] = fib[i]
        
        // --- Shift values: fib[i-2] = fib[i-1], fib[i-1] = fib[i] ---
        I_Mem[10] = 32'h00010093; // addi x1, x2, 0      -> x1 = x2 (prev_prev = prev)
        I_Mem[11] = 32'h00028113; // addi x2, x5, 0      -> x2 = x5 (prev = current)
        
        // --- Increment counter ---
        I_Mem[12] = 32'h00118193; // addi x3, x3, 1      -> i = i + 1
        
        // --- Branch if i < 10 (continue loop) ---
        //I_Mem[13] = 32'hFE41CAE3; 
        // CORRECT
        I_Mem[13] = 32'hFE41C4E3;

        //I_Mem[13] = 32'hFE41C6E3;
        // blt x3, x4, -12     -> if (i < 10) goto LOOP
        // Offset calculation: target = 7, current = 13, offset = (7-13)*4 = -24
        // Branch immediate encodes -24: imm[12|10:5] = 1111111, imm[4:1|11] = 10100
        
        // ================================================================
        // LOOP END - Load results into registers for verification
        // ================================================================
        
        I_Mem[14] = 32'h00002503; // lw x10, 0(x0)       -> x10 = Mem[0] = fib[0] = 0
        I_Mem[15] = 32'h00402583; // lw x11, 4(x0)       -> x11 = Mem[1] = fib[1] = 1
        I_Mem[16] = 32'h00802603; // lw x12, 8(x0)       -> x12 = Mem[2] = fib[2] = 1
        I_Mem[17] = 32'h00C02683; // lw x13, 12(x0)      -> x13 = Mem[3] = fib[3] = 2
        I_Mem[18] = 32'h01002703; // lw x14, 16(x0)      -> x14 = Mem[4] = fib[4] = 3
        I_Mem[19] = 32'h01402783; // lw x15, 20(x0)      -> x15 = Mem[5] = fib[5] = 5
        I_Mem[20] = 32'h01802803; // lw x16, 24(x0)      -> x16 = Mem[6] = fib[6] = 8
        I_Mem[21] = 32'h01C02883; // lw x17, 28(x0)      -> x17 = Mem[7] = fib[7] = 13
        I_Mem[22] = 32'h02002903; // lw x18, 32(x0)      -> x18 = Mem[8] = fib[8] = 21
        I_Mem[23] = 32'h02402983; // lw x19, 36(x0)      -> x19 = Mem[9] = fib[9] = 34
        
        // --- Done! ---
        I_Mem[24] = 32'h00000013; // nop
        I_Mem[25] = 32'h00000013; // nop
    end
endmodule
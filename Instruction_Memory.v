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

        // ==== Comprehensive Test Program ====
        
        // Initialize registers with test values
        I_Mem[0]  = 32'h00A00093; // addi x1, x0, 10     -> x1 = 10
        I_Mem[1]  = 32'h00500113; // addi x2, x0, 5      -> x2 = 5
        I_Mem[2]  = 32'h00300193; // addi x3, x0, 3      -> x3 = 3
        I_Mem[3]  = 32'hFFF00213; // addi x4, x0, -1     -> x4 = -1 (0xFFFFFFFF)
        
        // R-type: Arithmetic operations
        I_Mem[4]  = 32'h002082B3; // add  x5, x1, x2     -> x5 = x1 + x2 = 10 + 5 = 15
        I_Mem[5]  = 32'h40208333; // sub  x6, x1, x2     -> x6 = x1 - x2 = 10 - 5 = 5
        
        // R-type: Logical operations
        I_Mem[6]  = 32'h0020F3B3; // and  x7, x1, x2     -> x7 = x1 & x2 = 10 & 5 = 0
        I_Mem[7]  = 32'h0020E433; // or   x8, x1, x2     -> x8 = x1 | x2 = 10 | 5 = 15
        I_Mem[8]  = 32'h0020C4B3; // xor  x9, x1, x2     -> x9 = x1 ^ x2 = 10 ^ 5 = 15
        
        // R-type: Shift operations
        I_Mem[9]  = 32'h00309533; // sll  x10, x1, x3    -> x10 = x1 << x3 = 10 << 3 = 80
        I_Mem[10] = 32'h0030D5B3; // srl  x11, x1, x3    -> x11 = x1 >> x3 = 10 >> 3 = 1
        I_Mem[11] = 32'h4030D633; // sra  x12, x1, x3    -> x12 = x1 >>> x3 = 10 >>> 3 = 1
        
        // R-type: Comparison
        I_Mem[12] = 32'h0020A6B3; // slt  x13, x1, x2    -> x13 = (x1 < x2) ? 1 : 0 = 0
        I_Mem[13] = 32'h00112733; // slt  x14, x2, x1    -> x14 = (x2 < x1) ? 1 : 0 = 1
        
        // I-type: ALU immediate operations
        I_Mem[14] = 32'h01408793; // addi x15, x1, 20    -> x15 = x1 + 20 = 10 + 20 = 30
        I_Mem[15] = 32'h00C0C813; // xori x16, x1, 12    -> x16 = x1 ^ 12 = 10 ^ 12 = 6
        I_Mem[16] = 32'h00E0E893; // ori  x17, x1, 14    -> x17 = x1 | 14 = 10 | 14 = 14
        I_Mem[17] = 32'h00F0F913; // andi x18, x1, 15    -> x18 = x1 & 15 = 10 & 15 = 10
        I_Mem[18] = 32'h00209993; // slli x19, x1, 2     -> x19 = x1 << 2 = 10 << 2 = 40
        I_Mem[19] = 32'h0020DA13; // srli x20, x1, 2     -> x20 = x1 >> 2 = 10 >> 2 = 2
        
        // Memory operations: Store
        I_Mem[20] = 32'h00112023; // sw x1, 0(x2)        -> Mem[x2+0] = x1, Mem[5] = 10
        I_Mem[21] = 32'h00312223; // sw x3, 4(x2)        -> Mem[x2+4] = x3, Mem[9] = 3
        I_Mem[22] = 32'h00512423; // sw x5, 8(x2)        -> Mem[x2+8] = x5, Mem[13] = 15
        
        // Memory operations: Load
        I_Mem[23] = 32'h00012A83; // lw x21, 0(x2)       -> x21 = Mem[x2+0] = Mem[5] = 10
        I_Mem[24] = 32'h00412B03; // lw x22, 4(x2)       -> x22 = Mem[x2+4] = Mem[9] = 3
        I_Mem[25] = 32'h00812B83; // lw x23, 8(x2)       -> x23 = Mem[x2+8] = Mem[13] = 15
        
        // Branch: Test equality
        I_Mem[26] = 32'h00208463; // beq x1, x2, 8       -> if(x1==x2) pc+=8 (not taken, 10!=5)
        I_Mem[27] = 32'h00A00C13; // addi x24, x0, 10    -> x24 = 10 (executed)
        I_Mem[28] = 32'h00108463; // beq x1, x1, 8       -> if(x1==x1) pc+=8 (taken, 10==10)
        I_Mem[29] = 32'h01400C93; // addi x25, x0, 20    -> x25 = 20 (SKIPPED)
        I_Mem[30] = 32'h01E00D13; // addi x26, x0, 30    -> x26 = 30 (SKIPPED)
        I_Mem[31] = 32'h02800D93; // addi x27, x0, 40    -> x27 = 40 (executed after branch)
        
        // More tests
        I_Mem[32] = 32'h00000013; // nop
        I_Mem[33] = 32'h00000013; // nop
    end
endmodule
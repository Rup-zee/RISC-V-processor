module main_control_unit (
    input [6:0] opcode,
    output reg RegWrite,
    output reg MemRead,
    output reg MemWrite,
    output reg MemToReg,
    output reg ALUSrc,
    output reg Branch,
    output reg [1:0] ALUOp
);
    always @(*) begin
        // Default values - all control signals off
        RegWrite = 0;
        MemRead = 0;
        MemWrite = 0;
        MemToReg = 0;
        ALUSrc = 0;
        Branch = 0;
        ALUOp = 2'b00;

        case (opcode)
            7'b0110011: begin // R-type (ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU)
                RegWrite = 1;
                ALUOp = 2'b10;    // R-type ALU operations
            end
            
            7'b0010011: begin // I-type ALU (ADDI, SLTI, XORI, ORI, ANDI, SLLI, SRLI, SRAI)
                RegWrite = 1;
                ALUSrc = 1;       // Use immediate
                ALUOp = 2'b10;    // I-type ALU operations
            end
            
            7'b0000011: begin // Load (LW, LH, LB, LHU, LBU)
                RegWrite = 1;
                MemRead = 1;
                MemToReg = 1;     // Write memory data to register
                ALUSrc = 1;       // Use immediate for address
                ALUOp = 2'b00;    // ADD for address calculation
            end
            
            7'b0100011: begin // Store (SW, SH, SB)
                MemWrite = 1;
                ALUSrc = 1;       // Use immediate for address
                ALUOp = 2'b00;    // ADD for address calculation
            end
            
            7'b1100011: begin // Branch (BEQ, BNE, BLT, BGE, BLTU, BGEU)
                Branch = 1;
                ALUOp = 2'b01;    // SUB for comparison
            end
            
            7'b1101111: begin // JAL (Jump and Link)
                RegWrite = 1;
                ALUOp = 2'b00;
            end
            
            7'b1100111: begin // JALR (Jump and Link Register)
                RegWrite = 1;
                ALUSrc = 1;
                ALUOp = 2'b00;
            end
            
            7'b0110111: begin // LUI (Load Upper Immediate)
                RegWrite = 1;
                ALUOp = 2'b00;
            end
            
            7'b0010111: begin // AUIPC (Add Upper Immediate to PC)
                RegWrite = 1;
                ALUOp = 2'b00;
            end
            
            default: begin
                // All signals remain at default (0)
            end
        endcase
    end
endmodule
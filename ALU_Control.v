module ALU_Control (
    input [1:0] ALUOp,
    input [2:0] funct3,
    input [6:0] funct7,
    output reg [3:0] ALUcontrol
);
    always @(*) begin
        case (ALUOp)
            2'b00: ALUcontrol = 4'b0000; // ADD (for load/store address calculation)
            2'b01: ALUcontrol = 4'b0001; // SUB (for branch comparison)
            2'b10: begin // R-type and I-type ALU operations
                case (funct3)
                    3'b000: begin // ADD/SUB
                        if (funct7 == 7'b0100000)
                            ALUcontrol = 4'b0001; // SUB
                        else
                            ALUcontrol = 4'b0000; // ADD/ADDI
                    end
                    3'b001: ALUcontrol = 4'b0110; // SLL/SLLI
                    3'b010: ALUcontrol = 4'b0101; // SLT/SLTI
                    3'b011: ALUcontrol = 4'b1001; // SLTU/SLTIU
                    3'b100: ALUcontrol = 4'b0100; // XOR/XORI
                    3'b101: begin // SRL/SRLI/SRA/SRAI
                        if (funct7 == 7'b0100000)
                            ALUcontrol = 4'b1000; // SRA/SRAI
                        else
                            ALUcontrol = 4'b0111; // SRL/SRLI
                    end
                    3'b110: ALUcontrol = 4'b0011; // OR/ORI
                    3'b111: ALUcontrol = 4'b0010; // AND/ANDI
                    default: ALUcontrol = 4'b0000;
                endcase
            end
            default: ALUcontrol = 4'b0000; // Default to ADD
        endcase
    end
endmodule
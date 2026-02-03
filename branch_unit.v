module branch_unit (
    input [2:0] funct3,
    input Zero,
    input [31:0] rs1_data,
    input [31:0] rs2_data,
    output reg take_branch
);
    always @(*) begin
        case (funct3)
            3'b000: take_branch = Zero;                          // BEQ
            3'b001: take_branch = ~Zero;                         // BNE
            3'b100: take_branch = ($signed(rs1_data) < $signed(rs2_data)); // BLT
            default: take_branch = 1'b0;
        endcase
    end
endmodule

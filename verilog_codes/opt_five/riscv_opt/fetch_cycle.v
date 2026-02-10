module fetch_cycle(
    input  wire        clk,
    input  wire        rst,
    input  wire        PCSrcE,
    input  wire [31:0] PCTargetE,
    input  wire        IFID_en,

    output wire [31:0] InstrD,
    output wire [31:0] PCD,
    output wire [31:0] PCPlus4D
);

    reg  [31:0] PCF;

    wire [31:0] PCPlus4F;
    wire [31:0] PCNextF;
    wire [31:0] InstrF;

    reg  [31:0] InstrF_reg, PCF_reg, PCPlus4F_reg;

    assign PCPlus4F = PCF + 32'd4;

    // PC selection - branch takes priority
    assign PCNextF = (PCSrcE) ? PCTargetE : PCPlus4F;

    // PC updates when enabled OR when branch is taken (to flush)
    always @(posedge clk or negedge rst) begin
        if (!rst)
            PCF <= 32'b0;
        else if (IFID_en || PCSrcE)  // ← KEY FIX: Update PC on branch too
            PCF <= PCNextF;
    end

    Instruction_Memory IMEM (
        .rst(rst),
        .A  (PCF),
        .RD (InstrF)
    );

    // IF/ID pipeline register - INSERT NOP WHEN BRANCH TAKEN
    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            InstrF_reg   <= 32'b0;
            PCF_reg      <= 32'b0;
            PCPlus4F_reg <= 32'b0;
        end
        else if (PCSrcE) begin
            // Flush: Insert NOP (bubble) when branch is taken
            InstrF_reg   <= 32'h00000013;  // NOP (addi x0, x0, 0)
            PCF_reg      <= 32'b0;
            PCPlus4F_reg <= 32'b0;
        end
        else if (IFID_en) begin
            InstrF_reg   <= InstrF;
            PCF_reg      <= PCF;
            PCPlus4F_reg <= PCPlus4F;
        end
    end

    assign InstrD   = InstrF_reg;
    assign PCD      = PCF_reg;
    assign PCPlus4D = PCPlus4F_reg;

endmodule
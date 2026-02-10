module decode_cycle(
    input  wire        clk,
    input  wire        rst,
    input  wire        IDEX_en,
    input  wire        PCSrcE,

    input  wire [31:0] InstrD,
    input  wire [31:0] PCD,
    input  wire [31:0] PCPlus4D,
    input  wire        RegWriteW,
    input  wire [4:0]  RDW,
    input  wire [31:0] ResultW,

    output wire        RegWriteE,
    output wire        ALUSrcE,
    output wire        MemWriteE,
    output wire        ResultSrcE,
    output wire        BranchE,
    output wire [2:0]  ALUControlE,
    output wire [2:0]  funct3E,        // ← ADD: Output funct3 to execute stage
    output wire [31:0] RD1_E,
    output wire [31:0] RD2_E,
    output wire [31:0] Imm_Ext_E,
    output wire [4:0]  RD_E,
    output wire [31:0] PCE,
    output wire [31:0] PCPlus4E,
    output wire [4:0]  RS1_E,
    output wire [4:0]  RS2_E
);

    wire RegWriteD, ALUSrcD, MemWriteD, ResultSrcD, BranchD;
    wire [1:0] ImmSrcD;
    wire [2:0] ALUControlD;
    wire [31:0] RD1_D, RD2_D, Imm_Ext_D;

    reg RegWrite_r, ALUSrc_r, MemWrite_r, ResultSrc_r, Branch_r;
    reg [2:0] ALUControl_r;
    reg [2:0] funct3_r;               // ← ADD: Register for funct3
    reg [31:0] RD1_r, RD2_r, Imm_Ext_r, PCD_r, PCPlus4D_r;
    reg [4:0] RD_r, RS1_r, RS2_r;

    Control_Unit_Top CU (
        .Op(InstrD[6:0]),
        .funct3(InstrD[14:12]),
        .funct7(InstrD[31:25]),
        .RegWrite(RegWriteD),
        .ImmSrc(ImmSrcD),
        .ALUSrc(ALUSrcD),
        .MemWrite(MemWriteD),
        .ResultSrc(ResultSrcD),
        .Branch(BranchD),
        .ALUControl(ALUControlD)
    );

    Register_File RF (
        .clk(clk),
        .rst(rst),
        .WE3(RegWriteW),
        .WD3(ResultW),
        .A1(InstrD[19:15]),
        .A2(InstrD[24:20]),
        .A3(RDW),
        .RD1(RD1_D),
        .RD2(RD2_D)
    );

    Sign_Extend SE (
        .In(InstrD),
        .ImmSrc(ImmSrcD),
        .Imm_Ext(Imm_Ext_D)
    );

    // ID/EX pipeline register - FLUSH ON BRANCH
    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            RegWrite_r <= 0; ALUSrc_r <= 0; MemWrite_r <= 0;
            ResultSrc_r <= 0; Branch_r <= 0; ALUControl_r <= 0;
            funct3_r <= 0;                // ← ADD: Reset funct3
            RD1_r <= 0; RD2_r <= 0; Imm_Ext_r <= 0;
            RD_r <= 0; RS1_r <= 0; RS2_r <= 0;
            PCD_r <= 0; PCPlus4D_r <= 0;
        end
        else if (PCSrcE) begin
            // Flush: Insert NOP when branch is taken
            RegWrite_r <= 0;
            ALUSrc_r <= 0;
            MemWrite_r <= 0;
            ResultSrc_r <= 0;
            Branch_r <= 0;
            ALUControl_r <= 0;
            funct3_r <= 0;                // ← ADD: Clear funct3
            RD1_r <= 0;
            RD2_r <= 0;
            Imm_Ext_r <= 0;
            RD_r <= 0;
            RS1_r <= 0;
            RS2_r <= 0;
            PCD_r <= 0;
            PCPlus4D_r <= 0;
        end
        else if (IDEX_en) begin
            RegWrite_r <= RegWriteD;
            ALUSrc_r   <= ALUSrcD;
            MemWrite_r <= MemWriteD;
            ResultSrc_r<= ResultSrcD;
            Branch_r   <= BranchD;
            ALUControl_r <= ALUControlD;
            funct3_r <= InstrD[14:12];    // ← ADD: Store funct3
            RD1_r <= RD1_D;
            RD2_r <= RD2_D;
            Imm_Ext_r <= Imm_Ext_D;
            RD_r <= InstrD[11:7];
            RS1_r <= InstrD[19:15];
            RS2_r <= InstrD[24:20];
            PCD_r <= PCD;
            PCPlus4D_r <= PCPlus4D;
        end
    end

    assign RegWriteE   = RegWrite_r;
    assign ALUSrcE     = ALUSrc_r;
    assign MemWriteE   = MemWrite_r;
    assign ResultSrcE  = ResultSrc_r;
    assign BranchE     = Branch_r;
    assign ALUControlE = ALUControl_r;
    assign funct3E     = funct3_r;        // ← ADD: Output funct3
    assign RD1_E = RD1_r;
    assign RD2_E = RD2_r;
    assign Imm_Ext_E = Imm_Ext_r;
    assign RD_E = RD_r;
    assign RS1_E = RS1_r;
    assign RS2_E = RS2_r;
    assign PCE = PCD_r;
    assign PCPlus4E = PCPlus4D_r;

endmodule
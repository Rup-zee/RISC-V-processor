module execute_cycle(
    input  wire        clk,
    input  wire        rst,
    input  wire        EXMEM_en,
    input  wire        alu_en,

    input  wire        RegWriteE,
    input  wire        ALUSrcE,
    input  wire        MemWriteE,
    input  wire        ResultSrcE,
    input  wire        BranchE,
    input  wire [2:0]  ALUControlE,
    input  wire [2:0]  funct3E,         // ← ADD: Need funct3 for branch type
    input  wire [31:0] RD1_E,
    input  wire [31:0] RD2_E,
    input  wire [31:0] Imm_Ext_E,
    input  wire [4:0]  RD_E,
    input  wire [31:0] PCE,
    input  wire [31:0] PCPlus4E,
    input  wire [4:0]  RS1_E,
    input  wire [4:0]  RS2_E,
    
    // Forwarding inputs
    input  wire [31:0] ResultW,
    input  wire [31:0] ALU_ResultM,
    input  wire [1:0]  ForwardA_E,
    input  wire [1:0]  ForwardB_E,

    output wire        PCSrcE,
    output wire [31:0] PCTargetE,
    output wire        RegWriteM,
    output wire        MemWriteM,
    output wire        ResultSrcM,
    output wire [4:0]  RD_M,
    output wire [31:0] PCPlus4M,
    output wire [31:0] WriteDataM,
    output wire [31:0] ALU_ResultM_out
);

    /* ---------------- Forwarding Muxes ---------------- */
    reg [31:0] SrcA_fwd;
    reg [31:0] SrcB_fwd;
    
    // Forward mux for Source A (RS1)
    always @(*) begin
        case(ForwardA_E)
            2'b00: SrcA_fwd = RD1_E;
            2'b01: SrcA_fwd = ResultW;
            2'b10: SrcA_fwd = ALU_ResultM;
            default: SrcA_fwd = RD1_E;
        endcase
    end
    
    // Forward mux for Source B (RS2)
    always @(*) begin
        case(ForwardB_E)
            2'b00: SrcB_fwd = RD2_E;
            2'b01: SrcB_fwd = ResultW;
            2'b10: SrcB_fwd = ALU_ResultM;
            default: SrcB_fwd = RD2_E;
        endcase
    end

    /* ---------------- ALU operand selection ---------------- */
    wire [31:0] SrcB;
    assign SrcB = ALUSrcE ? Imm_Ext_E : SrcB_fwd;

    /* ---------------- ALU ---------------- */
    wire [31:0] ALUResult;
    wire ZeroE, NegativeE;

    ALU alu (
        .A(SrcA_fwd),
        .B(SrcB),
        .ALUControl(ALUControlE),
        .Result(ALUResult),
        .Zero(ZeroE),
        .Negative(NegativeE)
    );

    /* ---------------- Branch Condition Logic ---------------- */
    reg branch_condition;
    
    always @(*) begin
        case(funct3E)
            3'b000: branch_condition = ZeroE;       // BEQ: branch if equal (Zero=1)
            3'b001: branch_condition = ~ZeroE;      // BNE: branch if not equal (Zero=0)
            3'b100: branch_condition = NegativeE;   // BLT: branch if less than (Negative=1)
            3'b101: branch_condition = ~NegativeE;  // BGE: branch if greater/equal (Negative=0)
            3'b110: branch_condition = ~NegativeE;  // BLTU: unsigned less than
            3'b111: branch_condition = NegativeE;   // BGEU: unsigned greater/equal
            default: branch_condition = 1'b0;
        endcase
    end

    /* ---------------- Branch target ---------------- */
    PC_Adder branch_add (
        .a(PCE),
        .b(Imm_Ext_E),
        .c(PCTargetE)
    );

    /* ---------------- EX/MEM pipeline registers ---------------- */
    reg RegWrite_r, MemWrite_r, ResultSrc_r;
    reg [4:0]  RD_r;
    reg [31:0] PCPlus4_r, WriteData_r, ALUResult_r;

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            RegWrite_r  <= 1'b0;
            MemWrite_r  <= 1'b0;
            ResultSrc_r <= 1'b0;
            RD_r        <= 5'b0;
            PCPlus4_r   <= 32'b0;
            WriteData_r <= 32'b0;
            ALUResult_r <= 32'b0;
        end
        else if (EXMEM_en) begin
            RegWrite_r  <= RegWriteE;
            MemWrite_r  <= MemWriteE;
            ResultSrc_r <= ResultSrcE;
            RD_r        <= RD_E;
            PCPlus4_r   <= PCPlus4E;
            WriteData_r <= SrcB_fwd;
            ALUResult_r <= ALUResult;
        end
    end

    /* ---------------- Outputs ---------------- */
    assign PCSrcE = branch_condition & BranchE;  // ← FIXED: Use branch_condition instead of just ZeroE
    assign RegWriteM    = RegWrite_r;
    assign MemWriteM    = MemWrite_r;
    assign ResultSrcM   = ResultSrc_r;
    assign RD_M         = RD_r;
    assign PCPlus4M     = PCPlus4_r;
    assign WriteDataM   = WriteData_r;
    assign ALU_ResultM_out  = ALUResult_r;

endmodule
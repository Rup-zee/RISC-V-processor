`timescale 1ns/1ps

// Pipeline_top.v - Fixed for proper branch type handling

module Pipeline_top(
    input  wire        clk,
    input  wire        rst,

    // Enables for optimization (clock gating)
    input  wire        IFID_en,
    input  wire        IDEX_en,
    input  wire        EXMEM_en,
    input  wire        alu_en,

    output wire [31:0] debug_pc
);

    /* ---------------- FETCH -> DECODE wires ---------------- */
    wire PCSrcE;
    wire [31:0] PCTargetE;

    wire [31:0] InstrD, PCD, PCPlus4D;

    /* ---------------- DECODE -> EXECUTE wires ---------------- */
    wire RegWriteE, ALUSrcE, MemWriteE, BranchE;
    wire ResultSrcE;
    wire [2:0] ALUControlE;
    wire [2:0] funct3E;              // ← ADD: funct3 signal

    wire [31:0] RD1_E, RD2_E, Imm_Ext_E;
    wire [4:0]  RD_E, RS1_E, RS2_E;
    wire [31:0] PCE, PCPlus4E;

    /* ---------------- EXECUTE -> MEMORY wires ---------------- */
    wire RegWriteM, MemWriteM;
    wire ResultSrcM;
    wire [4:0] RD_M;
    wire [31:0] PCPlus4M, WriteDataM, ALU_ResultM;

    /* ---------------- MEMORY -> WRITEBACK wires ---------------- */
    wire RegWriteW, ResultSrcW;
    wire [4:0] RD_W;
    wire [31:0] PCPlus4W, ALU_ResultW, ReadDataW;

    /* ---------------- FINAL WB result ---------------- */
    wire [31:0] ResultW;
    
    /* ---------------- FORWARDING UNIT signals ---------------- */
    wire [1:0] ForwardA_E;
    wire [1:0] ForwardB_E;

    /* ---------------- FETCH ---------------- */
    fetch_cycle Fetch (
        .clk(clk),
        .rst(rst),
        .PCSrcE(PCSrcE),
        .PCTargetE(PCTargetE),
        .IFID_en(IFID_en),
        .InstrD(InstrD),
        .PCD(PCD),
        .PCPlus4D(PCPlus4D)
    );

    assign debug_pc = PCD;

    /* ---------------- DECODE ---------------- */
    decode_cycle Decode (
        .clk(clk),
        .rst(rst),
        .IDEX_en(IDEX_en),
        .PCSrcE(PCSrcE),

        .InstrD(InstrD),
        .PCD(PCD),
        .PCPlus4D(PCPlus4D),

        // WRITEBACK inputs to Register file
        .RegWriteW(RegWriteW),
        .RDW(RD_W),
        .ResultW(ResultW),

        // outputs to Execute stage
        .RegWriteE(RegWriteE),
        .ALUSrcE(ALUSrcE),
        .MemWriteE(MemWriteE),
        .ResultSrcE(ResultSrcE),
        .BranchE(BranchE),
        .ALUControlE(ALUControlE),
        .funct3E(funct3E),           // ← ADD: Connect funct3

        .RD1_E(RD1_E),
        .RD2_E(RD2_E),
        .Imm_Ext_E(Imm_Ext_E),
        .RD_E(RD_E),
        .PCE(PCE),
        .PCPlus4E(PCPlus4E),
        .RS1_E(RS1_E),
        .RS2_E(RS2_E)
    );
    
    /* ---------------- FORWARDING UNIT ---------------- */
    Forwarding_Unit Forwarding (
        .RS1_E(RS1_E),
        .RS2_E(RS2_E),
        .RD_M(RD_M),
        .RD_W(RD_W),
        .RegWriteM(RegWriteM),
        .RegWriteW(RegWriteW),
        .ForwardA_E(ForwardA_E),
        .ForwardB_E(ForwardB_E)
    );

    /* ---------------- EXECUTE ---------------- */
    execute_cycle Execute (
        .clk(clk),
        .rst(rst),
        .EXMEM_en(EXMEM_en),
        .alu_en(alu_en),

        .RegWriteE(RegWriteE),
        .ALUSrcE(ALUSrcE),
        .MemWriteE(MemWriteE),
        .ResultSrcE(ResultSrcE),
        .BranchE(BranchE),
        .ALUControlE(ALUControlE),
        .funct3E(funct3E),           // ← ADD: Connect funct3

        .RD1_E(RD1_E),
        .RD2_E(RD2_E),
        .Imm_Ext_E(Imm_Ext_E),
        .RD_E(RD_E),
        .PCE(PCE),
        .PCPlus4E(PCPlus4E),
        .RS1_E(RS1_E),
        .RS2_E(RS2_E),
        
        // Forwarding inputs
        .ResultW(ResultW),
        .ALU_ResultM(ALU_ResultM),
        .ForwardA_E(ForwardA_E),
        .ForwardB_E(ForwardB_E),

        .PCSrcE(PCSrcE),
        .PCTargetE(PCTargetE),

        .RegWriteM(RegWriteM),
        .MemWriteM(MemWriteM),
        .ResultSrcM(ResultSrcM),
        .RD_M(RD_M),
        .PCPlus4M(PCPlus4M),
        .WriteDataM(WriteDataM),
        .ALU_ResultM_out(ALU_ResultM)
    );

    /* ---------------- MEMORY ---------------- */
    memory_cycle Memory (
        .clk(clk),
        .rst(rst),

        .RegWriteM(RegWriteM),
        .MemWriteM(MemWriteM),
        .ResultSrcM(ResultSrcM),
        .RD_M(RD_M),
        .PCPlus4M(PCPlus4M),
        .WriteDataM(WriteDataM),
        .ALU_ResultM(ALU_ResultM),

        .RegWriteW(RegWriteW),
        .ResultSrcW(ResultSrcW),
        .RD_W(RD_W),
        .PCPlus4W(PCPlus4W),
        .ALU_ResultW(ALU_ResultW),
        .ReadDataW(ReadDataW)
    );

    /* ---------------- WRITEBACK ---------------- */
    writeback_cycle Writeback (
        .clk(clk),
        .rst(rst),
        .ResultSrcW(ResultSrcW),
        .PCPlus4W(PCPlus4W),
        .ALU_ResultW(ALU_ResultW),
        .ReadDataW(ReadDataW),
        .ResultW(ResultW)
    );

endmodule
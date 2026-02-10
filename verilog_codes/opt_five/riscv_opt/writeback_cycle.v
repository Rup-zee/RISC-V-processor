module writeback_cycle(
    input  wire        clk,
    input  wire        rst,
    input  wire        ResultSrcW,
    input  wire [31:0] PCPlus4W,
    input  wire [31:0] ALU_ResultW,
    input  wire [31:0] ReadDataW,
    
    output wire [31:0] ResultW
);

    // Writeback mux: select between ALU result and memory data
    // ResultSrcW = 0: ALU result
    // ResultSrcW = 1: Memory data
    assign ResultW = ResultSrcW ? ReadDataW : ALU_ResultW;

endmodule
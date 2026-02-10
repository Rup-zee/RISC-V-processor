module Data_Memory(clk, rst, WE, WD, A, RD);

    input clk, rst, WE;
    input [31:0] A, WD;
    output [31:0] RD;

    reg [31:0] mem [0:1023];

    wire [9:0] word_addr = A[31:2];   // ✅ word addressing

    always @(posedge clk) begin
        if (WE)
            mem[word_addr] <= WD;
    end

    assign RD = (~rst) ? 32'd0 : mem[word_addr];

    initial begin
        mem[0] = 32'h00000000;
    end

endmodule


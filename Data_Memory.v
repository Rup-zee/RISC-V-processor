module Data_Memory (
    input clk,
    input MemRead,
    input MemWrite,
    input [31:0] address,
    input [31:0] write_data,
    output [31:0] read_data
);
    reg [31:0] D_Mem [0:63];
    integer i;

    // Initialize memory
    initial begin
        for (i = 0; i < 64; i = i + 1) begin
            D_Mem[i] = 32'h00000000;
        end
    end

    // Read operation (combinational)
    assign read_data = (MemRead) ? D_Mem[address >> 2] : 32'b0;

    // Write operation (synchronous on clock edge)
    always @(posedge clk) begin
        if (MemWrite) begin
            D_Mem[address >> 2] <= write_data;
        end
    end
endmodule
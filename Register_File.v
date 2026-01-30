module Register_File (
    input clk,
    input rst,
    input RegWrite,
    input [4:0] Rs1, Rs2, Rd,
    input [31:0] Write_data,
    output [31:0] read_data1,
    output [31:0] read_data2
);
    reg [31:0] Registers [0:31];
    integer i;

    // Write operation (synchronous)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                Registers[i] <= 32'b0;
        end
        else if (RegWrite && Rd != 5'b00000) begin
            // x0 is hardwired to 0, so never write to it
            Registers[Rd] <= Write_data;
        end
    end

    // Read operations (combinational) - x0 always reads as 0
    assign read_data1 = (Rs1 == 5'b00000) ? 32'b0 : Registers[Rs1];
    assign read_data2 = (Rs2 == 5'b00000) ? 32'b0 : Registers[Rs2];
    
endmodule
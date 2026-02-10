//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/09/2026 11:51:34 AM
// Design Name: 
// Module Name: Forwarding_Unit
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns / 1ps

module Forwarding_Unit(
    input wire [4:0] RS1_E,
    input wire [4:0] RS2_E,
    input wire [4:0] RD_M,
    input wire [4:0] RD_W,
    input wire       RegWriteM,
    input wire       RegWriteW,
    
    output reg [1:0] ForwardA_E,
    output reg [1:0] ForwardB_E
);

    // ForwardA_E logic for RS1
    always @(*) begin
        // Priority: EX/MEM stage forwarding (most recent)
        if ((RS1_E == RD_M) && RegWriteM && (RD_M != 5'd0))
            ForwardA_E = 2'b10;  // Forward from Memory stage
        // MEM/WB stage forwarding
        else if ((RS1_E == RD_W) && RegWriteW && (RD_W != 5'd0))
            ForwardA_E = 2'b01;  // Forward from Writeback stage
        else
            ForwardA_E = 2'b00;  // No forwarding
    end

    // ForwardB_E logic for RS2
    always @(*) begin
        // Priority: EX/MEM stage forwarding (most recent)
        if ((RS2_E == RD_M) && RegWriteM && (RD_M != 5'd0))
            ForwardB_E = 2'b10;  // Forward from Memory stage
        // MEM/WB stage forwarding
        else if ((RS2_E == RD_W) && RegWriteW && (RD_W != 5'd0))
            ForwardB_E = 2'b01;  // Forward from Writeback stage
        else
            ForwardB_E = 2'b00;  // No forwarding
    end

endmodule


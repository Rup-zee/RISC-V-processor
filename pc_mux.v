module pc_mux (
    input [31:0] pc_plus4,
    input [31:0] pc_branch,
    input select,
    output [31:0] pc_out
);
    assign pc_out = (select) ? pc_branch : pc_plus4;
endmodule

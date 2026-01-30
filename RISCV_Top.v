module RISCV_Top (
    input clk,
    input rst
);
    // PC wires
    wire [31:0] pc_out;
    wire [31:0] pc_next;
    wire [31:0] pc_branch;
    wire [31:0] pc_in;

    // Instruction & datapath
    wire [31:0] instruction;
    wire [31:0] imm;
    wire [31:0] alu_b;
    wire [31:0] alu_result;
    wire [31:0] read_data1, read_data2;
    wire [31:0] mem_data;
    wire [31:0] wb_data;

    // Control signals
    wire RegWrite, MemRead, MemWrite, MemToReg;
    wire ALUSrc, Branch, Zero;
    wire [1:0] ALUOp;
    wire [3:0] ALUcontrol;

    // ================= FETCH STAGE =================
    // Program Counter
    program_counter PC (
        .clk(clk),
        .rst(rst),
        .pc_in(pc_in),
        .pc_out(pc_out)
    );

    // PC + 4 Adder
    pc_adder PC_ADD (
        .pc_in(pc_out),
        .pc_next(pc_next)
    );

    // Branch Target Adder
    Branch_Adder BA (
        .pc(pc_out),
        .imm(imm),
        .pc_branch(pc_branch)
    );

    // PC Mux: Select between PC+4 and branch target
    assign pc_in = (Branch & Zero) ? pc_branch : pc_next;

    // Instruction Memory
    Instruction_Memory IM (
        .read_address(pc_out),
        .instruction_out(instruction)
    );

    // ================= DECODE STAGE =================
    // Main Control Unit
    main_control_unit CU (
        .opcode(instruction[6:0]),
        .RegWrite(RegWrite),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .MemToReg(MemToReg),
        .ALUSrc(ALUSrc),
        .Branch(Branch),
        .ALUOp(ALUOp)
    );

    // Register File
    Register_File RF (
        .clk(clk),
        .rst(rst),
        .RegWrite(RegWrite),
        .Rs1(instruction[19:15]),
        .Rs2(instruction[24:20]),
        .Rd(instruction[11:7]),
        .Write_data(wb_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // Immediate Generator
    immediate_generator IG (
        .instruction(instruction),
        .imm_out(imm)
    );

    // ================= EXECUTE STAGE =================
    // ALU Source B Mux: Select between register or immediate
    assign alu_b = (ALUSrc) ? imm : read_data2;

    // ALU Control
    ALU_Control AC (
        .ALUOp(ALUOp),
        .funct3(instruction[14:12]),
        .funct7(instruction[31:25]),
        .ALUcontrol(ALUcontrol)
    );

    // ALU
    ALU ALU1 (
        .A(read_data1),
        .B(alu_b),
        .ALUcontrol(ALUcontrol),
        .Result(alu_result),
        .Zero(Zero)
    );

    // ================= MEMORY STAGE =================
    // Data Memory
    Data_Memory DM (
        .clk(clk),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .address(alu_result),
        .write_data(read_data2),
        .read_data(mem_data)
    );

    // ================= WRITE BACK STAGE =================
    // Write Back Mux: Select between ALU result or memory data
    assign wb_data = (MemToReg) ? mem_data : alu_result;

endmodule
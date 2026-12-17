module riscv_single_cycle_top (
    input wire clk,
    input wire reset
);

    wire [31:0] pc;
    wire [31:0] next_pc;
    wire [31:0] pc_plus4;

    wire [31:0] instruction;
    wire [6:0] opcode;
    wire [4:0] rd, rs1, rs2;
    wire [2:0] funct3;
    wire [6:0] funct7;

    wire RegWrite, MemRead, MemWrite, ALUSrc;
    wire [1:0] MemtoReg, ALUA_sel;
    wire Branch, Jump, Jalr, Halt;

    wire [31:0] read_data1, read_data2;
    wire [31:0] immediate;
    wire [31:0] alu_a, alu_b;
    wire [31:0] alu_result;
    wire [31:0] memory_data;
    wire [31:0] write_data;
    wire [3:0] alu_ctrl;
    wire zero;

    wire take_branch;
    wire [31:0] branch_target;
    wire [31:0] jump_target;
    wire [31:0] jalr_target;

    assign pc_plus4 = pc + 32'd4;

    program_counter PC (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .pc(pc)
    );

    instruction_memory IMEM (
        .address(pc),
        .instruction(instruction)
    );

    instruction_decoder DECODER (
        .instruction(instruction),
        .opcode(opcode),
        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),
        .funct3(funct3),
        .funct7(funct7)
    );

    main_control CONTROL (
        .instruction(instruction),
        .RegWrite(RegWrite),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .ALUSrc(ALUSrc),
        .MemtoReg(MemtoReg),
        .Branch(Branch),
        .Jump(Jump),
        .Jalr(Jalr),
        .ALUA_sel(ALUA_sel),
        .Halt(Halt)
    );

    register_file REGFILE (
        .clk(clk),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_data(write_data),
        .reg_write(RegWrite),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    immediate_generator IMM_GEN (
        .instruction(instruction),
        .immediate(immediate)
    );

    alu_control ALU_CTRL (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .alu_control(alu_ctrl)
    );

    // ALU input A: rs1, PC, or zero
    assign alu_a =
        (ALUA_sel == 2'b01) ? pc :
        (ALUA_sel == 2'b10) ? 32'b0 :
                              read_data1;

    // ALU input B: rs2 or immediate
    assign alu_b = ALUSrc ? immediate : read_data2;

    alu ALU (
        .operand_a(alu_a),
        .operand_b(alu_b),
        .alu_control(alu_ctrl),
        .result(alu_result),
        .zero(zero)
    );

    data_memory DMEM (
        .clk(clk),
        .address(alu_result),
        .write_data(read_data2),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .funct3(funct3),
        .read_data(memory_data)
    );

    // Writeback:
    // 00 = ALU result
    // 01 = data memory
    // 10 = PC + 4
    assign write_data =
        (MemtoReg == 2'b01) ? memory_data :
        (MemtoReg == 2'b10) ? pc_plus4 :
                              alu_result;

    // Branch comparisons
    reg branch_condition;

    always @(*) begin
        branch_condition = 1'b0;

        case (funct3)
            3'b000: branch_condition =
                (read_data1 == read_data2); // BEQ

            3'b001: branch_condition =
                (read_data1 != read_data2); // BNE

            3'b100: branch_condition =
                ($signed(read_data1) < $signed(read_data2)); // BLT

            3'b101: branch_condition =
                ($signed(read_data1) >= $signed(read_data2)); // BGE

            3'b110: branch_condition =
                (read_data1 < read_data2); // BLTU

            3'b111: branch_condition =
                (read_data1 >= read_data2); // BGEU

            default: branch_condition = 1'b0;
        endcase
    end

    assign take_branch = Branch && branch_condition;

    assign branch_target = pc + immediate;
    assign jump_target   = pc + immediate;
    assign jalr_target   = (read_data1 + immediate) & 32'hFFFFFFFE;

    // Next-PC selection
    assign next_pc =
        Halt        ? pc :
        Jalr        ? jalr_target :
        Jump        ? jump_target :
        take_branch ? branch_target :
                      pc_plus4;

endmodule
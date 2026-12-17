
`timescale 1ns / 1ps

module riscv_lite_top (
    input  wire        clk,
    input  wire [15:0] sw,
    output wire [15:0] led
);

    // Physical switch assignments
    wire reset = sw[0];
    wire [2:0] select = sw[3:1];

    // CPU state
    reg [31:0] pc;
    reg [31:0] regs [1:31];
    reg halted_reg;
    reg pass_reg;

    // Instruction and execution signals
    reg [31:0] instr;
    reg [31:0] result;
    reg write_enable;
    reg is_halt;

    wire [6:0] opcode = instr[6:0];
    wire [4:0] rd     = instr[11:7];
    wire [2:0] funct3 = instr[14:12];
    wire [4:0] rs1    = instr[19:15];
    wire [4:0] rs2    = instr[24:20];
    wire [6:0] funct7 = instr[31:25];

    wire [31:0] a =
        (rs1 == 0) ? 32'd0 : regs[rs1];

    wire [31:0] b =
        (rs2 == 0) ? 32'd0 : regs[rs2];

    wire [31:0] imm =
        {{20{instr[31]}}, instr[31:20]};

    integer i;

    // Instruction ROM: program built directly into Verilog.
    always @* begin
        case (pc[4:2])
            3'd0: instr = 32'h00A00093; // addi x1,x0,10
            3'd1: instr = 32'h00500113; // addi x2,x0,5
            3'd2: instr = 32'h002081B3; // add  x3,x1,x2
            3'd3: instr = 32'h40208233; // sub  x4,x1,x2
            3'd4: instr = 32'h0020F2B3; // and  x5,x1,x2
            3'd5: instr = 32'h0020E333; // or   x6,x1,x2
            3'd6: instr = 32'h00100073; // ebreak
            default: instr = 32'h00000013; // nop
        endcase
    end

    // Instruction decoder
    always @* begin
        result       = 32'd0;
        write_enable = 1'b0;
        is_halt      = 1'b0;

        case (opcode)

            // ADDI
            7'b0010011: begin
                if (funct3 == 3'b000) begin
                    result       = a + imm;
                    write_enable = 1'b1;
                end
            end

            // ADD, SUB, AND, OR
            7'b0110011: begin
                case ({funct7, funct3})

                    // ADD
                    {7'b0000000, 3'b000}: begin
                        result       = a + b;
                        write_enable = 1'b1;
                    end

                    // SUB
                    {7'b0100000, 3'b000}: begin
                        result       = a - b;
                        write_enable = 1'b1;
                    end

                    // AND
                    {7'b0000000, 3'b111}: begin
                        result       = a & b;
                        write_enable = 1'b1;
                    end

                    // OR
                    {7'b0000000, 3'b110}: begin
                        result       = a | b;
                        write_enable = 1'b1;
                    end

                    default: begin
                        result       = 32'd0;
                        write_enable = 1'b0;
                    end
                endcase
            end

            // EBREAK
            7'b1110011: begin
                if (instr == 32'h00100073)
                    is_halt = 1'b1;
            end

            default: begin
                result       = 32'd0;
                write_enable = 1'b0;
            end
        endcase
    end

    // CPU execution and result verification
    always @(posedge clk) begin
        if (reset) begin
            pc         <= 32'd0;
            halted_reg <= 1'b0;
            pass_reg   <= 1'b0;

            for (i = 1; i < 32; i = i + 1)
                regs[i] <= 32'd0;
        end
        else if (!halted_reg) begin

            if (write_enable && rd != 0)
                regs[rd] <= result;

            if (is_halt) begin
                halted_reg <= 1'b1;

                pass_reg <=
                    (regs[1] == 32'd10) &&
                    (regs[2] == 32'd5)  &&
                    (regs[3] == 32'd15) &&
                    (regs[4] == 32'd5)  &&
                    (regs[5] == 32'd0)  &&
                    (regs[6] == 32'd15);
            end
            else begin
                pc <= pc + 32'd4;
            end
        end
    end

    // LED outputs
    // LD0-LD3: PASS status or selected register
    // LD4: CPU halted
    // LD15-LD5: unused

    assign led[4] = halted_reg;
    assign led[15:5] = 11'b0;

    reg [3:0] led_data;

    always @* begin
        led_data = 4'b0000;

        if (!reset && halted_reg) begin
            case (select)

                // PASS status
                3'b000:
                    led_data = pass_reg ? 4'b1111 : 4'b0000;

                // Register values
                3'b001: led_data = regs[1][3:0]; // x1 = 10
                3'b010: led_data = regs[2][3:0]; // x2 = 5
                3'b011: led_data = regs[3][3:0]; // x3 = 15
                3'b100: led_data = regs[4][3:0]; // x4 = 5
                3'b101: led_data = regs[5][3:0]; // x5 = 0
                3'b110: led_data = regs[6][3:0]; // x6 = 15

                default: led_data = 4'b0000;
            endcase
        end
    end

    assign led[3:0] = led_data;

endmodule

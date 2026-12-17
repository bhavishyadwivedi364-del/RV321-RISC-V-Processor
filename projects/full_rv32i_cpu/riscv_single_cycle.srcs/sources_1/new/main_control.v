
module main_control (
    input  wire [31:0] instruction,
    output reg         RegWrite,
    output reg         MemRead,
    output reg         MemWrite,
    output reg         ALUSrc,
    output reg  [1:0]  MemtoReg,
    output reg         Branch,
    output reg         Jump,
    output reg         Jalr,
    output reg  [1:0]  ALUA_sel,
    output reg         Halt
);

    wire [6:0] opcode = instruction[6:0];

    always @(*) begin
        RegWrite = 0;
        MemRead  = 0;
        MemWrite = 0;
        ALUSrc   = 0;
        MemtoReg = 2'b00;
        Branch   = 0;
        Jump     = 0;
        Jalr     = 0;
        ALUA_sel = 2'b00;
        Halt     = 0;

        case (opcode)

            // R-type
            7'b0110011: RegWrite = 1;

            // I-type arithmetic
            7'b0010011: begin
                RegWrite = 1;
                ALUSrc   = 1;
            end

            // Loads
            7'b0000011: begin
                RegWrite = 1;
                MemRead  = 1;
                ALUSrc   = 1;
                MemtoReg = 2'b01;
            end

            // Stores
            7'b0100011: begin
                MemWrite = 1;
                ALUSrc   = 1;
            end

            // Conditional branches
            7'b1100011: Branch = 1;

            // JAL
            7'b1101111: begin
                RegWrite = 1;
                Jump     = 1;
                MemtoReg = 2'b10;
            end

            // JALR
            7'b1100111: begin
                RegWrite = 1;
                Jalr     = 1;
                ALUSrc   = 1;
                MemtoReg = 2'b10;
            end

            // LUI
            7'b0110111: begin
                RegWrite = 1;
                ALUSrc   = 1;
                ALUA_sel = 2'b10;
            end

            // AUIPC
            7'b0010111: begin
                RegWrite = 1;
                ALUSrc   = 1;
                ALUA_sel = 2'b01;
            end

            // FENCE: simplified implementation
            7'b0001111: begin
            end

            // Exact ECALL / EBREAK encodings
            7'b1110011: begin
                if (instruction == 32'h00000073 ||
                    instruction == 32'h00100073)
                    Halt = 1;
            end

            default: begin
            end
        endcase
    end

endmodule

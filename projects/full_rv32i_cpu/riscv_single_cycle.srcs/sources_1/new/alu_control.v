module alu_control (
    input  wire [6:0] opcode,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,
    output reg  [3:0] alu_control
);

    localparam ADD = 4'd0,
               SUB = 4'd1,
               AND_OP = 4'd2,
               OR_OP  = 4'd3,
               XOR_OP = 4'd4,
               SLT    = 4'd5,
               SLL    = 4'd6,
               SRL    = 4'd7,
               SRA    = 4'd8,
               SLTU   = 4'd9;

    always @(*) begin
        alu_control = ADD;

        case (opcode)

            // Loads, stores, JALR, AUIPC
            7'b0000011,
            7'b0100011,
            7'b1100111,
            7'b0010111: alu_control = ADD;

            // LUI
            7'b0110111: alu_control = ADD;

            // Conditional branches use comparison in the top module
            7'b1100011: alu_control = SUB;

            // R-type instructions
            7'b0110011: begin
                case (funct3)
                    3'b000:
                        alu_control =
                            (funct7 == 7'b0100000) ? SUB : ADD;
                    3'b001: alu_control = SLL;
                    3'b010: alu_control = SLT;
                    3'b011: alu_control = SLTU;
                    3'b100: alu_control = XOR_OP;
                    3'b101:
                        alu_control =
                            (funct7 == 7'b0100000) ? SRA : SRL;
                    3'b110: alu_control = OR_OP;
                    3'b111: alu_control = AND_OP;
                    default: alu_control = ADD;
                endcase
            end

            // I-type arithmetic
            7'b0010011: begin
                case (funct3)
                    3'b000: alu_control = ADD;    // ADDI
                    3'b010: alu_control = SLT;    // SLTI
                    3'b011: alu_control = SLTU;   // SLTIU
                    3'b100: alu_control = XOR_OP; // XORI
                    3'b110: alu_control = OR_OP;  // ORI
                    3'b111: alu_control = AND_OP; // ANDI
                    3'b001: alu_control = SLL;    // SLLI
                    3'b101:
                        alu_control =
                            (funct7 == 7'b0100000) ? SRA : SRL;
                    default: alu_control = ADD;
                endcase
            end

            default: alu_control = ADD;
        endcase
    end

endmodule
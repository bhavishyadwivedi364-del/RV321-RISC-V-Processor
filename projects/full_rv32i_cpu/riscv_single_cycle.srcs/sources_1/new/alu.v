module alu (
    input  wire [31:0] operand_a,
    input  wire [31:0] operand_b,
    input  wire [3:0]  alu_control,
    output reg  [31:0] result,
    output wire        zero
);

    always @(*) begin
        case (alu_control)
            4'd0: result = operand_a + operand_b;
            4'd1: result = operand_a - operand_b;
            4'd2: result = operand_a & operand_b;
            4'd3: result = operand_a | operand_b;
            4'd4: result = operand_a ^ operand_b;

            4'd5:
                result = ($signed(operand_a) <
                          $signed(operand_b)) ? 32'd1 : 32'd0;

            4'd6: result = operand_a << operand_b[4:0];
            4'd7: result = operand_a >> operand_b[4:0];

            4'd8:
                result = $signed(operand_a) >>> operand_b[4:0];

            4'd9:
                result = (operand_a < operand_b) ? 32'd1 : 32'd0;

            default: result = 32'b0;
        endcase
    end

    assign zero = (result == 32'b0);

endmodule
module mux (
    input wire [31:0] input0,
    input wire [31:0] input1,
    input wire select,
    output reg [31:0] output_data
);

    always @(*) begin
        if (select == 1'b0) begin
            output_data = input0;
        end
        else begin
            output_data = input1;
        end
    end

endmodule
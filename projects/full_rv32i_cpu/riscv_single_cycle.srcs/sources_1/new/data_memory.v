module data_memory (
    input  wire        clk,
    input  wire [31:0] address,
    input  wire [31:0] write_data,
    input  wire        MemRead,
    input  wire        MemWrite,
    input  wire [2:0]  funct3,
    output reg  [31:0] read_data
);

    // 4096 bytes of data memory
    reg [7:0] memory [0:4095];
    integer i;

    initial begin
        for (i = 0; i < 4096; i = i + 1)
            memory[i] = 8'b0;
    end

    // Store operations
    always @(posedge clk) begin
        if (MemWrite) begin
            case (funct3)

                // SB
                3'b000:
                    memory[address[11:0]] <= write_data[7:0];

                // SH
                3'b001: begin
                    memory[address[11:0]] <= write_data[7:0];
                    memory[address[11:0] + 12'd1]
                        <= write_data[15:8];
                end

                // SW
                3'b010: begin
                    memory[address[11:0]] <= write_data[7:0];
                    memory[address[11:0] + 12'd1]
                        <= write_data[15:8];
                    memory[address[11:0] + 12'd2]
                        <= write_data[23:16];
                    memory[address[11:0] + 12'd3]
                        <= write_data[31:24];
                end

                default: begin
                end
            endcase
        end
    end

    // Load operations
    always @(*) begin
        read_data = 32'b0;

        if (MemRead) begin
            case (funct3)

                // LB: sign-extend byte
                3'b000:
                    read_data = {
                        {24{memory[address[11:0]][7]}},
                        memory[address[11:0]]
                    };

                // LH: sign-extend halfword
                3'b001:
                    read_data = {
                        {16{memory[address[11:0] + 12'd1][7]}},
                        memory[address[11:0] + 12'd1],
                        memory[address[11:0]]
                    };

                // LW
                3'b010:
                    read_data = {
                        memory[address[11:0] + 12'd3],
                        memory[address[11:0] + 12'd2],
                        memory[address[11:0] + 12'd1],
                        memory[address[11:0]]
                    };

                // LBU: zero-extend byte
                3'b100:
                    read_data = {
                        24'b0, memory[address[11:0]]
                    };

                // LHU: zero-extend halfword
                3'b101:
                    read_data = {
                        16'b0,
                        memory[address[11:0] + 12'd1],
                        memory[address[11:0]]
                    };

                default:
                    read_data = 32'b0;
            endcase
        end
    end

endmodule
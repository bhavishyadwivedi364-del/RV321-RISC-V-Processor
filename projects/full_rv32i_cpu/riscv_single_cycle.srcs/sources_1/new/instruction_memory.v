module instruction_memory (
    input  wire [31:0] address,
    output wire [31:0] instruction
);

    reg [31:0] memory [0:255];
    integer i;

    initial begin
        // Initialize unused instruction locations to NOP
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 32'h00000013;

        // Always read the file that the website updates
        $readmemh(
            "C:/Users/Bhavishya/riscv_single_cycle/riscv_single_cycle.srcs/sources_1/new/program.mem",
            memory
        );
    end

    assign instruction = memory[address[9:2]];

endmodule

`timescale 1ns / 1ps

module tb_riscv_lite_top;

    reg clk = 1'b0;
    reg [15:0] sw = 16'b0;
    wire [15:0] led;

    riscv_lite_top dut (
        .clk(clk),
        .sw(sw),
        .led(led)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("riscv_lite_wave.vcd");
        $dumpvars(0, tb_riscv_lite_top);

        // Assert reset: SW0 = 1
        sw[0] = 1'b1;
        repeat (3) @(posedge clk);

        // Release reset: SW0 = 0
        @(negedge clk);
        sw[0] = 1'b0;

        // Wait for CPU to halt, with timeout
        wait (led[4] === 1'b1);
        #1;

        $display("x1=%0d (expected 10)", dut.regs[1]);
        $display("x2=%0d (expected 5)",  dut.regs[2]);
        $display("x3=%0d (expected 15)", dut.regs[3]);
        $display("x4=%0d (expected 5)",  dut.regs[4]);
        $display("x5=%0d (expected 0)",  dut.regs[5]);
        $display("x6=%0d (expected 15)", dut.regs[6]);

        if (dut.regs[1] !== 32'd10 ||
            dut.regs[2] !== 32'd5  ||
            dut.regs[3] !== 32'd15 ||
            dut.regs[4] !== 32'd5  ||
            dut.regs[5] !== 32'd0  ||
            dut.regs[6] !== 32'd15) begin
            $display("TEST FAILED");
        end
        else begin
            $display("TEST PASSED");
        end

        $finish;
    end

    initial begin
        #1000;
        $display("TIMEOUT: CPU did not halt");
        $finish;
    end

endmodule

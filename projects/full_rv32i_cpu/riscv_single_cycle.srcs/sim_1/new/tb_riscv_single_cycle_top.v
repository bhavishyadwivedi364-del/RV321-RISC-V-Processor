
`timescale 1ns / 1ps

module tb_riscv_single_cycle_top;

    // --------------------------------------------------
    // Testbench signals
    // --------------------------------------------------
    reg clk;
    reg reset;

    integer steps;
    integer errors;
    integer i;
    reg done;

    parameter MAX_STEPS = 1000;

    // --------------------------------------------------
    // Device Under Test (DUT)
    // --------------------------------------------------
    riscv_single_cycle_top dut (
        .clk   (clk),
        .reset (reset)
    );

    // --------------------------------------------------
    // Clock generation: 10 ns period
    // --------------------------------------------------
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // --------------------------------------------------
    // Main simulation
    // --------------------------------------------------
    initial begin
        reset  = 1'b1;
        steps  = 0;
        errors = 0;
        done   = 1'b0;

        $display("==============================================");
        $display("     RV32I SINGLE-CYCLE CPU SIMULATION");
        $display("==============================================");

        // Keep reset active for two falling edges
        repeat (2) @(negedge clk);

        // Release reset and allow combinational logic to settle
        reset = 1'b0;
        #1;

        $display("");
        $display("Starting program execution...");
        $display("");

        // ----------------------------------------------
        // Execute instructions until EBREAK or an error
        // ----------------------------------------------
        while ((done == 1'b0) && (steps < MAX_STEPS)) begin

            // Check whether the CPU has reached EBREAK
            if (dut.Halt === 1'b1) begin
                $display("");
                $display("EBREAK / HALT detected!");
                $display("Halt PC = 0x%08h", dut.pc);
                done = 1'b1;
            end

            // Check for an unknown instruction
            else if ((^dut.instruction) === 1'bx) begin
                $display("");
                $display("ERROR: Unknown instruction!");
                $display("PC = 0x%08h", dut.pc);
                $display("Instruction = 0x%08h", dut.instruction);

                errors = errors + 1;
                done = 1'b1;
            end

            // Display and execute the current instruction
            else begin
                $display(
                    "Step %0d: PC = 0x%08h | Instruction = 0x%08h",
                    steps + 1,
                    dut.pc,
                    dut.instruction
                );

                // Execute the instruction on the next rising edge
                @(posedge clk);
                #1;

                steps = steps + 1;
            end
        end

        // ----------------------------------------------
        // Maximum-step check
        // ----------------------------------------------
        if (steps >= MAX_STEPS && done == 1'b0) begin
            $display("");
            $display("ERROR: Maximum instruction limit reached.");
            $display("Check whether EBREAK is present in program.mem.");

            errors = errors + 1;
            done = 1'b1;
        end

        // Allow final register values to settle
        #1;

        // ----------------------------------------------
        // Display final register values
        // ----------------------------------------------
        $display("");
        $display("==============================================");
        $display("          FINAL REGISTER VALUES");
        $display("==============================================");

        for (i = 0; i < 32; i = i + 1) begin
            $display(
                "x%0d = 0x%08h (%0d)",
                i,
                dut.REGFILE.registers[i],
                dut.REGFILE.registers[i]
            );
        end

        // ----------------------------------------------
        // Summary
        // ----------------------------------------------
        $display("");
        $display("==============================================");
        $display("             SIMULATION SUMMARY");
        $display("==============================================");
        $display("Instructions executed = %0d", steps);
        $display("Errors                = %0d", errors);

        if (errors == 0 && done == 1'b1)
            $display("Simulation completed without detected errors.");
        else
            $display("Simulation requires further checking.");

        $display("==============================================");

        $finish;
    end

    // --------------------------------------------------
    // Optional waveform dump
    // --------------------------------------------------
    initial begin
        $dumpfile("riscv_cpu.vcd");
        $dumpvars(0, tb_riscv_single_cycle_top);
    end

endmodule

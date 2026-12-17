# Full Modular RV32I CPU

Open `riscv_single_cycle.xpr` in Vivado. Top module: `riscv_single_cycle_top`.

The RTL sources and simulation testbench are retained under `riscv_single_cycle.srcs/`. Check and update the absolute `$readmemh` path in `instruction_memory.v` to match your local `program.mem` before running simulation.

Recorded target part: `xc7vx485tffg1157-1` (from the recovered XPR).

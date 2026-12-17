# RV321 Project Overview

RV321 contains two independent RISC-V processor projects:

1. **Full modular RV32I CPU** — a single-cycle Verilog design with an external `program.mem` instruction image and a browser/Python/Tcl Vivado simulation workflow.
2. **RISC-V Lite Spartan-7** — a separate compact design with integrated instruction ROM, switch/LED I/O, a testbench, and preserved implementation artifacts.

The RV321 Assembler website converts assembly source into 32-bit instruction words. The Python bridge writes those words to the full CPU's memory file, and the Vivado Tcl listener requests a new simulation.

The Spartan-7 Lite project is not automatically programmed by this bridge. Its hardware demonstration recordings are preserved separately as project evidence.

For setup instructions, architecture details, screenshots, and video links, see the repository root `README.md`.

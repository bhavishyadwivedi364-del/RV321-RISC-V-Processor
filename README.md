# RV321 — RISC-V Processor & FPGA Project

**A modular RV32I single-cycle CPU, a separate Spartan-7 Lite implementation, and a browser-based RISC-V assembler connected to Vivado through Python and Tcl.**

RV321 brings together processor architecture, RTL design, instruction encoding, FPGA implementation, and hardware experimentation. This repository preserves both processor projects as separate designs and includes the assembler-to-Vivado workflow and physical FPGA demonstration videos.

\<p align="center">
&#x20; \<img src="docs/images/assembler_python_connected.png" alt="RV321 Assembler website connected to the local Python bridge" width="900">
\</p>

\<p align="center">
&#x20; \<b>Assembly → Machine Code → program.mem → Vivado Simulation\</b>
\</p>

---

## Project at a glance

| Component                   | Description                                                |
| --------------------------- | ---------------------------------------------------------- |
| **Full RV32I CPU**          | Modular 32-bit single-cycle processor written in Verilog   |
| **RISC-V Lite / Spartan-7** | Separate compact processor project with switch and LED I/O |
| **RV321 Assembler**         | Browser-based assembly-to-machine-code converter           |
| **Vivado integration**      | Local Python HTTP bridge and Vivado Tcl socket listener    |
| **Hardware evidence**       | Original recordings of physical FPGA board interaction     |

---

## RV321 Processor Overview & Microarchitecture

### 1. Processor Overview

The following infographic presents the RV321 single-cycle processor architecture, technical specifications, implemented Verilog modules, supported RV32I instruction formats, and key design features.

\<p align="center">
&#x20; \<img src="docs/images/rv321_processor_overview\.png" alt="RV321 Single-Cycle Processor Overview and Technical Specifications" width="100%">
\</p>

### 2. Single-Cycle RV32I CPU Microarchitecture

The microarchitecture diagram illustrates the processor datapath, control unit, register file, ALU, instruction memory, data memory, and next-PC selection logic.

\<p align="center">
&#x20; \<img src="docs/images/rv321_full_rv32i_microarchitecture.png" alt="RV321 Full RV32I Single-Cycle CPU Microarchitecture" width="100%">
\</p>

---

## Two separate processor implementations

These projects are intentionally kept independent. They target different FPGA parts and have different instruction-memory architectures.

### 1. Full modular RV32I single-cycle CPU

\<p align="center">
&#x20; \<img src="docs/images/vivado_tcl_listener.png" alt="Vivado Tcl Console with the RV321 bridge listener active" width="900">
\</p>

- **Top module:** `riscv_single_cycle_top`
- **Vivado project:** [`riscv_single_cycle.xpr`](projects/full_rv32i_cpu/riscv_single_cycle/riscv_single_cycle.xpr)
- **Target part recorded in project:** `xc7vx485tffg1157-1`
- **Architecture:** Modular datapath and control design
- **Instruction memory:** External `program.mem`
- **Verification source:** `tb_riscv_single_cycle_top.v`

The RTL is separated into modules for the program counter, instruction memory and decoder, main control, register file, immediate generator, ALU control, ALU, data memory, and multiplexing.

**Open it:** Open the `.xpr` file above in Vivado. Before simulation, inspect `instruction_memory.v` and make sure `$readmemh` points to the `program.mem` in your local checkout. The recovered design originally used a machine-specific Windows path.

### 2. RISC-V Lite — Spartan-7 implementation

\<p align="center">   \<img src="docs/images/hardware_board_video2.jpg" alt="FPGA board during the physical RISC-V Lite demonstration" width="760"> \</p>

- **Top module:** `riscv_lite_top`
- **Vivado project:** [`riscv_lite_spartan7.xpr`](projects/spartan7_lite/riscv_lite_spartan7.xpr)
- **Target part recorded in project:** `xc7s50csga324-1`
- **I/O:** Switch inputs and LED outputs
- **Verification source:** `tb_riscv_lite_top.v`
- **Implementation artifacts:** Bitstream and selected timing, utilization, DRC and power reports

This is a distinct, compact implementation. Its instruction ROM is integrated into the Lite RTL; it is not automatically updated by the external `program.mem` bridge used by the full modular CPU.

The repository includes the original physical hardware demonstration recordings. The videos document board interaction; see the media section below.

---

## RV321 Assembler

The integrated website is [`rv321_assembler_vivado.html`](assembler_vivado_bridge/rv321_assembler_vivado.html).

It provides:

- Assembly source editor
- RV32I instruction encoding and hexadecimal machine-code output
- Binary-field and label views
- Error display
- `program.mem` export
- Local connector test and Vivado simulation trigger

### Example program

```asm
.text
_start:
    addi x1, x0, 10
    addi x2, x0, 5
    add  x3, x1, x2
    sub  x4, x1, x2
    and  x5, x1, x2
    or   x6, x1, x2
```

Expected 32-bit machine-code words:

```text
00A00093
00500113
002081B3
40208233
0020F2B3
0020E333
```

The assembler's Vivado-send workflow adds an EBREAK word when required by the integrated version. Confirm the generated memory contents before running a new program.

---

## Website → Python → Vivado

\<p align="center">   \<img src="docs/images/assembler_python_connected.png" alt="Assembler showing a successful local Python connector test" width="900"> \</p>

The local integration uses two loopback-only connections:

```text
RV321 Assembler (browser)
        │ HTTP :8765
        ▼
Python connector (vivado_bridge.py)
        │ TCP :8766
        ▼
Vivado Tcl listener (vivado_gui_bridge.tcl)
        │
        ▼
Full modular CPU simulation
```

### Start the integration

**1. Start Python** from `assembler_vivado_bridge/`:

```powershell
py vivado_bridge.py --program-mem "C:\path\to\full_rv32i_cpu\program.mem"
```

Use the actual `program.mem` path from your local full modular CPU project. Keep the terminal open.

**2. Load the Tcl listener** in the Vivado Tcl Console while the full modular CPU project is open:

```tcl
source C:/path/to/your/checkout/assembler_vivado_bridge/vivado_gui_bridge.tcl
```

The console should report that the bridge is listening on `127.0.0.1:8766`.

**3. Open the website** in Edge or Chrome, assemble valid code, click **Test connection**, and then use **Update program.mem & Run Simulation**.

### Integration scope and verification notes

- The Python service listens on `127.0.0.1:8765`; the Tcl listener uses `127.0.0.1:8766`.
- The Python connector validates 8-digit hexadecimal words and backs up the existing memory file before replacing it.
- The Tcl listener asks Vivado to close the current simulation, launch it again, and run it.
- A successful website connection test confirms that the Python HTTP service is reachable. It does **not** independently confirm that the Tcl listener is active or that the simulation passed.
- The bridge targets the **full modular CPU only**. The Spartan-7 Lite design has a separate integrated instruction ROM.
- Review the simulation console and testbench result after every run. The Tcl command `run all` may not return for a testbench that has no `$finish` or other stopping condition.

---

## Vivado Processor Demonstration

The following recording showcases the RV321 processor development and verification workflow in AMD/Xilinx Vivado.

\<p align="center">   \<a href="docs/videos/rv321_vivado_hardware_demo.mp4">     \<img src="docs/images/rv321_processor_overview\.png" alt="RV321 Processor Vivado Demonstration" width="85%">   \</a> \</p>

[**▶ Watch RV321 Vivado Processor Demonstration (MP4)**](docs/videos/rv321_vivado_hardware_demo.mp4)

---

## Physical FPGA Demonstration

Three original videos supplied with the project are included in [`docs/hardware_videos/`](docs/hardware_videos/).

| Recording                | Preview | Video                                                  |
| ------------------------ | ------- | ------------------------------------------------------ |
| Hardware demonstration 1 |         | [Watch MP4](docs/hardware_videos/hardware_test_01.mp4) |
| Hardware demonstration 2 |         | [Watch MP4](docs/hardware_videos/hardware_test_02.mp4) |
| Hardware demonstration 3 |         | [Watch MP4](docs/hardware_videos/hardware_test_03.mp4) |

These recordings are included as project evidence. They show the FPGA board and user interaction with its switches, LEDs, and seven-segment displays. Refer to the videos for the complete sequence rather than inferring specific register values from a still frame.

---

## Repository structure

```text
RV321_RISC-V_Processor/
│
├── projects/
│   ├── full_rv32i_cpu/          # Modular single-cycle RV32I CPU
│   └── spartan7_lite/            # Separate Spartan-7 Lite design
│
├── assembler_vivado_bridge/
│   ├── rv321_assembler_vivado.html
│   ├── vivado_bridge.py
│   └── vivado_gui_bridge.tcl
│
├── examples/
│   ├── test_program.s
│   └── test_program.mem
│
└── docs/
    ├── images/
    │   ├── rv321_processor_overview.png
    │   ├── rv321_full_rv32i_microarchitecture.png
    │   ├── rv321_full_rv32i_microarchitecture.svg
    │   ├── hardware_board_video1.jpg
    │   ├── hardware_board_video2.jpg
    │   └── hardware_board_video3.jpg
    │
    ├── videos/
    │   └── rv321_vivado_hardware_demo.mp4
    │
    ├── hardware_videos/
    │   ├── hardware_test_01.mp4
    │   ├── hardware_test_02.mp4
    │   └── hardware_test_03.mp4
    │
    └── reports/
```

---

## Tools and technologies

- Verilog HDL
- RISC-V RV32I instruction set
- AMD/Xilinx Vivado
- FPGA synthesis, implementation and bitstream generation
- HTML, CSS and JavaScript
- Python
- Tcl
- Behavioral simulation and physical FPGA experimentation

---

## Getting started

1. Clone or download this repository.
2. Open the required Vivado `.xpr` project from its respective folder.
3. Check project-specific memory paths and FPGA part settings.
4. Run the relevant simulation or implementation flow.
5. For the full CPU, follow the assembler bridge setup above to load generated instructions into `program.mem`.

Vivado-generated caches and temporary run folders are excluded from this GitHub package. Vivado can regenerate them locally.

---

## Notes for contributors and reviewers

- Keep `full_rv32i_cpu` and `spartan7_lite` separate; they are not interchangeable project builds.
- Do not overwrite the original project files when experimenting. Use a branch or a backup.
- The included bitstream and implementation reports are preserved outputs from the supplied project archive; regenerate them if the RTL or constraints change.
- The project files are provided as recovered. Verify behavior in your own Vivado environment before relying on a particular build result.

---

\<p align="center">
&#x20; \<b>RV321 — Exploring processor design from assembly language to FPGA hardware.\</b>
\</p>

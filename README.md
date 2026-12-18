# RV321 – RISC-V Processor Design and FPGA Implementation

**A 32-bit RISC-V Processor Design, Verilog Implementation, FPGA Deployment, and Custom Assembler Integration**

RV321 is a digital processor design project focused on implementing and understanding the architecture of a 32-bit RISC-V processor based on the **RV32I instruction set architecture**. The project explores processor datapath design, control-unit implementation, instruction decoding, register-file operations, arithmetic and logical execution, memory interfacing, simulation, and FPGA-based hardware implementation.

The repository contains two separate processor implementations:

1. **Full Modular RV32I Single-Cycle Processor** – A modular Verilog implementation designed to demonstrate the complete organization and operation of a single-cycle RISC-V processor.
2. **RISC-V Lite – Spartan-7 FPGA Implementation** – A resource-conscious implementation developed for the Xilinx Spartan-7 FPGA and tested on physical FPGA hardware.

The project also includes **RV321 Assembler**, a browser-based assembly programming interface integrated with the full processor implementation through a Python–Tcl communication bridge. This allows assembly instructions to be converted into machine code and transferred to the processor's instruction-memory file for simulation and testing.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Project Highlights](#project-highlights)
- [Two Processor Implementations](#two-processor-implementations)
- [Processor Architecture](#processor-architecture)
- [RV321 Assembler](#rv321-assembler)
- [Vivado–Python–Tcl Integration](#vivadopythontcl-integration)
- [FPGA Hardware Implementation and Testing](#fpga-hardware-implementation-and-testing)
- [Project Gallery](#project-gallery)
- [Example Assembly Program](#example-assembly-program)
- [Repository Structure](#repository-structure)
- [Tools and Technologies](#tools-and-technologies)
- [Getting Started](#getting-started)
- [Implementation Notes](#implementation-notes)
- [Future Improvements](#future-improvements)

---

## Project Overview

The objective of RV321 is to explore the internal organization of a processor by designing and implementing a RISC-V-based architecture using Verilog HDL.

The processor follows the **single-cycle execution approach**, in which each supported instruction completes its execution within one clock cycle. The design is organized into functional hardware modules that collectively perform instruction fetching, decoding, execution, memory access, and register write-back.

The project focuses on understanding the interaction between the major processor components:

- Program Counter (PC)
- Instruction Memory
- Instruction Decoder
- Control Unit
- Register File
- Arithmetic Logic Unit (ALU)
- Immediate Generator
- Data Memory
- Branch and Jump Control
- Write-Back and Next-PC Selection Logic

The modular implementation provides a clear representation of the processor datapath and control signals, while the Spartan-7 version explores a more resource-conscious implementation suitable for a smaller FPGA device.

### Project Highlights

- 32-bit RISC-V processor based on the RV32I architecture.
- Modular Verilog HDL implementation of a single-cycle processor.
- Separate resource-conscious RISC-V Lite implementation.
- Instruction fetching, decoding, execution, and write-back datapath.
- Register-file and ALU-based instruction execution.
- Instruction-memory initialization using machine-code data.
- Vivado-based RTL simulation and FPGA design workflow.
- Custom browser-based RV321 Assembler.
- Python and Tcl-based communication bridge with Vivado.
- Spartan-7 FPGA implementation tested on physical hardware.
- Architecture diagrams, implementation photographs, and demonstration videos.

---

## Two Processor Implementations

The repository intentionally maintains two separate implementations. They are different design versions and should be explored independently.

### 1. Full Modular RV32I Single-Cycle Processor

This implementation represents the complete modular RV32I single-cycle processor design.

It is organized into separate Verilog modules to make the processor architecture easier to understand, simulate, debug, and extend.

**Project details**

| Parameter                  | Details                       |
| -------------------------- | ----------------------------- |
| Architecture               | RISC-V                        |
| ISA                        | RV32I                         |
| Processor organization     | Single-cycle                  |
| HDL                        | Verilog                       |
| FPGA design environment    | Xilinx Vivado                 |
| Target FPGA part           | `xc7vx485tffg1157-1`          |
| Top module                 | `riscv_single_cycle_top`      |
| Testbench                  | `tb_riscv_single_cycle_top.v` |
| Instruction initialization | External `program.mem` file   |

**Main design components**

The full modular implementation separates the processor into functional blocks, including:

- **Program Counter:** Maintains the address of the current instruction.
- **Instruction Memory:** Supplies instructions to the processor.
- **Instruction Decoder:** Extracts the opcode, register fields, function fields, and immediate-related information.
- **Control Unit:** Generates the control signals required for instruction execution.
- **Register File:** Stores and provides access to processor registers.
- **Immediate Generator:** Generates immediate values from instruction fields.
- **ALU:** Performs arithmetic and logical operations.
- **Data Memory:** Provides the data-memory interface.
- **Branch and Next-PC Logic:** Determines the next instruction address.
- **Write-Back Logic:** Selects the result to be written into the destination register.

**Instruction memory**

The design uses an external machine-code file to initialize instruction memory:

```verilog
$readmemh("program.mem", memory);
```

The instruction memory is declared as:

```verilog
reg [31:0] memory [0:255];
```

This arrangement allows different assembly programs to be tested by updating the machine-code file without changing the processor RTL.

**Simulation**

The processor is tested using the `tb_riscv_single_cycle_top` testbench. The testbench provides a clock and allows the processor's instruction execution and internal signals to be observed in Vivado simulation.

### 2. RISC-V Lite – Spartan-7 Implementation

The RISC-V Lite implementation is a separate, resource-conscious version developed for the **Xilinx Spartan-7 FPGA**.

This version explores processor implementation under FPGA resource constraints and demonstrates the processor on physical hardware.

**Project details**

| Parameter           | Details                    |
| ------------------- | -------------------------- |
| Architecture        | RISC-V                     |
| ISA basis           | RV32I                      |
| Implementation      | RISC-V Lite                |
| HDL                 | Verilog                    |
| FPGA                | Xilinx Spartan-7           |
| Target FPGA part    | `xc7s50csga324-1`          |
| Top module          | `riscv_lite_top`           |
| Instruction storage | Integrated instruction ROM |
| External interfaces | Switches and LEDs          |
| Hardware validation | Physical FPGA testing      |

**Implementation features**

- Separate Lite processor architecture.
- Designed for the resource limitations of the Spartan-7 FPGA.
- Integrated instruction ROM.
- Switch-based input interface.
- LED-based output interface.
- Vivado implementation and FPGA programming workflow.
- Physical hardware testing on the Spartan-7 board.

This implementation is maintained independently from the full modular processor. The two versions have different project configurations, target FPGA devices, and implementation structures.

---

## Processor Architecture

The full modular processor follows a single-cycle datapath organization. Each instruction passes through the required functional units, with control signals determining the operations performed by the datapath.

### Main Datapath Operations

**1. Instruction Fetch**

The Program Counter supplies the address of the instruction to be fetched from instruction memory.

**2. Instruction Decode**

The fetched instruction is separated into its constituent fields, including the opcode, source registers, destination register, function fields, and immediate information.

**3. Control Signal Generation**

The control unit interprets the instruction and generates the signals required to select the appropriate datapath operations.

**4. Register Read and Immediate Generation**

The register file provides the required source operands. The immediate generator constructs the immediate value according to the instruction format.

**5. Execute**

The ALU performs the required arithmetic or logical operation. Branch-related logic evaluates the relevant conditions when applicable.

**6. Memory Access**

Instructions requiring data-memory access use the data-memory interface.

**7. Write-Back**

The result is selected and written into the destination register when required.

**8. Next Instruction Selection**

The next Program Counter value is selected according to sequential execution or the relevant branch or jump condition.

### RV32I Instruction Formats

| Format | General purpose                                        |
| ------ | ------------------------------------------------------ |
| R-Type | Register-to-register arithmetic and logical operations |
| I-Type | Immediate arithmetic, logical, and load operations     |
| S-Type | Store operations                                       |
| B-Type | Conditional branch operations                          |
| U-Type | Upper immediate operations                             |
| J-Type | Jump operations                                        |

The exact supported instruction subset depends on the particular processor implementation.

---

## RV321 Assembler

The project includes **RV321 Assembler**, a browser-based interface developed to make assembly programming and processor testing more convenient.

Instead of manually converting assembly instructions into machine code, the assembler provides an interface for entering assembly programs and generating their corresponding machine-code representation.

### Main Workflow

1. Enter assembly instructions in the browser-based interface.
2. Convert the instructions into their corresponding machine-code representation.
3. Transfer the generated machine code through the Python bridge.
4. Use the Tcl bridge to communicate with the Vivado environment.
5. Update the instruction-memory file used by the full modular processor.
6. Run the processor simulation and observe the execution.

The assembler integration is intended for the **full modular RV32I processor**.

---

## Vivado–Python–Tcl Integration

A communication bridge connects the browser-based assembler interface with the Vivado environment.

The integration uses three main components.

### 1. Browser-Based Assembler

`rv321_assembler_vivado.html`

Provides the assembly programming interface and initiates the communication workflow.

### 2. Python Bridge

`vivado_bridge.py`

Acts as the communication layer between the assembler interface and the Vivado-side Tcl listener.

The Python bridge uses port `8765` for its HTTP interface.

### 3. Vivado Tcl Listener

`vivado_gui_bridge.tcl`

Runs within the Vivado Tcl environment and listens for communication from the Python bridge through port `8766`.

### Communication Flow

```text
       RV321 Assembler
       (HTML / JavaScript)
                |
                v
       Python Bridge
       Port: 8765
                |
                v
       Vivado Tcl Listener
       Port: 8766
                |
                v
           program.mem
                |
                v
       RV32I Instruction Memory
                |
                v
       Processor Simulation
```

### Starting the Python Bridge

Open a terminal in the `assembler_vivado_bridge` directory and run:

```bash
py vivado_bridge.py --program-mem "C:\path\to\full_rv32i_cpu\program.mem"
```

Replace the example path with the actual location of the `program.mem` file in your local repository.

### Starting the Tcl Listener

Open the Vivado Tcl Console and execute:

```tcl
source C:/path/to/your/checkout/assembler_vivado_bridge/vivado_gui_bridge.tcl
```

Replace the example path with the actual location of the Tcl script.

Once both components are running, the assembler can communicate with the Vivado-side bridge through the configured local ports.

---

## FPGA Hardware Implementation and Testing

The RISC-V Lite implementation was also tested on physical Spartan-7 FPGA hardware.

The hardware demonstration photographs and videos are included in this repository to document the physical implementation and testing.

The hardware demonstration material is organized separately from the full modular processor's Vivado simulation demonstration.

### Hardware Testing Documentation

- Photographs of the physical FPGA setup.
- Three original hardware demonstration recordings.
- A separate Vivado processor simulation video.
- Processor architecture demonstration video.
- Supporting architecture and project documentation.

---

## Project Gallery

This section presents the processor architecture, design documentation, assembler interface, Vivado integration, simulation workflow, and physical FPGA implementation.

### 1. RV321 Processor Overview

The project overview infographic presents the processor architecture, technical specifications, major design components, supported instruction formats, and key features.

\<p align="center">   \<img src="./docs/images/rv321_processor_overview\.png" alt="RV321 Processor Overview" width="100%"> \</p>

### 2. Full RV32I Single-Cycle Processor Microarchitecture

The microarchitecture diagram illustrates the complete modular processor datapath and the interaction between its major functional units.

\<p align="center">   \<img src="./docs/images/rv321_full_rv32i_microarchitecture.png" alt="RV321 Full RV32I Processor Microarchitecture" width="100%"> \</p>

### 3. RV321 Assembler Interface and Python Integration

The browser-based RV321 Assembler provides an interface for writing assembly instructions and generating the corresponding machine code.

The integration screenshot documents the assembler and Python communication workflow.

\<p align="center">   \<img src="./docs/images/assembler_python_connected.png" alt="RV321 Assembler and Python Bridge Integration" width="90%"> \</p>

### 4. Vivado Tcl Listener

The Tcl listener runs within the Vivado environment and receives communication from the Python bridge, enabling the assembler-to-Vivado workflow.

\<p align="center">
&#x20; \<img src="./docs/images/vivado_tcl_listener.png" alt="Vivado Tcl Listener" width="90%">
\</p>

### 5. RV321 Processor Architecture Demonstration Video

This video presents the internal architecture and organization of the RV321 RISC-V processor, complementing the architecture diagram and Verilog implementation.

\<p align="center">
&#x20; \<a href="./docs/videos/rv321_architecture_demo.mp4">
&#x20;   \<img src="./docs/images/rv321_full_rv32i_microarchitecture.png" alt="Watch RV321 Processor Architecture Demonstration" width="85%">
&#x20; \</a>
\</p>

\<p align="center">
&#x20; \*\*▶ \<a href="./docs/videos/rv321_architecture_demo.mp4">Watch RV321 Processor Architecture Demonstration (MP4)\</a>\*\*
\</p>

### 6. Vivado RTL Simulation Demonstration

This video demonstrates the full modular RV32I processor operating in the Xilinx Vivado simulation environment.

It provides a practical view of the processor simulation workflow and complements the RTL source code and microarchitecture documentation.

\<p align="center">
&#x20; \<a href="./docs/videos/rv321_vivado_hardware_demo.mp4">
&#x20;   \<img src="./docs/images/rv321_processor_overview\.png" alt="Watch RV321 Vivado Simulation Demonstration" width="85%">
&#x20; \</a>
\</p>

\<p align="center">
&#x20; \*\*▶ \<a href="./docs/videos/rv321_vivado_hardware_demo.mp4">Watch RV321 Vivado RTL Simulation Demonstration (MP4)\</a>\*\*
\</p>

### 7. Physical Spartan-7 FPGA Implementation

The following photographs document the physical FPGA setup and hardware testing of the RISC-V Lite processor.

\<table>
&#x20; \<tr>
&#x20;   \<td align="center">\<strong>Hardware Demonstration 1\</strong>\</td>
&#x20;   \<td align="center">\<strong>Hardware Demonstration 2\</strong>\</td>
&#x20;   \<td align="center">\<strong>Hardware Demonstration 3\</strong>\</td>
&#x20; \</tr>
&#x20; \<tr>
&#x20;   \<td align="center">
&#x20;     \<img src="./docs/images/hardware_board_video1.jpg" alt="Spartan-7 Hardware Setup 1" width="100%">
&#x20;   \</td>
&#x20;   \<td align="center">
&#x20;     \<img src="./docs/images/hardware_board_video2.jpg" alt="Spartan-7 Hardware Setup 2" width="100%">
&#x20;   \</td>
&#x20;   \<td align="center">
&#x20;     \<img src="./docs/images/hardware_board_video3.jpg" alt="Spartan-7 Hardware Setup 3" width="100%">
&#x20;   \</td>
&#x20; \</tr>
\</table>

### 8. Original Physical FPGA Hardware Demonstration Videos

The following recordings document the physical testing of the RISC-V Lite implementation on the Spartan-7 FPGA.

- [▶ Watch Physical Hardware Demonstration 1](./docs/hardware_videos/hardware_test_01.mp4)
- [▶ Watch Physical Hardware Demonstration 2](./docs/hardware_videos/hardware_test_02.mp4)
- [▶ Watch Physical Hardware Demonstration 3](./docs/hardware_videos/hardware_test_03.mp4)

---

## Example Assembly Program

The following example demonstrates basic arithmetic and logical operations using RV32I assembly instructions.

### Assembly Code

```asm
addi x1, x0, 10
addi x2, x0, 5

add  x3, x1, x2
sub  x4, x1, x2
and  x5, x1, x2
or   x6, x1, x2
```

### Corresponding Machine Code

| Assembly instruction | Machine code |
| -------------------- | ------------ |
| `addi x1, x0, 10`    | `00A00093`   |
| `addi x2, x0, 5`     | `00500113`   |
| `add x3, x1, x2`     | `002081B3`   |
| `sub x4, x1, x2`     | `40208233`   |
| `and x5, x1, x2`     | `0020F2B3`   |
| `or x6, x1, x2`      | `0020E333`   |

This example can be used to demonstrate register initialization, arithmetic execution, and logical operations.

---

## Repository Structure

The repository is organized to keep the two processor implementations, assembler integration, and documentation separate.

```text
RV321-RISC-V-Processor/
│
├── projects/
│   │
│   ├── full_rv32i_cpu/
│   │   └── riscv_single_cycle/
│   │       ├── riscv_single_cycle.xpr
│   │       ├── program.mem
│   │       └── [Verilog source files and simulation files]
│   │
│   └── spartan7_lite/
│       ├── riscv_lite_spartan7.xpr
│       └── [RISC-V Lite Verilog source files]
│
├── assembler_vivado_bridge/
│   ├── rv321_assembler_vivado.html
│   ├── vivado_bridge.py
│   └── vivado_gui_bridge.tcl
│
├── docs/
│   ├── images/
│   │   ├── rv321_processor_overview.png
│   │   ├── rv321_full_rv32i_microarchitecture.png
│   │   ├── rv321_full_rv32i_microarchitecture.svg
│   │   ├── hardware_board_video1.jpg
│   │   ├── hardware_board_video2.jpg
│   │   ├── hardware_board_video3.jpg
│   │   ├── assembler_python_connected.png
│   │   └── vivado_tcl_listener.png
│   │
│   ├── videos/
│   │   ├── rv321_architecture_demo.mp4
│   │   └── rv321_vivado_hardware_demo.mp4
│   │
│   ├── hardware_videos/
│   │   ├── hardware_test_01.mp4
│   │   ├── hardware_test_02.mp4
│   │   └── hardware_test_03.mp4
│   │
│   ├── reports/
│   │
│   └── PROJECT_OVERVIEW.md
│
└── README.md
```

*Note: The structure above summarizes the main repository directories and documented files. The bracketed entries represent source and simulation files within the respective Vivado projects.*

---

## Tools and Technologies

| Technology            | Purpose                                         |
| --------------------- | ----------------------------------------------- |
| Verilog HDL           | Processor RTL design                            |
| RISC-V RV32I          | Instruction set architecture                    |
| Xilinx Vivado         | RTL simulation and FPGA design                  |
| Spartan-7 FPGA        | Physical hardware implementation of RISC-V Lite |
| Python                | Communication bridge                            |
| Tcl                   | Vivado-side communication and automation        |
| HTML, CSS, JavaScript | Browser-based assembler interface               |
| Git and GitHub        | Version control and project documentation       |

---

## Getting Started

### Prerequisites

- Xilinx Vivado installed.
- Access to the relevant FPGA device or board for hardware testing.
- Python installed for assembler–Vivado integration.
- Git installed to clone the repository.

### Clone the Repository

```bash
git clone https://github.com/YOUR-USERNAME/RV321-RISC-V-Processor.git
```

Move into the repository:

```bash
cd RV321-RISC-V-Processor
```

### Open the Full Modular Processor

Navigate to:

```text
projects/full_rv32i_cpu/riscv_single_cycle/
```

Open:

```text
riscv_single_cycle.xpr
```

in Xilinx Vivado.

Select the appropriate simulation or implementation flow for the project.

### Open the Spartan-7 Lite Processor

Navigate to:

```text
projects/spartan7_lite/
```

Open:

```text
riscv_lite_spartan7.xpr
```

in Xilinx Vivado.

The Spartan-7 implementation is maintained separately from the full modular processor.

### Run the Assembler Integration

1. Open the Vivado project for the full modular processor.
2. Start the Python bridge.
3. Source the Tcl listener in the Vivado Tcl Console.
4. Open the browser-based assembler.
5. Enter the assembly program.
6. Generate the machine code and use the integration workflow.
7. Run the processor simulation.

Refer to the [Vivado–Python–Tcl Integration](#vivadopythontcl-integration) section for the commands and configuration.

---

## Implementation Notes

- The full modular RV32I processor and the Spartan-7 Lite processor are two separate implementations.
- Their Vivado project files and target FPGA configurations should be maintained independently.
- The full modular processor uses an external `program.mem` file for instruction-memory initialization.
- The Spartan-7 Lite implementation uses integrated instruction ROM.
- The assembler–Vivado bridge is intended for the full modular processor.
- The physical FPGA hardware demonstration material documents the Spartan-7 Lite implementation.
- The repository includes architecture documentation, simulation demonstrations, and practical hardware-testing material.

---

## Future Improvements

Potential directions for further development include:

- Expanding the supported RV32I instruction subset.
- Improving instruction and data-memory organization.
- Adding additional verification and testbench coverage.
- Enhancing assembler instruction support and error handling.
- Improving the processor debugging and execution-visualization interface.
- Exploring pipelined processor architecture.
- Evaluating FPGA resource utilization and timing performance.
- Extending the design toward more advanced RISC-V processor architectures.

---

## Acknowledgement

RV321 is a hands-on digital design project developed to explore processor architecture, RTL implementation, RISC-V instruction execution, FPGA development, and hardware–software integration.

The project combines processor design with a custom assembler workflow and physical FPGA experimentation, providing practical experience in digital system design and computer architecture.

**RV321 – Understanding Processor Architecture Through Design, Simulation, and Hardware Implementation.**

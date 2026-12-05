<div align="center">

# RISCV-SoC — RV32I Processor & System-on-Chip

### Single-Cycle · Multi-Cycle · 5-Stage Pipeline · L1 Caches & Peripherals · Zynq-7020 FPGA · Cadence ASIC PnR

<p>
  <img src="https://img.shields.io/badge/ISA-RV32I%20Subset-2563eb?style=for-the-badge" alt="RV32I Subset">
  <img src="https://img.shields.io/badge/RTL-Verilog%20HDL-0f766e?style=for-the-badge" alt="Verilog HDL">
  <img src="https://img.shields.io/badge/FPGA-Zynq--7020%20%7C%20Vivado-e11d48?style=for-the-badge" alt="Zynq-7020 Vivado">
  <img src="https://img.shields.io/badge/ASIC-Cadence%20Innovus%2021.15-7c3aed?style=for-the-badge" alt="Cadence Innovus">
</p>

**End-to-end Verilog hardware design of an RV32I RISC-V SoC — from Single-Cycle and Multi-Cycle baselines to a hazard-free 5-Stage Pipelined Core with L1 I/D-Caches, UART/GPIO MMIO, Vivado FPGA routing, and Cadence 45nm RTL-to-GDSII physical design.**

[Overview](#project-overview) ·
[Architecture](#system-architecture) ·
[Benchmarks](#microarchitecture--benchmark-comparison) ·
[FPGA Results](#fpga-implementation-vivado) ·
[ASIC PnR](#asic-physical-design-cadence-innovus) ·
[Roadmap](#future-improvements--target-soc-roadmap)

<br/>

<table>
  <tr>
    <td align="center"><strong>20</strong><br/><sub>RV32I Instructions</sub></td>
    <td align="center"><strong>5 Stages</strong><br/><sub>IF · ID · EX · MEM · WB</sub></td>
    <td align="center"><strong>+0.856 ns</strong><br/><sub>FPGA WNS @ 50 MHz</sub></td>
    <td align="center"><strong>+1.188 ns</strong><br/><sub>ASIC WNS @ 100 MHz</sub></td>
  </tr>
</table>

</div>

> [!IMPORTANT]
> **Verified Status:** All RTL variants pass unified `sum(1..100) = 5050` verification. The Vivado FPGA flow is fully **Routed** on Zynq-7020 (`7z020-clg484`, `-1`) with positive slack (`+0.856 ns`), and the Cadence Innovus 45nm ASIC flow is **Routed** to GDSII (`pipe_cpu_pnr.gds`) with **0 DRC violations**, clean connectivity, and `+1.188 ns` post-route setup slack.

---

## Explore the Project

| | | |
|:---:|:---:|:---:|
| [Project Overview](#project-overview) | [Project Objectives](#project-objectives) | [System Architecture](#system-architecture) |
| [ISA & Memory Map](#supported-rv32i-subset--soc-memory-map) | [Benchmarks](#microarchitecture--benchmark-comparison) | [Vivado FPGA Flow](#fpga-implementation-vivado) |
| [Cadence ASIC PnR](#asic-physical-design-cadence-innovus) | [Repository Map](#repository-structure) | [Future Improvements](#future-improvements--target-soc-roadmap) |

<details>
<summary><strong>Full Table of Contents</strong></summary>

- [Project Overview](#project-overview)
- [Project Objectives](#project-objectives)
- [System Architecture](#system-architecture)
- [Supported RV32I Subset & SoC Memory Map](#supported-rv32i-subset--soc-memory-map)
- [Microarchitecture & Benchmark Comparison](#microarchitecture--benchmark-comparison)
- [FPGA Implementation (Vivado)](#fpga-implementation-vivado)
- [ASIC Physical Design (Cadence Innovus)](#asic-physical-design-cadence-innovus)
- [Repository Structure](#repository-structure)
- [Implementation Checklists](#implementation-checklists)
- [Engineering Notes](#engineering-notes)
- [Future Improvements — Target SoC Roadmap](#future-improvements--target-soc-roadmap)
- [Acknowledgements](#acknowledgements)

</details>

---

## Project Overview

This repository captures a complete **digital processor and SoC engineering progression** in synthesizable Verilog HDL. Rather than jumping straight into a single final design, the project systematically compares **Single-Cycle**, **Multi-Cycle**, **5-Stage Pipelined**, and **L1-Cached SoC** architectures on the same workload before closing timing on both **FPGA** and **ASIC** targets.

### Project at a Glance

| Item | Details |
|---|---|
| **Architecture** | RISC-V RV32I Subset (20 instructions) |
| **Core Progression** | Single-Cycle (`sc_computer`) → Multi-Cycle (`mc_computer`) → 5-Stage Pipeline (`pl_computer`) → Cached SoC |
| **Hazard Control** | EX/MEM & MEM/WB forwarding (`fwda`, `fwdb`), load-use stall (`wpcir`), branch flush (`cancel`) |
| **Memory Hierarchy** | 128 B I-ROM / D-RAM + 32 B Direct-Mapped L1 I-Cache & Write-Through D-Cache |
| **On-Chip Peripherals** | Memory-mapped **UART TX** (`8N1`, 9600/19200 baud) and **8-bit GPIO** (`out`, `dir`, `in`) |
| **FPGA Toolchain & Target** | AMD/Xilinx Vivado v2025.1 · Zynq-7020 (`7z020-clg484`, speed `-1`) @ 50 MHz |
| **ASIC Toolchain & Node** | Cadence Innovus 21.15-s110_1 · 45nm (`gsclib045` `fast`/`slow_vdd1v0`) @ 100 MHz |
| **Physical Design Signoff** | Routed GDSII (`pipe_cpu_pnr.gds`), 0 DRC violations, 0 connectivity issues |

---

## Project Objectives

1. **Design Clean Baseline Cores:** Build functional Single-Cycle and FSM Multi-Cycle RV32I CPUs (`01_RISCV_Without_Pipeline`).
2. **Eliminate Critical-Path Bottlenecks:** Partition execution into a 5-stage pipeline (`IF → ID → EX → MEM → WB`) with complete forwarding and stall interlocks (`02_RISCV_With_Pipeline`).
3. **Integrate Memory & MMIO Peripherals:** Add direct-mapped L1 I-Cache and D-Cache with backing latency handling and uncached MMIO bypass for UART & GPIO (`03_RISCV_With_Caches`).
4. **Verify Equivalency Across All Cores:** Benchmark every microarchitecture on an identical RV32I summation program (`same_tb`).
5. **Close Timing on Silicon Targets:** Take the pipelined CPU through Xilinx Vivado FPGA Place-and-Route (`04_Vivado_Project`) and Cadence Innovus RTL-to-GDSII ASIC physical design (`05_Cadence_Project`).

---

## System Architecture

<sub>[↑ Back to top](#riscv-soc--rv32i-processor--system-on-chip)</sub>

<div align="center">
  <img src="03_RISCV_With_Caches/riscv_32b_cache_128b_mem/docs/riscv_pipeline_block_diagram.png" alt="RISC-V 5-Stage Pipelined SoC Block Diagram" width="780"/>
  <br/>
  <sub><em>5-stage pipelined RV32I SoC featuring L1 I-Cache, write-through D-Cache, address decoder, UART TX, and GPIO controller.</em></sub>
</div>

### Key Architectural Blocks

- **5-Stage Datapath (`pl_stage_if` → `id` → `exe` → `mem` → `wb`):** Decoupled by pipeline registers (`pl_reg_pc`, `pl_reg_ir`, `pl_reg_de`, `pl_reg_em`, `pl_reg_mw`).
- **Hazard & Forwarding Unit (`pl_control_unit`):** Forwards ALU/MEM results (`fwda`, `fwdb`), inserts bubbles on `lw` hazards (`wpcir`), and squashes sequential fetches (`cancel`) on taken branches/jumps.
- **L1 Cache Subsystem (`i_cache`, `d_cache`):** Direct-mapped `8 × 1-word` (32 B) caches with multi-cycle backing store latency (`I_LAT = 3`, `RAM_LAT = 3`) and automatic MMIO bypass to peripherals.

---

## Supported RV32I Subset & SoC Memory Map

<sub>[↑ Back to top](#riscv-soc--rv32i-processor--system-on-chip)</sub>

### Implemented Instruction Set (20 Instructions)

| Instruction Class | Supported Mnemonics | Execution / Hazard Notes |
|---|---|---|
| **R-Type ALU** | `add`, `sub`, `slt`, `xor`, `or`, `and` | Full EX/MEM and MEM/WB data forwarding |
| **I-Type & Shifts** | `addi`, `xori`, `ori`, `andi`, `slli`, `srli`, `srai`, `lw`, `jalr` | Automatic 1-cycle load-use interlock (`wpcir`) after `lw` |
| **S-Type Store** | `sw` | Write-through to D-Cache/RAM; bypasses cache for MMIO |
| **B-Type Branch** | `beq`, `bne` | Early comparison in Decode stage with branch flush (`cancel`) |
| **U / J-Type** | `lui`, `jal` | `jal` writes `PC + 4` to link register via `call` |

### Pipelined SoC Memory Map

| Address Range | Peripheral / Memory | Behavior |
|---|---|---|
| `0x0000_0000` – `4×2^DMEM_ADDR_BITS - 1` | Data RAM (`128 B` default) | Cached (Direct-Mapped, Write-Through, No-Write-Allocate) |
| `0x1000_0000` | UART TX Data (`8N1`) | Uncached MMIO (Write transmit byte) |
| `0x1000_0004` | UART TX Status (`busy`) | Uncached MMIO (Read busy flag) |
| `0x1000_0010` / `0x1000_0014` / `0x1000_0018` | GPIO Out / Direction / In | Uncached MMIO (2-FF synchronized input pins) |

---

## Microarchitecture & Benchmark Comparison

<sub>[↑ Back to top](#riscv-soc--rv32i-processor--system-on-chip)</sub>

Every processor variant executes the exact same 11-instruction RV32I program (`sum(1..100) = 5050 = 0x000013BA`, saved to register `x7` and data memory `0x40`) under `same_tb/`:

| Core Variant | Architecture | Memory & Cache | Cycles (`sum 1..100`) | Top Module |
|---|---|---|---:|---|
| [Single-Cycle](./01_RISCV_Without_Pipeline/single_cycle/README.md) | 1-stage combinational | 128 B I-ROM, 128 B D-RAM | **505** | `sc_computer` |
| [Multi-Cycle](./01_RISCV_Without_Pipeline/multi_cycle/README.md) | FSM shared-memory | 128 B unified RAM | **1,818** | `mc_computer` |
| [Pipeline (Core Only)](./02_RISCV_With_Pipeline/pipeline_without_peripherals/README.md) | 5-stage (IF/ID/EX/MEM/WB) | 128 B I-ROM, 128 B D-RAM | **606** | `pl_computer` |
| [Pipeline + Peripherals](./02_RISCV_With_Pipeline/pipeline_with_peripherals/README.md) | 5-stage + MMIO (UART/GPIO) | 128 B I-ROM, 128 B D-RAM | **606** | `pl_computer` |
| [Pipeline + L1 Caches](./03_RISCV_With_Caches/riscv_32b_cache_128b_mem/README.md) | 5-stage + MMIO + L1 Caches | 32 B I-Cache, 32 B D-Cache, 128 B mem | **640** | `pl_computer` |

> [!NOTE]
> **Pipeline Cycle vs. Clock Frequency Tradeoff:** On a tight 100-iteration loop, each taken `jal x0, loop` incurs a 1-cycle branch flush penalty (`606` cycles vs. `505` in single-cycle). Breaking the critical path across 5 balanced stages enables **50–100 MHz** clock operation on FPGA/ASIC hardware.

---

## FPGA Implementation (Vivado)

<sub>[↑ Back to top](#riscv-soc--rv32i-processor--system-on-chip)</sub>

Targeted and routed in **AMD/Xilinx Vivado v2025.1** on a **Zynq-7020 (`7z020-clg484`, `-1`)** device (`04_Vivado_Project/riscv_demo/`):

| Resource / Timing Metric | Used / Value | Available / Constraint | Utilization / Margin |
|---|---:|---:|---:|
| **Slice LUTs** | `2,091` | `53,200` | `3.93%` |
| **Slice Registers (FFs)** | `2,533` | `106,400` | `2.38%` |
| **Block RAM Tiles** | `0` | `140` | `0.00%` (distributed LUT-RAM) |
| **DSPs** | `0` | `220` | `0.00%` |
| **Bonded IOBs** | `27` | `200` | `13.50%` |
| **Clock (`clk_50_raw`)** | `50 MHz` | `20.000 ns` period | **WNS = +0.856 ns** (Routed) |

---

## ASIC Physical Design (Cadence Innovus)

<sub>[↑ Back to top](#riscv-soc--rv32i-processor--system-on-chip)</sub>

Full RTL-to-GDSII physical design for **`pipe_cpu`** completed in **Cadence Innovus 21.15-s110_1** targeting the **45nm (`gsclib045`)** standard-cell library (`05_Cadence_Project/124ec0022_proj/`):

| Signoff Metric | Reported Value | Report Source |
|---|---|---|
| **Design Status** | `Routed` (`14,541` total instances, `0` macros) | `reports/10_summary.rpt` |
| **Logic Area** | `28,291.950 µm²` (`7,581` logic instances) | `reports/06_area.rpt` |
| **Post-Route Setup Timing (`100 MHz`)** | **WNS = +1.188 ns** (`+2.361 ns` reg2reg) | `timingReports/pipe_cpu_postRoute.summary.gz` |
| **DRC Check** | `No DRC violations were found` | `reports/03_verify_drc_pre_eco.rpt` |
| **Connectivity Check** | `Found no problems or warnings.` | `reports/04_verify_connectivity.rpt` |
| **GDSII Deliverable** | `pipe_cpu_pnr.gds` (+ DEF / SDF / post-PnR Verilog) | `synthesis/outputs/` |

### Physical Design Layout Progression

| Floorplan | Power Plan | Placement (Physical) |
|:---:|:---:|:---:|
| ![Floorplan](05_Cadence_Project/124ec0022_proj/synthesis/screenshots/01_floorplan.png) | ![Power Plan](05_Cadence_Project/124ec0022_proj/synthesis/screenshots/02_powerplan.png) | ![Placement Physical](05_Cadence_Project/124ec0022_proj/synthesis/screenshots/03_placement_physical.png) |

| Placement (Amoeba) | Clock Tree Synthesis (CTS) | Final Routed Chip |
|:---:|:---:|:---:|
| ![Placement Amoeba](05_Cadence_Project/124ec0022_proj/synthesis/screenshots/03_placement_amoeba.png) | ![CTS](05_Cadence_Project/124ec0022_proj/synthesis/screenshots/04_cts.png) | ![Final Routed](05_Cadence_Project/124ec0022_proj/synthesis/screenshots/05_routed.png) |

---

## Repository Structure

<sub>[↑ Back to top](#riscv-soc--rv32i-processor--system-on-chip)</sub>

| Folder | Focus | Key Deliverables | Details |
|---|---|---|---|
| `01_RISCV_Without_Pipeline` | Baseline Cores | Single-cycle (`sc_computer`), Multi-cycle (`mc_computer`), `same_tb` | [Browse](./01_RISCV_Without_Pipeline/README.md) |
| `02_RISCV_With_Pipeline` | 5-Stage Pipeline | Cacheless pipeline core, UART TX & GPIO SoC, `same_tb` | [Browse](./02_RISCV_With_Pipeline/README.md) |
| `03_RISCV_With_Caches` | Cached SoC | 32 B L1 I-Cache & D-Cache (`8×1W`), UART TX, GPIO, `same_tb` | [Browse](./03_RISCV_With_Caches/README.md) |
| `04_Vivado_Project` | FPGA Flow | `RISCV_DEMO.xpr`, XDC constraints, routed utilization & timing reports | [Browse](./04_Vivado_Project/README.md) |
| `05_Cadence_Project` | ASIC Flow | Innovus floorplan, CTS, P&R (`pipe_cpu_pnr.gds`), signoff reports & visuals | [Browse](./05_Cadence_Project/README.md) |
| `06_Documentation` | Reports & Papers | Architecture docs, SkyWater report & research paper PDFs | [Browse](./06_Documentation/README.md) |

---

## Implementation Checklists

<details>
<summary><strong>Vivado / FPGA Implementation Checklist</strong></summary>

- [x] Select target Zynq-7020 device (`7z020-clg484`, speed `-1`).
- [x] Add `pipe_cpu.v` RTL and `riscv_1_demo.mem` initialization image.
- [x] Apply pin and `50 MHz` (`20.0 ns`) clock constraints (`pipe_cpu_constraints.xdc`).
- [x] Complete synthesis and routed implementation (`WNS = +0.856 ns`, `2,091` LUTs, `2,533` FFs).

</details>

<details>
<summary><strong>Cadence Innovus ASIC Physical Design Checklist</strong></summary>

- [x] Load `45nm` standard-cell libraries (`gsclib045` fast/slow `.lib` and `.lef`) and `10.0 ns` MMMC constraints.
- [x] Complete floorplanning and power distribution network (`01_floorplan`, `02_powerplan`).
- [x] Perform standard-cell placement and Clock Tree Synthesis (`03_placement`, `04_cts`).
- [x] Route design (`14,541` cells, `+1.188 ns` post-route WNS) and pass DRC & connectivity (`0` violations).
- [x] Export final `pipe_cpu_pnr.gds`, `.def`, `.sdf`, and post-PnR Verilog netlist.

</details>

---

## Engineering Notes

- **Combinational Memory Reads:** Both `pl_instr_mem` and `pl_dmem` perform combinational reads, mapping cleanly to distributed LUT-RAM on FPGA (`0` BRAM tiles consumed in `top_utilization_placed.rpt`).
- **Load-Use Interlock Safety:** The decode slot during a `wpcir = 0` stall is held inert so stale operands cannot falsely latch a branch flush (`cancel`).
- **Uncached Peripheral Bypass:** `address_decoder` routes `0x1000_0000`–`0x1000_0018` directly around `d_cache` so UART/GPIO MMIO stores assert `p_ready` without polluting cache lines.

---

## Future Improvements — Target SoC Roadmap

<sub>[↑ Back to top](#riscv-soc--rv32i-processor--system-on-chip)</sub>

Planned next-stage expansion builds directly on the existing 5-stage `pl_computer` core, L1 caches, and UART/GPIO peripherals to form a bus-based embedded microcontroller SoC:

| Upgrade Area | Planned Additions | Key Capabilities |
|---|---|---|
| **CSR & Trap Unit** | `mstatus`, `mie`, `mip`, `mtvec`, `mepc`, `mcause`, `mret` | Machine-mode CSR instructions, external interrupts (`meip`), timer interrupts (`mtip`), and trap return |
| **On-Chip Bus Fabric** | **AXI4-Lite Interconnect**, I/D-side adapters, **AXI-to-APB4 Bridge** | Multi-master round-robin arbitration, address decoding, and `DECERR` response handling |
| **Cache Coherency** | `dc_invalidate` input on L1 D-Cache | Hardware D-Cache invalidation triggered automatically upon DMA completion |
| **DMA Controller** | 2nd AXI4-Lite Master (`0x1000_0040`–`0x1000_0053`) | Memory-to-memory & peripheral (`dma_req` from UART/SPI) block transfers with `SRC`/`DST`/`LEN`/`CTRL`/`STATUS` registers and `dma_irq` |
| **APB4 Peripherals** | **SPI Master** (`0x1000_0020`), **Timer** (`0x1000_0030`), **IRQ Ctrl** (`0x1000_0060`) | Mode-0 SPI TX/RX (`SCLK`/`MOSI`/`MISO`/`CS`), `mtime`/`mtimecmp` timer ticks, and pending/enable IRQ aggregation |
| **Memory & Clocking** | `4 KB` (`1024 × 32`) I-ROM / D-RAM + MMCM & reset synchronizer | Larger program/data capacity (128-line I-Cache) and glitch-free FPGA clock/reset distribution |

---

## Acknowledgements

Implemented using **Icarus Verilog** for RTL simulation, **AMD/Xilinx Vivado v2025.1** for Zynq-7020 FPGA synthesis/implementation, and **Cadence Innovus 21.15** (`gsclib045`) for ASIC physical design exploration.

---

<div align="center">

**Built with Verilog RTL · Zynq-7020 · AMD/Xilinx Vivado · Cadence Innovus**

<sub>All architecture diagrams, utilization metrics, and PnR screenshots are embedded using repository-relative paths.</sub>

</div>

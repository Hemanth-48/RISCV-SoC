<div align="center">

# RISCV-SoC — RV32I Processor Architectures, FPGA & ASIC Implementation

**End-to-end Verilog HDL progression from Single-Cycle and Multi-Cycle RV32I cores to a 5-Stage Pipelined SoC with L1 I/D-Caches, UART & GPIO peripherals, Xilinx Vivado FPGA routing, and Cadence Innovus RTL-to-GDSII physical design.**

![ISA](https://img.shields.io/badge/ISA-RV32I%20Subset-blue?style=flat-square)
![HDL](https://img.shields.io/badge/HDL-Verilog-orange?style=flat-square)
![FPGA](https://img.shields.io/badge/FPGA-Vivado%202025.1%20%7C%20Zynq--7020-red?style=flat-square)
![ASIC](https://img.shields.io/badge/ASIC-Cadence%20Innovus%2021.15-purple?style=flat-square)
![Status](https://img.shields.io/badge/Timing-Closed-brightgreen?style=flat-square)

<br/>

<img src="03_RISCV_With_Caches/riscv_32b_cache_128b_mem/docs/riscv_pipeline_block_diagram.png" alt="RISC-V 5-Stage Pipelined SoC Block Diagram" width="780"/>

</div>

---

## Overview

This repository organizes a complete RTL hardware engineering workflow across **six structured stages**:
1. **Baseline CPUs (`01_RISCV_Without_Pipeline`):** Single-cycle (`sc_computer`) and FSM-driven multi-cycle (`mc_computer`) cores.
2. **Pipelined Cores (`02_RISCV_With_Pipeline`):** 5-stage (`IF → ID → EX → MEM → WB`) RV32I CPU (`pl_computer`) with forwarding/hazard control, plus an MMIO SoC integrating UART TX and GPIO.
3. **Cached SoC (`03_RISCV_With_Caches`):** Direct-mapped L1 Instruction Cache (`i_cache`) and write-through Data Cache (`d_cache`) with configurable memory latency and peripheral bypass.
4. **FPGA Implementation (`04_Vivado_Project`):** Complete Xilinx Vivado 2025.1 project targeting Zynq-7020 (`7z020-clg484`).
5. **ASIC Physical Design (`05_Cadence_Project`):** Complete Cadence Innovus 21.15 RTL-to-GDSII flow (`pipe_cpu_pnr.gds`).
6. **Documentation (`06_Documentation`):** Technical reports, architecture specifications, and reference literature.

---

## Repository Directory Map

| Folder | Focus | Key Deliverables | Details |
|---|---|---|---|
| `01_RISCV_Without_Pipeline` | Baseline Cores | Single-cycle (`sc_computer`), Multi-cycle (`mc_computer`), `same_tb` | [Browse](./01_RISCV_Without_Pipeline/README.md) |
| `02_RISCV_With_Pipeline` | 5-Stage Pipeline | Cacheless pipeline core, UART TX & GPIO SoC, `same_tb` | [Browse](./02_RISCV_With_Pipeline/README.md) |
| `03_RISCV_With_Caches` | Cached SoC | 32 B L1 I-Cache & D-Cache (`8×1W`), UART TX, GPIO, `same_tb` | [Browse](./03_RISCV_With_Caches/README.md) |
| `04_Vivado_Project` | FPGA Flow | `RISCV_DEMO.xpr`, XDC constraints & routed timing reports | [Browse](./04_Vivado_Project/README.md) |
| `05_Cadence_Project` | ASIC Flow | Innovus floorplan, CTS, P&R (`pipe_cpu_pnr.gds`), signoff reports | [Browse](./05_Cadence_Project/README.md) |
| `06_Documentation` | Reports & Papers | Architecture docs, SkyWater report & research paper PDFs | [Browse](./06_Documentation/README.md) |

---

## Supported RV32I Subset & SoC Memory Map

### Implemented Instruction Set (20 Instructions)
| Type | Mnemonics | Notes |
|---|---|---|
| **R-Type** | `add`, `sub`, `slt`, `xor`, `or`, `and` | Full EX/MEM and MEM/WB forwarding (`fwda`, `fwdb`) |
| **I-Type & Shifts** | `addi`, `xori`, `ori`, `andi`, `slli`, `srli`, `srai`, `lw`, `jalr` | Load-use interlock (`wpcir`) stalls dependent instructions automatically |
| **S-Type** | `sw` | Supports cached RAM writes and uncached MMIO writes |
| **B-Type** | `beq`, `bne` | Early resolution in Decode stage with branch flush (`cancel`) |
| **U / J-Type** | `lui`, `jal` | `jal` writes `PC + 4` to link register (`call` control signal) |

### Pipelined SoC Memory Map
| Address Range | Target | Access |
|---|---|---|
| `0x0000_0000` – `4×2^DMEM_ADDR_BITS - 1` | Data RAM (`128 B` default) | Cached (Write-Through, No-Write-Allocate) |
| `0x1000_0000` | UART TX Data (`8N1`) | Uncached MMIO (Write) |
| `0x1000_0004` | UART TX Busy Status | Uncached MMIO (Read) |
| `0x1000_0010` / `0x1000_0014` / `0x1000_0018` | GPIO Out / Direction / In | Uncached MMIO (2-FF synchronized input) |

---

## Microarchitecture & Benchmark Comparison

All cores were verified against the exact same 11-instruction RV32I program (`sum(1..100) = 5050 = 0x000013BA`, written to register `x7` and memory address `0x40`) via `same_tb/`:

| Core Variant | Architecture | Memory & Cache | Cycles (`sum 1..100`) | Top Module |
|---|---|---|---:|---|
| [Single-Cycle](./01_RISCV_Without_Pipeline/single_cycle/README.md) | 1-stage combinational | 128 B I-ROM, 128 B D-RAM | **505** | `sc_computer` |
| [Multi-Cycle](./01_RISCV_Without_Pipeline/multi_cycle/README.md) | FSM shared-memory | 128 B unified RAM | **1,818** | `mc_computer` |
| [Pipeline (Core Only)](./02_RISCV_With_Pipeline/pipeline_without_peripherals/README.md) | 5-stage (IF/ID/EX/MEM/WB) | 128 B I-ROM, 128 B D-RAM | **606** | `pl_computer` |
| [Pipeline + Peripherals](./02_RISCV_With_Pipeline/pipeline_with_peripherals/README.md) | 5-stage + MMIO (UART/GPIO) | 128 B I-ROM, 128 B D-RAM | **606** | `pl_computer` |
| [Pipeline + L1 Caches](./03_RISCV_With_Caches/riscv_32b_cache_128b_mem/README.md) | 5-stage + MMIO + L1 Caches | 32 B I-Cache, 32 B D-Cache, 128 B mem | **640** | `pl_computer` |

> **Architecture Tradeoff Note:** In a tight 100-iteration loop, the 5-stage pipeline executes more raw cycles (`606` vs. `505`) because each taken `jal x0, loop` incurs a 1-cycle fetch flush. However, splitting combinational logic across 5 balanced stages cuts the critical path and enables **50–100 MHz** clock operation on FPGA/ASIC.

---

## Hardware Implementation (FPGA & ASIC)

| Target Flow | Tool & Device / Library | Top Module | Clock Target | Worst Negative Slack (WNS) | Scale / Status |
|---|---|---|---|---:|---|
| **FPGA** | Xilinx Vivado v2025.1 (`7z020-clg484`, `-1`) | `top` | 50 MHz (`20.0 ns`) | **+0.856 ns** | Routed (`pipe_cpu.v`) |
| **ASIC** | Cadence Innovus 21.15 (`gsclib045`) | `pipe_cpu` | 100 MHz (`10.0 ns`) | **+1.188 ns** (`+2.361 ns` reg2reg) | Routed (`14,541` std cells, GDSII) |

### Cadence Innovus Physical Layout Progression

| Floorplan | Power Plan | Final Routed Chip |
|---|---|---|
| ![Floorplan](05_Cadence_Project/124ec0022_proj/synthesis/screenshots/01_floorplan.png) | ![Powerplan](05_Cadence_Project/124ec0022_proj/synthesis/screenshots/02_powerplan.png) | ![Routed](05_Cadence_Project/124ec0022_proj/synthesis/screenshots/05_routed.png) |

---

## Future Improvements — Target SoC Roadmap

Planned next-stage expansion builds directly on the existing 5-stage `pl_computer` core, L1 caches, and UART/GPIO peripherals to form a bus-based embedded SoC:

| Upgrade Area | Planned Additions | Key Capabilities |
|---|---|---|
| **CSR & Trap Unit** | `mstatus`, `mie`, `mip`, `mtvec`, `mepc`, `mcause`, `mret` | Machine-mode CSR instructions, external interrupts (`meip`), timer interrupts (`mtip`), and trap return |
| **On-Chip Bus Fabric** | **AXI4-Lite Interconnect**, I/D-side adapters, **AXI-to-APB4 Bridge** | Multi-master round-robin arbitration, address decoding, and `DECERR` response handling |
| **Cache Coherency** | `dc_invalidate` input on L1 D-Cache | Hardware D-Cache invalidation triggered automatically upon DMA completion |
| **DMA Controller** | 2nd AXI4-Lite Master (`0x1000_0040`–`0x1000_0053`) | Memory-to-memory & peripheral (`dma_req` from UART/SPI) block transfers with `SRC`/`DST`/`LEN`/`CTRL`/`STATUS` registers and `dma_irq` |
| **APB4 Peripherals** | **SPI Master** (`0x1000_0020`), **Timer** (`0x1000_0030`), **IRQ Ctrl** (`0x1000_0060`) | Mode-0 SPI TX/RX (`SCLK`/`MOSI`/`MISO`/`CS`), `mtime`/`mtimecmp` timer ticks, and pending/enable IRQ aggregation |
| **Memory & Clocking** | `4 KB` (`1024 × 32`) I-ROM / D-RAM + MMCM & reset synchronizer | Larger program/data capacity (128-line I-Cache) and glitch-free FPGA clock/reset distribution |

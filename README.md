# RISCV-SoC — RV32I Processor Architectures, FPGA & ASIC Implementation

A complete, end-to-end **RV32I RISC-V processor and SoC project** progressing from foundational **Single-Cycle** and **Multi-Cycle** CPUs to a **5-Stage Pipelined Processor** with forwarding, hazard detection, **L1 I/D-Caches**, **UART & GPIO peripherals**, **Xilinx Vivado FPGA** implementation, and **Cadence Innovus RTL-to-GDSII** ASIC physical design.

<p align="center">
  <img src="03_RISCV_With_Caches/riscv_32b_cache_128b_mem/docs/riscv_pipeline_block_diagram.png" alt="RISC-V 5-Stage Pipelined SoC Block Diagram" width="760"/>
</p>

---

## Key Highlights

- **Multiple Microarchitectures:** Single-Cycle (`sc_computer`), Multi-Cycle (`mc_computer`), and 5-Stage Pipelined (`pl_computer`) RV32I cores written in clean, synthesizable Verilog HDL.
- **Hazard Handling:** Full EX/MEM & MEM/WB forwarding plus automatic load-use stall and branch flush control.
- **Memory & Peripherals:** Parameterized instruction ROM and data RAM, 32 B direct-mapped L1 I-cache and D-cache, memory-mapped **UART TX** (9600 / 19200 baud), and **GPIO** controller.
- **Unified Benchmarking (`same_tb`):** All CPU variants verified on the exact same RV32I `sum(1..100) = 5050` benchmark using Icarus Verilog (`iverilog` / `vvp`).
- **Hardware Implementation:**
  - **FPGA (Xilinx Vivado 2025.1):** Targeted on Zynq-7020 (`7z020-clg484`), routed with **`WNS = +0.856 ns` @ 50 MHz**.
  - **ASIC (Cadence Innovus 21.15):** Placed & routed (`14,541` standard cells, GDSII generated) with **`WNS = +1.188 ns` @ 100 MHz**.

---

## Repository Directory Map

| Folder | Focus | Key Contents | Documentation |
|---|---|---|---|
| `01_RISCV_Without_Pipeline` | Baseline Cores | Single-cycle (`sc_computer`) & Multi-cycle (`mc_computer`) RV32I CPUs + `same_tb` | [Read More](./01_RISCV_Without_Pipeline/README.md) |
| `02_RISCV_With_Pipeline` | 5-Stage Pipeline | Cacheless 5-stage core, hazard/forwarding logic, UART TX & GPIO SoC + `same_tb` | [Read More](./02_RISCV_With_Pipeline/README.md) |
| `03_RISCV_With_Caches` | Cached SoC | 5-stage pipeline with 32 B L1 I-Cache & D-Cache, UART TX & GPIO + `same_tb` | [Read More](./03_RISCV_With_Caches/README.md) |
| `04_Vivado_Project` | FPGA Flow | Xilinx Vivado project (`RISCV_DEMO.xpr`), XDC constraints & routed timing reports | [Read More](./04_Vivado_Project/README.md) |
| `05_Cadence_Project` | ASIC Flow | Cadence Innovus floorplan, CTS, P&R (`pipe_cpu_pnr.gds`), timing & PnR visuals | [Read More](./05_Cadence_Project/README.md) |
| `06_Documentation` | Reports & Papers | Problem spec, architecture manuals, SkyWater ASIC report & reference paper | [Read More](./06_Documentation/README.md) |

---

## Architecture & Benchmark Comparison

Every processor variant runs the same 11-instruction RV32I program (`sum(1..100) = 5050 = 0x000013BA`, stored to data memory `0x40`) under `same_tb/`:

| Core Variant | Architecture | Memory / Cache | Cycles (`sum 1..100`) | Top Module |
|---|---|---|---:|---|
| [Single-Cycle](./01_RISCV_Without_Pipeline/single_cycle/README.md) | 1-stage combinational | 128 B I-ROM, 128 B D-RAM | **505** | `sc_computer` |
| [Multi-Cycle](./01_RISCV_Without_Pipeline/multi_cycle/README.md) | FSM-controlled shared mem | 128 B unified RAM | **1,818** | `mc_computer` |
| [Pipeline (Core Only)](./02_RISCV_With_Pipeline/pipeline_without_peripherals/README.md) | 5-stage (IF/ID/EX/MEM/WB) | 128 B I-ROM, 128 B D-RAM | **606** | `pl_computer` |
| [Pipeline + Peripherals](./02_RISCV_With_Pipeline/pipeline_with_peripherals/README.md) | 5-stage + MMIO (UART/GPIO) | 128 B I-ROM, 128 B D-RAM | **606** | `pl_computer` |
| [Pipeline + L1 Caches](./03_RISCV_With_Caches/riscv_32b_cache_128b_mem/README.md) | 5-stage + MMIO + Caches | 32 B I-Cache, 32 B D-Cache, 128 B mem | **640** | `pl_computer` |

> **Why does the 5-stage pipeline take 606 cycles vs. 505 in single-cycle?**  
> In a tight loop, each taken `jal x0, loop` incurs a 1-cycle branch flush penalty (6 cycles/iteration vs. 5). However, splitting logic across 5 stages shortens the critical path so the pipelined core achieves **50–100 MHz** on FPGA/ASIC.

---

## Physical Design Preview (Cadence Innovus)

| Floorplan | Power Plan | Final Routed Layout |
|---|---|---|
| ![Floorplan](05_Cadence_Project/124ec0022_proj/synthesis/screenshots/01_floorplan.png) | ![Powerplan](05_Cadence_Project/124ec0022_proj/synthesis/screenshots/02_powerplan.png) | ![Routed](05_Cadence_Project/124ec0022_proj/synthesis/screenshots/05_routed.png) |

---

## Quick Start (Simulation)

Install **[Icarus Verilog](https://bleyer.org/icarus/)** (`iverilog` and `vvp` on `PATH`), then run from `RISC-V_Project/` in Windows PowerShell:

```powershell
# Baseline non-pipelined cores
powershell -ExecutionPolicy Bypass -File .\01_RISCV_Without_Pipeline\single_cycle\run_all.ps1
powershell -ExecutionPolicy Bypass -File .\01_RISCV_Without_Pipeline\multi_cycle\run_all.ps1

# 5-stage pipelined cores
powershell -ExecutionPolicy Bypass -File .\02_RISCV_With_Pipeline\pipeline_without_peripherals\run_all.ps1
powershell -ExecutionPolicy Bypass -File .\02_RISCV_With_Pipeline\pipeline_with_peripherals\run_all.ps1

# Cached RISC-V SoC (32 B I/D-Cache + UART + GPIO)
powershell -ExecutionPolicy Bypass -File .\03_RISCV_With_Caches\riscv_32b_cache_128b_mem\run_all.ps1

# Unified sum(1..100) benchmarks
powershell -ExecutionPolicy Bypass -File .\01_RISCV_Without_Pipeline\same_tb\run_all.ps1
powershell -ExecutionPolicy Bypass -File .\02_RISCV_With_Pipeline\same_tb\run_all.ps1
```

---

## Future Improvements — Target SoC Roadmap

Planned next-stage evolution of `RISCV-SoC` builds directly on the existing 5-stage `pl_computer` core, L1 caches, and UART/GPIO peripherals to form a full bus-based embedded microcontroller:

| Upgrade Area | Planned Additions | Purpose / Key Features |
|---|---|---|
| **CSR & Trap Unit** | `mstatus`, `mie`, `mip`, `mtvec`, `mepc`, `mcause`, `mret` | Enables RISC-V Machine-mode CSR instructions, external interrupts (`meip`), timer interrupts (`mtip`), and precise exception/trap handling inside `pl_computer` |
| **On-Chip Bus Architecture** | **AXI4-Lite Interconnect**, I-side & D-side AXI4-Lite adapters, **AXI-to-APB4 Bridge** | Decouples core/cache buses from memory & peripherals with round-robin multi-master arbitration, address decoding, and `DECERR` response handling |
| **Cache Coherency Hook** | `dc_invalidate` input on L1 D-Cache | Allows hardware invalidation of stale D-Cache lines automatically upon DMA transfer completion |
| **DMA Controller** | 2nd AXI4-Lite Master (`0x1000_0040`–`0x1000_0053`) | Offloads memory-to-memory and peripheral (`dma_req` from UART/SPI) block transfers via `SRC`, `DST`, `LEN`, `CTRL`, and `STATUS` registers with `dma_irq` completion signaling |
| **Expanded APB4 Peripherals** | **SPI Master** (`0x1000_0020`), **Timer** (`0x1000_0030`), **IRQ Controller** (`0x1000_0060`) | Adds Mode-0 SPI TX/RX (`SCLK`, `MOSI`, `MISO`, `CS`), memory-mapped `mtime`/`mtimecmp` timer interrupts, and centralized pending/enable interrupt aggregation alongside existing UART (`0x1000_0000`) & GPIO (`0x1000_0010`) |
| **Memory & Clocking** | `4 KB` (`1024 × 32`) I-ROM / D-RAM slaves + MMCM clock & reset synchronizer | Scales on-chip memory capacity, improves L1 cache coverage (e.g., 128-line direct-mapped), and provides glitch-free FPGA clock/reset distribution |

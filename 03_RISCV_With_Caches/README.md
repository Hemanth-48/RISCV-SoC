# 03 — 5-Stage Pipelined RISC-V SoC with L1 I-Cache & D-Cache

Extends the 5-stage pipelined RV32I SoC (`pl_computer`) with **direct-mapped L1 Instruction and Data Caches** (`i_cache`, `d_cache`), configurable backing memory latency (`I_LAT`, `RAM_LAT`), and memory-mapped **UART TX** and **GPIO** peripherals.

<p align="center">
  <img src="./riscv_32b_cache_128b_mem/docs/riscv_pipeline_block_diagram.png" alt="Cached RISC-V SoC Block Diagram" width="760"/>
</p>

---

## Subfolders

| Folder | Description | Cache Configuration | Unified `sum(1..100)` Cycles |
|---|---|---|---|
| [`riscv_32b_cache_128b_mem/`](./riscv_32b_cache_128b_mem/README.md) | 5-stage pipeline + L1 I/D-Caches + UART TX (9600 baud @ 50 MHz) + GPIO | 32 B I-Cache (`8×1W`), 32 B D-Cache (`8×1W`), 128 B ROM/RAM | **640** |
| [`same_tb/`](./same_tb/README.md) | Unified `sum(1..100) = 5050` benchmark for the cached SoC (`tb_same_cache.v`) | — | Verified |

---

## Cache & Memory Hierarchy Highlights

- **Instruction Cache (`i_cache.v`):** Direct-mapped L1 I-cache; stalls `PC` and injects NOP bubbles on cache miss while still allowing taken branches to redirect fetch.
- **Data Cache (`d_cache.v`):** Direct-mapped, write-through, no-write-allocate L1 D-cache for RAM (`0x0000_0000+`), with automatic uncached bypass for MMIO peripherals (`0x1000_0000`–`0x1000_0018`).
- **Backing Memory Latency:** Parameterized multi-cycle backing store latency (`I_LAT = 3`, `RAM_LAT = 3` by default).

---

## Quick Run (PowerShell)

```powershell
powershell -ExecutionPolicy Bypass -File .\riscv_32b_cache_128b_mem\run_all.ps1
```

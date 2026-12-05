# 5-Stage Pipelined RISC-V Core (No Peripherals)

Clean **5-stage pipelined RV32I-subset CPU** (`pl_computer`) without caches or peripherals, focused on pipeline stage separation, EX/MEM forwarding, load-use hazard stalling, and branch hazard handling.

<p align="center">
  <img src="./docs/02_pl_5stages_split.png" alt="5-Stage Pipeline Split" width="760"/>
</p>

---

## Directory Structure

| Path | Contents |
|---|---|
| `rtl/` | 22 synthesizable Verilog modules (`pl_computer.v` top level) |
| `tb/` | 72-check regression testbench (`pl_computer_tb.v`) |
| `docs/` | 6 architecture & hazard diagrams (`01`–`06_*.png`) |
| `run_all.ps1` | Icarus Verilog compilation & simulation script |

---

## Hazard & Forwarding Architecture

- **Data Forwarding (`docs/04_pl_forwarding_hazards.png`):** Resolves RAW dependencies by forwarding ALU/memory results back to the Decode/Execute operands.
- **Load-Use Stall (`docs/05_pl_load_use_stall.png`):** Halts `PC` and `IF/ID` (`wpcir = 0`) while injecting a bubble into `ID/EX` when an instruction immediately consumes a loaded register.
- **Timing Comparison (`docs/01_3cpu_timing_comparison.png`):** Shows throughput advantage over Single-Cycle and Multi-Cycle cores.

<p align="center">
  <img src="./docs/04_pl_forwarding_hazards.png" alt="Pipeline Forwarding and Hazards" width="700"/>
</p>

---

## Simulation

```powershell
powershell -ExecutionPolicy Bypass -File .\run_all.ps1
```

Expected output: `ALL 72 CHECKS PASSED`.

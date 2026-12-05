# 02 — 5-Stage Pipelined RISC-V Processors (`pl_computer`)

Implements a classic **5-stage pipelined RV32I-subset core** (`IF → ID → EX → MEM → WB`) with data forwarding, load-use stall detection, and branch flush control — available both as a standalone CPU core and as a memory-mapped SoC with **UART TX** and **GPIO**.

<p align="center">
  <img src="./pipeline_without_peripherals/docs/06_pl_computer_rv32i_datapath.png" alt="5-Stage Pipelined RV32I Datapath" width="760"/>
</p>

---

## Subfolders

| Folder | Description | Peripherals | Unified `sum(1..100)` Cycles |
|---|---|---|---|
| [`pipeline_without_peripherals/`](./pipeline_without_peripherals/README.md) | Clean 5-stage pipeline core (`pl_computer`) with forwarding & hazard control | None | **606** |
| [`pipeline_with_peripherals/`](./pipeline_with_peripherals/README.md) | 5-stage pipeline SoC with MMIO decode, UART TX (19200 baud @ 100 MHz), and GPIO | UART TX + GPIO | **606** |
| [`same_tb/`](./same_tb/README.md) | Shared `sum(1..100) = 5050` benchmark verifying both pipeline variants | — | Both verified |

---

## Pipeline Features

- **5 Stages:** `pl_stage_if` → `pl_stage_id` → `pl_stage_exe` → `pl_stage_mem` / `pipe_mem` → `pl_stage_wb`.
- **Inter-Stage Registers:** `pl_reg_pc`, `pl_reg_ir`, `pl_reg_de`, `pl_reg_em`, `pl_reg_mw`.
- **Hazard Handling:**
  - Data forwarding from `EX/MEM` and `MEM/WB` into ALU operands (`fwda`, `fwdb`).
  - Automatic 1-cycle stall (`wpcir`) on load-use hazards.
  - Control-flow flush (`cancel`) on taken branches and jumps (`jal`, `jalr`, `beq`, `bne`, `blt`, `bge`).

---

## Quick Run (PowerShell)

```powershell
powershell -ExecutionPolicy Bypass -File .\pipeline_without_peripherals\run_all.ps1
powershell -ExecutionPolicy Bypass -File .\pipeline_with_peripherals\run_all.ps1
powershell -ExecutionPolicy Bypass -File .\same_tb\run_all.ps1
```

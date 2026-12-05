# 01 — Non-Pipelined RISC-V Cores (Single-Cycle & Multi-Cycle)

Baseline **RV32I-subset processor implementations** without pipelining, designed to compare single-cycle CPI=1 execution against FSM-driven multi-cycle hardware reuse.

---

## Subfolders

| Folder | Description | Top Module | Unified `sum(1..100)` Cycles |
|---|---|---|---:|
| [`single_cycle/`](./single_cycle/README.md) | 1-cycle combinational datapath with separate 128 B Instruction ROM & 128 B Data RAM | `sc_computer` | **505** |
| [`multi_cycle/`](./multi_cycle/README.md) | FSM-controlled datapath sharing a unified 128 B memory across IF/ID/EX/MEM/WB | `mc_computer` | **1,818** |
| [`same_tb/`](./same_tb/README.md) | Shared `sum(1..100) = 5050` benchmark verifying identical architectural results across both cores | — | Both verified |

---

## Architecture Comparison

<p align="center">
  <img src="./multi_cycle/docs/01_single_vs_multicycle_stages.png" alt="Single-Cycle vs Multi-Cycle Comparison" width="720"/>
</p>

| Metric | Single-Cycle (`sc_computer`) | Multi-Cycle (`mc_computer`) |
|---|---|---|
| **Clocking** | Every instruction completes in 1 clock cycle | Instructions span 3–5 FSM states |
| **Memory** | Harvard-style split (`sc_instr_mem` + `sc_dmem`) | Unified single memory (`mc_mem`) |
| **Control Unit** | Purely combinational (`sc_control_unit`) | Finite State Machine (`mc_control_unit`) |
| **Critical Path** | Long (IF → ID → EX → MEM → WB in one period) | Short (one stage/step per cycle) |

---

## Quick Run (PowerShell)

```powershell
powershell -ExecutionPolicy Bypass -File .\single_cycle\run_all.ps1
powershell -ExecutionPolicy Bypass -File .\multi_cycle\run_all.ps1
powershell -ExecutionPolicy Bypass -File .\same_tb\run_all.ps1
```

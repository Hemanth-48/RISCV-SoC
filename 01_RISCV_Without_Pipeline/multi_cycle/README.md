# Multi-Cycle RV32I Processor (`mc_computer`)

An **FSM-controlled Multi-Cycle RV32I-subset processor** that splits instruction execution across sequential states and shares a single 128 B unified memory (`mc_mem`) for both instructions and data.

<p align="center">
  <img src="./docs/03_mc_computer_datapath.png" alt="Multi-Cycle Computer Datapath" width="760"/>
</p>

---

## Directory Structure

| Path | Contents |
|---|---|
| `rtl/` | 15 synthesizable Verilog modules (`mc_computer.v` top level) |
| `tb/` | Self-checking testbench (`mc_computer_tb.v`) |
| `docs/` | Architecture & FSM diagrams (`02`–`05_*.png`) |
| `run_all.ps1` | Icarus Verilog compilation & simulation script |

---

## Key RTL Modules

- **`mc_computer.v`** — Top-level SoC wrapper connecting `mc_cpu` and `mc_mem`.
- **`mc_cpu.v`** — Multi-cycle datapath with state holding registers (`d_ff_32`, `dff_e_32` for PC, IR, MDR, A, B, and ALUOut), `register_file`, `alu`, `imme`, and address adders (`pc4`, `bra_adr`, `jala_adr`, `jalra_adr`).
- **`mc_control_unit.v`** — Moore/Mealy FSM driving multi-cycle control signals across Fetch, Decode, Execute, Memory, and Writeback states.
- **`mc_mem.v`** — 32-word (128 B) unified instruction/data RAM (`addr[6:2]`).

<p align="center">
  <img src="./docs/05_mc_control_unit_fsm.png" alt="Multi-Cycle Control Unit FSM" width="700"/>
</p>

---

## Simulation

```powershell
powershell -ExecutionPolicy Bypass -File .\run_all.ps1
```

Expected output: `PASS: Final PC = 56 (0x00000038)`, `x7 (sum) via reg_file = 60`.

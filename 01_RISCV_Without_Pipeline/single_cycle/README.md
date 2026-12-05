# Single-Cycle RV32I Processor (`sc_computer`)

A classic **Single-Cycle RV32I-subset processor** where instruction fetch, decode, ALU execution, data memory access, and register write-back all complete within a single clock edge.

<p align="center">
  <img src="./docs/02_sc_computer_datapath.png" alt="Single-Cycle Computer Datapath" width="760"/>
</p>

---

## Directory Structure

| Path | Contents |
|---|---|
| `rtl/` | 14 synthesizable Verilog modules (`sc_computer.v` top level) |
| `tb/` | Self-checking testbench (`sc_computer_tb.v`) |
| `docs/` | Timing & datapath diagrams (`01_single_cycle_timing.png`, `02_sc_computer_datapath.png`, `03_sc_cpu_imem_dmem_block.png`) |
| `run_all.ps1` | Icarus Verilog compilation & simulation script |

---

## Key RTL Modules

- **`sc_computer.v`** — Top module connecting `s_cpu`, `sc_instr_mem`, and `sc_dmem`.
- **`s_cpu.v`** — CPU datapath integrating `prog_counter`, `pc4`, `register_file`, `imme`, `alu`, branch/jump address calculators (`bra_adr`, `jala_adr`, `jalra_adr`), and `sc_control_unit`.
- **`sc_control_unit.v`** — Combinational decoder generating ALU control, immediate selection, memory write enable, register write enable, and PC next-source mux signals.
- **`sc_instr_mem.v` / `sc_dmem.v`** — 32-word (128 B) instruction ROM and 32-word (128 B) data RAM.

---

## Simulation

```powershell
powershell -ExecutionPolicy Bypass -File .\run_all.ps1
```

*Requires `iverilog` and `vvp` on `PATH`. Logs are written under `build/`.*

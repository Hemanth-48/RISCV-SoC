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
| `docs/` | 3 architecture & datapath diagrams (`02_pl_5stages_split.png`, `03_pl_pipeline_registers.png`, `06_pl_computer_rv32i_datapath.png`) |
| `run_all.ps1` | Icarus Verilog compilation & simulation script |

---

## Hazard & Forwarding Architecture

- **Data Forwarding (`fwda`, `fwdb`):** Resolves RAW dependencies by forwarding ALU/memory results back to the Decode/Execute operands.
- **Load-Use Stall (`wpcir`):** Halts `PC` and `IF/ID` while injecting a bubble into `ID/EX` when an instruction immediately consumes a loaded register.
- **Full Pipelined Datapath (`docs/06_pl_computer_rv32i_datapath.png`):** Shows all 5 stages, inter-stage registers, forwarding muxes, and hazard control unit.

<p align="center">
  <img src="./docs/06_pl_computer_rv32i_datapath.png" alt="Full 5-Stage Pipelined RV32I Datapath" width="760"/>
</p>

---

## Simulation

```powershell
powershell -ExecutionPolicy Bypass -File .\run_all.ps1
```

Expected output: `ALL 72 CHECKS PASSED`.

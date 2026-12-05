# 5-Stage Pipelined RISC-V Core (No Peripherals)

Clean **5-stage pipelined RV32I-subset CPU** (`pl_computer`) without caches or peripherals, focused on pipeline stage separation, EX/MEM forwarding, load-use hazard stalling, and branch hazard handling.

<p align="center">
  <img src="./docs/06_pl_computer_rv32i_datapath.png" alt="Full 5-Stage Pipelined RV32I Datapath" width="760"/>
</p>

---

## Directory Structure

| Path | Contents |
|---|---|
| `rtl/` | 22 synthesizable Verilog modules (`pl_computer.v` top level) |
| `tb/` | 72-check regression testbench (`pl_computer_tb.v`) |
| `docs/` | Full pipelined datapath diagram (`06_pl_computer_rv32i_datapath.png`) |
| `run_all.ps1` | Verification automation script |

---

## Hazard & Forwarding Architecture

- **Data Forwarding (`fwda`, `fwdb`):** Resolves RAW dependencies by forwarding EX/MEM and MEM/WB results back to Decode/Execute operands.
- **Load-Use Stall (`wpcir`):** Halts `PC` and `IF/ID` while injecting a bubble into `ID/EX` when an instruction immediately consumes a loaded register.
- **Control Hazards (`cancel`):** Flushes the sequential fetch slot when a branch or jump (`beq`, `bne`, `jal`, `jalr`) redirects the PC.

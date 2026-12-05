# 04 — Xilinx Vivado FPGA Implementation

FPGA synthesis, implementation, and behavioral simulation project for the pipelined RISC-V processor (`pipe_cpu` / `top`), built in **Xilinx Vivado v2025.1**.

---

## Subfolder

| Folder | Target Device | Top Module | Clock | Routed WNS |
|---|---|---|---|---:|
| [`riscv_demo/`](./riscv_demo/README.md) | `7z020-clg484` (`-1`) | `top` | 50 MHz (`20.000 ns`) | **+0.856 ns** |

---

## Implementation Summary

- **Design State:** Routed (`RISCV_DEMO.runs/impl_1/top_timing_summary_routed.rpt`)
- **RTL & Memory Init:** `RISCV_DEMO.srcs/sources_1/new/pipe_cpu.v`, `riscv_1_demo.mem`
- **Constraints:** `RISCV_DEMO.srcs/constrs_1/new/pipe_cpu_constraints.xdc`
- **Testbench:** `RISCV_DEMO.srcs/sim_1/new/pipe_cpu_tb.v`

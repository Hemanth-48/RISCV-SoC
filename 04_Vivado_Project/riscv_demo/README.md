# Vivado FPGA Project (`RISCV_DEMO`)

Complete **Vivado v2025.1** project implementing the pipelined RISC-V processor (`top`) on a **Zynq-7020 (`7z020-clg484`, speed grade `-1`)** FPGA.

---

## Project Contents

| Path | Contents |
|---|---|
| `RISCV_DEMO.xpr` | Vivado project file (open directly in Vivado IDE) |
| `RISCV_DEMO.srcs/sources_1/new/pipe_cpu.v` | Synthesizable RTL design |
| `RISCV_DEMO.srcs/sources_1/new/riscv_1_demo.mem` | Demo instruction memory image |
| `RISCV_DEMO.srcs/constrs_1/new/pipe_cpu_constraints.xdc` | Pin & 50 MHz clock constraints |
| `RISCV_DEMO.srcs/sim_1/new/pipe_cpu_tb.v` | Behavioral simulation testbench |
| `RISCV_DEMO.runs/impl_1/top_timing_summary_routed.rpt` | Post-route timing summary (`Routed`, `WNS = +0.856 ns` @ 50 MHz) |
| `RISCV_DEMO.cache/`, `RISCV_DEMO.hw/`, `RISCV_DEMO.ip_user_files/` | Vivado project metadata & run outputs |

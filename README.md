# RISC-V Processor Architectures & RTL Implementations (RV32I)

A complete progression of **RV32I-subset RISC-V processor designs** implemented in Verilog HDL, verified with Icarus Verilog testbenches, synthesized on FPGA (Xilinx Vivado), and taken through ASIC RTL-to-GDSII physical design (Cadence).

---

## Repository Structure

| Folder | Description |
|---|---|
| `01_RISCV_Without_Pipeline/single_cycle/` | Single-cycle RV32I processor (`sc_computer`, 128 B instruction ROM, 128 B data RAM) |
| `01_RISCV_Without_Pipeline/multi_cycle/` | Multi-cycle RV32I processor (`mc_computer`, shared 128 B memory) |
| `01_RISCV_Without_Pipeline/same_tb/` | Unified `sum(1..100) = 5050` benchmark testbench for single-cycle & multi-cycle cores |
| `02_RISCV_With_Pipeline/pipeline_without_peripherals/` | 5-stage pipelined RV32I core (`pl_computer`) with data forwarding and load-use hazard stall |
| `02_RISCV_With_Pipeline/pipeline_with_peripherals/` | 5-stage pipelined RV32I core with memory-mapped **UART TX** (19200 baud @ 100 MHz) & **GPIO** (no caches) |
| `02_RISCV_With_Pipeline/sinc_reconstruction/` | Fixed-point sinc reconstruction program running on the RISC-V core |
| `02_RISCV_With_Pipeline/same_tb/` | Unified `sum(1..100) = 5050` benchmark (`same_prog.hex`) for both pipeline variants |
| `03_RISCV_With_Caches/riscv_32b_cache_128b_mem/` | 5-stage pipelined core with **32 B I-cache & 32 B D-cache** (`8 x 1-word` direct-mapped lines), 128 B ROM/RAM, UART TX (9600 baud @ 50 MHz) & GPIO |
| `03_RISCV_With_Caches/same_tb/` | Unified `sum(1..100) = 5050` cache benchmark (`same_prog.hex`, `tb_same_cache.v`) |
| `04_Vivado_Project/riscv_demo/` | Xilinx Vivado FPGA implementation (`WNS = +0.856 ns` @ 50 MHz routed) |
| `05_Cadence_Project/124ec0022_proj/` | Cadence ASIC synthesis & Place-and-Route (`WNS = +1.188 ns` post-route @ 100 MHz) |
| `06_Documentation/` | Project specification, CPU reports, SkyWater report, and reference paper |

> **Note:** `03_RISCV_With_Caches/riscv_256b_cache_8kb_mem/` and `03_RISCV_With_Caches/riscv_512b_cache_8kb_mem/`, along with simulation `build/` folders and `.vcd`/`.vvp`/`.wdb` dumps, are excluded from Git tracking via `.gitignore`.

---

## Unified Benchmark (`same_tb` — Sum 1 to 100)

All cores are verified against the same 11-instruction RV32I program (`same_prog.hex`) that computes:

$$\sum_{i=1}^{100} i = 5050 \quad (\texttt{0x000013BA})$$

in register `x7` and stores `5050` to data memory address `0x40` (`ram[16]`).

| Core Variant | Cycles to Finish | Notes |
|---|---:|---|
| `01_RISCV_Without_Pipeline/single_cycle` | 505 | 1 CPI; 5 instructions/iteration × 100 + setup/exit |
| `01_RISCV_Without_Pipeline/multi_cycle` | 1818 | Multi-cycle FSM per instruction |
| `02_RISCV_With_Pipeline/pipeline_without_peripherals` | 606 | 5-stage pipeline; 1-cycle flush on taken loop branch (`jal`) |
| `02_RISCV_With_Pipeline/pipeline_with_peripherals` | 606 | 5-stage pipeline + MMIO decode (no caches) |
| `03_RISCV_With_Caches/riscv_32b_cache_128b_mem` | 640 | Includes cold I-cache miss fill penalties on initial loop fetch |

*(While the pipeline takes slightly more clock cycles than single-cycle due to taken-branch flush cycles on a tight loop, pipelining shortens the critical path so the CPU runs at a much higher clock frequency.)*

---

## Running Simulations

**Prerequisites:** [Icarus Verilog](https://bleyer.org/icarus/) (`iverilog`, `vvp`) on `PATH`.

### Run individual test suites (Windows PowerShell, inside `RISC-V_Project`)
```powershell
powershell -ExecutionPolicy Bypass -File .\01_RISCV_Without_Pipeline\single_cycle\run_all.ps1
powershell -ExecutionPolicy Bypass -File .\01_RISCV_Without_Pipeline\multi_cycle\run_all.ps1
powershell -ExecutionPolicy Bypass -File .\02_RISCV_With_Pipeline\pipeline_without_peripherals\run_all.ps1
powershell -ExecutionPolicy Bypass -File .\02_RISCV_With_Pipeline\pipeline_with_peripherals\run_all.ps1
powershell -ExecutionPolicy Bypass -File .\02_RISCV_With_Pipeline\sinc_reconstruction\run_all.ps1
powershell -ExecutionPolicy Bypass -File .\03_RISCV_With_Caches\riscv_32b_cache_128b_mem\run_all.ps1
```

### Run the unified `same_tb` benchmarks
```powershell
powershell -ExecutionPolicy Bypass -File .\01_RISCV_Without_Pipeline\same_tb\run_all.ps1
powershell -ExecutionPolicy Bypass -File .\02_RISCV_With_Pipeline\same_tb\run_all.ps1
```

To simulate only `riscv_32b_cache_128b_mem` with `same_tb` (without the excluded 256 B / 512 B cache folders):
```powershell
New-Item -ItemType Directory -Force .\03_RISCV_With_Caches\same_tb\build\riscv_32b_cache_128b_mem | Out-Null
Copy-Item .\03_RISCV_With_Caches\riscv_32b_cache_128b_mem\rtl\*.v .\03_RISCV_With_Caches\same_tb\build\riscv_32b_cache_128b_mem\
Copy-Item .\03_RISCV_With_Caches\same_tb\tb_same_cache.v, .\03_RISCV_With_Caches\same_tb\same_prog.hex .\03_RISCV_With_Caches\same_tb\build\riscv_32b_cache_128b_mem\
Push-Location .\03_RISCV_With_Caches\same_tb\build\riscv_32b_cache_128b_mem
iverilog -g2012 -I. -o sim tb_same_cache.v; vvp sim
Pop-Location
```

---

## Documentation

Full architectural details, reports, and waveforms/diagrams are located in `06_Documentation/`:
- `problem.pdf`
- `RISCV_Pipeline_CPU_Documentation.pdf`
- `RISCV_Pipeline_CPU_Report_final.pdf`
- `RISCV_SkyWater_Report.pdf`
- `pipe_cpu_research_paper.pdf`

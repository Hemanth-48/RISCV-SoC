# Unified Benchmark (`same_tb`) — Cached 5-Stage RISC-V SoC

Tests the cached 5-stage pipelined SoC (`pl_computer` with `i_cache` and `d_cache`) on the **11-instruction RV32I `sum(1..100) = 5050` benchmark** (`same_prog.hex`).

---

## Files

| File | Purpose |
|---|---|
| `same_prog.hex` | Assembled 11-word RV32I machine code (`0x00`–`0x28`) computing `sum(1..100) = 5050` |
| `tb_same_cache.v` | Benchmark testbench verifying `x7 = 5050` and data memory `ram[0x40] = 5050` |
| `run_all.ps1` | PowerShell automation script |

---

## Run Simulation (`riscv_32b_cache_128b_mem`)

```powershell
New-Item -ItemType Directory -Force .\build\riscv_32b_cache_128b_mem | Out-Null
Copy-Item ..\riscv_32b_cache_128b_mem\rtl\*.v .\build\riscv_32b_cache_128b_mem\
Copy-Item .\tb_same_cache.v, .\same_prog.hex .\build\riscv_32b_cache_128b_mem\
Push-Location .\build\riscv_32b_cache_128b_mem
iverilog -g2012 -I. -o sim tb_same_cache.v; vvp sim
Pop-Location
```

Expected result on `riscv_32b_cache_128b_mem`: `RESULT: PASS` in **640 cycles** (includes cold I-cache fill penalties on initial loop instruction fetches).

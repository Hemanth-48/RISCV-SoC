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

## Expected Result (`riscv_32b_cache_128b_mem`)

`RESULT: PASS` in **640 cycles** (includes cold I-cache fill penalties on initial loop instruction fetches).

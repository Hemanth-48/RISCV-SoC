# Unified Benchmark (`same_tb`) — 5-Stage Pipeline Variants

Runs the shared **11-instruction RV32I `sum(1..100) = 5050` benchmark** (`same_prog.hex`) across both 5-stage pipeline variants: `pipeline_without_peripherals` and `pipeline_with_peripherals`.

---

## Files

| File | Purpose |
|---|---|
| `same_prog.hex` | Assembled 11-word RV32I machine code (`0x00`–`0x28`) computing `sum(1..100) = 5050` |
| `pl_instr_mem_same.v` | Drop-in combinational ROM wrapper for `pipeline_without_peripherals` |
| `tb_same_pl_nop.v` | Benchmark testbench for `pipeline_without_peripherals` |
| `tb_same_pl_periph.v` | Benchmark testbench for `pipeline_with_peripherals` (passes `IMEM_INIT_FILE="same_prog.hex"`) |
| `run_all.ps1` | Builds and runs both cores and verifies `x7 = 5050` and `ram[0x40] = 5050` |

---

## Expected Results

```powershell
powershell -ExecutionPolicy Bypass -File .\run_all.ps1
```

| Core Variant | Final Result (`x7` / `mem[0x40]`) | Cycles to Finish | Status |
|---|---:|---:|---|
| `pipeline_without_peripherals` | `5050` | **606** | `PASS` |
| `pipeline_with_peripherals` | `5050` | **606** | `PASS` |

# Unified Benchmark (`same_tb`) — Single-Cycle vs. Multi-Cycle

Compares the **Single-Cycle (`sc_computer`)** and **Multi-Cycle (`mc_computer`)** cores on the exact same RV32I benchmark program: computing `sum(1..100) = 5050` (`0x000013BA`) in register `x7` and storing the result to data memory address `0x40` (`ram[16]`).

---

## Files

| File | Purpose |
|---|---|
| `sc_instr_mem_same.v` | Drop-in 11-instruction ROM image (`0x00`–`0x28`) for `sc_computer` |
| `tb_same_sc.v` | Benchmark testbench for `single_cycle` |
| `tb_same_mc.v` | Benchmark testbench for `multi_cycle` (loads instructions into `mc_mem`) |
| `run_all.ps1` | Builds and runs both cores and reports cycle counts |

---

## Expected Results

```powershell
powershell -ExecutionPolicy Bypass -File .\run_all.ps1
```

| Core | Final Result (`x7` / `mem[0x40]`) | Cycles to Finish | Status |
|---|---:|---:|---|
| `single_cycle` | `5050` | **505** | `PASS` |
| `multi_cycle` | `5050` | **1,818** | `PASS` |

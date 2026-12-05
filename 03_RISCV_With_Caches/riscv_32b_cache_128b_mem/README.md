# 5-Stage Pipelined RISC-V Core — I-Cache, D-Cache, GPIO, UART

RV32I-subset pipeline (IF / ID / EX / MEM / WB) with forwarding, load-use stall, instruction cache,
data cache, 128 B instruction ROM, 128 B data RAM, memory-mapped GPIO and UART.
Top module: **`pl_computer`**.

<p align="center">
  <img src="./docs/riscv_pipeline_block_diagram.png" alt="5-Stage Pipelined RISC-V Core with I-Cache, D-Cache, GPIO and UART" width="760"/>
</p>

## Folder layout
| Path | Contents |
|---|---|
| `rtl/` | All synthesizable Verilog (30 files). Add every file to Vivado; top = `pl_computer`. |
| `rtl_test_variants/` | `pl_instr_mem_oldprog.v` — ROM holding the old array-sum program (test only, **not** for synthesis). |
| `tb/` | Testbenches + program images (`test.hex`, `demo_fast.hex`). |
| `tools/make_test_hex.py` | Tiny assembler that generates `tb/test.hex`. |
| `docs/` | Block diagram (PNG + SVG). |
| `run_all.sh`, `run_all.ps1` | One-command regression (Icarus Verilog). |

## Run the tests
Needs Icarus Verilog (`iverilog`, `vvp`) on PATH.
```
./run_all.sh                                             # Linux / macOS / Git-Bash
powershell -ExecutionPolicy Bypass -File .\run_all.ps1   # Windows PowerShell
```
Expected: `passed: 8   failed: 0`.  Logs are in `build/<test>/log.txt`.

| Test | Testbench | What it proves |
|---|---|---|
| `oldprog_*` (4 configs) | `tb_oldprog.v` | Your original 72-check array-sum test passes at the original 32-word sizes, default sizes, tiny caches (constant misses) and 16 KB memories. |
| `bigmem_*` (3 configs) | `tb_bigmem.v` | Code executes from the top of the ROM (0xC00); RAM written/read at 0x000, 0x100, 0xFFC; D-cache line conflicts; load-use hazard; ROM loaded via `IMEM_INIT_FILE`. |
| `demo_uart` | `tb_demo_uart.v` | Demo program transmits `ABCDEFGHABCDEFGH` at 19200 8N1, LED toggles, GPIO direction = 0xFF. Uses `demo_fast.hex` (shortened LED delay for simulation only). |

To run a single test by hand, copy the commands for it from `run_all.sh` / `run_all.ps1` (each test = copy `rtl/*.v` + testbench + hex files into a folder, then `iverilog -g2012 -I. -o sim <tb>.v` and `vvp sim`; the old-program tests first replace `pl_instr_mem.v` with `rtl_test_variants/pl_instr_mem_oldprog.v`).
Testbench macros `-DIIDX= -DILAT= -DDIDX= -DIMA= -DDMA=` override cache/memory sizes.

## Sizes (parameters of `pl_computer`)
| Parameter | Default | Meaning |
|---|---|---|
| `IMEM_ADDR_BITS` | 5 | Instruction ROM = 2^5 words = **128 B** |
| `DMEM_ADDR_BITS` | 5 | Data RAM = 2^5 words = **128 B** (address decoder follows automatically) |
| `I_INDEX_BITS` | 3 | I-cache = 2^3 = **8 lines** x 1 word (32 B), direct-mapped (must be >= 1) |
| `D_INDEX_BITS` | 3 | D-cache = **8 lines** x 1 word (32 B), direct-mapped, write-through, no write-allocate |
| `I_LAT` | 3 | I-cache miss penalty (backing-store latency, >= 1) |
| `RAM_LAT` | 3 | Data RAM latency seen by the D-cache |
| `IMEM_INIT_FILE` | "" | `$readmemh` file for the ROM; empty = built-in demo program |

## Memory map
| Range | Device |
|---|---|
| `0x0000_0000 .. 4*2^DMEM_ADDR_BITS-1` | Data RAM (cached) — 0x000..0xFFF by default |
| `0x1000_0000` / `0x1000_0004` | UART data (write) / busy (read) |
| `0x1000_0010` / `0x1000_0014` / `0x1000_0018` | GPIO out / direction / in (2-FF synchronised) |

## What was fixed / added (vs. the files you started with)
1. **`d_cache.v`** — `p_ready` was never asserted for uncached (GPIO/UART) accesses → pipeline hung on the first MMIO store.
2. **`pipe_mem.v`** — removed the `m_strobe`/`m_ready`/`ram_req` combinational loop (RAM stores stalled forever); the cache now drives `m_strobe`/`m_rw`; `o_*` outputs are plain pass-throughs (the old output register skipped ALU instructions and added an extra stage).
3. **`pl_control_unit.v`** — the decode slot during a load-use stall is now fully inert (`if (e_cancel || !wpcir)`). Before, a stale-operand branch latched `cancel` and killed the real branch, so the UART `WAIT` loop never waited and characters were dropped.
4. **`i_cache.v` (new)** + `pl_stage_if.v` / `pl_computer.v` — instruction cache; a miss holds the PC and injects a NOP bubble; a taken branch can still redirect during a miss.
5. **Larger memories** — `pl_instr_mem.v`, `pl_dmem.v`, `address_decoder.v`, `d_cache.v` parameterised (see table).
6. **Testbench** — monitor counts a register write only when `en` is high and a store only when `p_ready` is high (otherwise a held write is counted once per stall cycle).

## Notes
* Vivado: add all of `rtl/*.v`, top = `pl_computer`, 50 MHz clock (`UART_CLK_FREQ` = 50_000_000, 9600 baud). No constraints file is included. The memories and cache arrays read combinationally, so expect LUT-RAM, not block RAM; check utilisation and timing after synthesis.
* The built-in demo's LED delay (`lui x13,0x400`) is ~170 ms of real time; `demo_fast.hex` shortens it for simulation.
* Icarus prints a harmless `$readmemh ... Not enough words` warning when a hex file is shorter than the ROM.
* Verified with Icarus Verilog 12.0 (`-g2012`). `run_all.ps1` mirrors `run_all.sh`; only the `.sh` was executed during development.

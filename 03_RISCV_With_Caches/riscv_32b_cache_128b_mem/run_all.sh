#!/usr/bin/env bash
# Runs the whole regression with Icarus Verilog (iverilog + vvp must be on PATH).
#   ./run_all.sh            -> everything
# Each test is built in its own folder under build/<name>/ (log.txt inside).
cd "$(dirname "$0")" || exit 1
rm -rf build; mkdir -p build
pass=0; fail=0

# run <name> <tb file> <oldrom 0|1> [-Dmacro=value ...]
run() {
  name=$1; tb=$2; old=$3; shift 3
  d=build/$name; mkdir -p "$d"
  cp rtl/*.v "$d"/; cp tb/"$tb" tb/*.hex "$d"/
  [ "$old" = 1 ] && cp rtl_test_variants/pl_instr_mem_oldprog.v "$d"/pl_instr_mem.v
  ( cd "$d" && iverilog -g2012 -I. "$@" -o sim "$tb" > compile.txt 2>&1 && vvp sim > log.txt 2>&1 )
  if grep -q "RESULT: PASS" "$d/log.txt" 2>/dev/null; then printf "  PASS  %s\n" "$name"; pass=$((pass+1));
  else printf "  FAIL  %s   (see %s/log.txt, %s/compile.txt)\n" "$name" "$d" "$d"; fail=$((fail+1)); fi
}

echo "== old array-sum program (72 checks) -- args: I_INDEX I_LAT D_INDEX IMEM_BITS DMEM_BITS =="
run oldprog_default      tb_oldprog.v 1
run oldprog_orig_sizes   tb_oldprog.v 1 -DIIDX=5 -DILAT=2 -DDIDX=5 -DIMA=5  -DDMA=5     # original 32-word memories
run oldprog_tiny_caches  tb_oldprog.v 1 -DIIDX=2 -DILAT=3 -DDIDX=2 -DIMA=10 -DDMA=10
run oldprog_16KB         tb_oldprog.v 1 -DIIDX=6 -DILAT=3 -DDIDX=6 -DIMA=12 -DDMA=12
echo "== big memories: upper ROM, RAM 0x000/0x100/0xFFC, cache conflicts, load-use =="
run bigmem_default       tb_bigmem.v  0
run bigmem_tiny_caches   tb_bigmem.v  0 -DIIDX=2 -DILAT=3 -DDIDX=2
run bigmem_16KB          tb_bigmem.v  0 -DIIDX=7 -DILAT=2 -DDIDX=7 -DIMA=12 -DDMA=12
echo "== demo program: UART ABCDEFGH + LED + GPIO (about 1-2 min) =="
run demo_uart            tb_demo_uart.v 0

echo; echo "passed: $pass   failed: $fail"
[ "$fail" -eq 0 ]

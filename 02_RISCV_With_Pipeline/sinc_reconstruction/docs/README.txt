Real-time signal -> sampling -> sinc reconstruction, run as a program
on your pl_computer RV32 pipeline
======================================================================

WHAT THIS IS
------------
sinc_prog.asm   the instruction set / program (RV32 subset your core supports:
                add/sub/slt/xor/or/and, slli/srli/srai, addi/xori/ori/andi,
                lw, sw, beq/bne, jal/jalr, lui -- no MUL, so it multiplies with
                a hand-written shift-and-add routine).
                Implements y[k] = ( sum_n x[n]*h[|k-4n|] ) >>> 14, which is the
                sinc-interpolation formula: 8 "real-time" samples x[n], a
                4x-oversampled sinc table h[i], reconstructed into y[0..31].

sinc_prog.hex   assembled machine code (generated -- do not hand-edit)
sinc_data.hex   preloaded x[n] and h[i] values in Q14 fixed point (generated)
expected_y.vh   golden y[k] values, `included by the testbench (generated)

pl_instr_mem_sinc.v   replacement for pl_instr_mem: 64 words (was 32 --
                      too small for this 40-instruction program)
pl_dmem_sinc.v        replacement for pl_dmem: 256 words (was 32 -- too
                      small to fit x[], h[], y[] and the done flag together)
register_file_fixed.v the corrected register_file (adds the write-through
                      bypass we discussed -- otherwise a register read
                      exactly 3 instructions after that register's write
                      gets the stale value)
helper_modules.v      imme, bra_adr, jala_adr, jalra_adr, mux_2_to_1,
                      mux_4_to_1 -- reconstructed from how pl_stage_id
                      instantiates them, since you hadn't provided them
pl_computer.v         your pipeline (pc/if/id/exe/mem/wb stages + top),
                      UNCHANGED except: m_to_reg was 1'bx for sw/beq/bne;
                      changed to 1'b0 so no X ever reaches wres (this was
                      not the cause of any of your 3 failures, just cleanup)

sinc_tb.v       the testbench. Runs the core until the "done" flag (word 128)
                is set, checks all 32 y[k] against expected_y.vh, and dumps
                every register write-back to cpu_trace.txt.

assemble.py     the assembler AND an independent ISA-level (non-pipelined)
                simulator, used only to generate the .hex/.vh files and as
                the reference for compare_trace.py. It is not part of the
                RTL and does not run in the simulator.
gen_data.py     runs the assembler + ISA model, writes sinc_prog.hex,
                sinc_data.hex, expected_y.vh, and sinc_reconstruction.png
compare_trace.py   compares cpu_trace.txt (from a real RTL run) against the
                   ISA model, register-write by register-write, and prints
                   the FIRST instruction where they diverge

sinc_reconstruction.png   plot proving the ISA model (i.e. the intended,
                correct behavior of this program) reconstructs the sampled
                signal accurately: max error 0.07 (of a Q14 full-scale unit)
                on the interior samples. Edge samples (k=0..3 and k=28..31)
                are less accurate because a 4-sample-wide sinc table has no
                data beyond the ends -- that is expected, not a bug.

HOW TO RUN
----------
All files must sit in the same directory (the `include and $readmemh use
plain filenames, not paths).

  iverilog -g2005-sv -o sinc.vvp sinc_tb.v
  vvp sinc.vvp

You should see something like:

  pass  y[0]  = 00002907
  pass  y[1]  = 00003251
  ...
  ALL 34 CHECKS PASSED          (32 y[k] checks + done-flag check + cycle count)

If some FAIL instead:

  1. cpu_trace.txt now holds every register write your CPU made, in order.
     Run:
         python3 compare_trace.py cpu_trace.txt
     It prints the exact register-write number, the source line, and the
     first wrong value -- e.g.:

         FIRST MISMATCH at register-write #1234
           instruction : (07c) andi x13, x11, 1
           model wrote : x13 <= 00000001
           cpu wrote   : x13 <= 00000041

     That pinpoints which instruction, and its position in the 20000+ writes
     this program makes, first went wrong -- the same "decode the wrong
     number, then narrow with a probe" method from our earlier debugging,
     just automated across the whole run instead of one hand-picked cycle.

  2. Open sinc.vcd in GTKWave to look at the surrounding cycles in the
     signal `wpcir`, `e_wr_reg`/`e_m_to_reg`, `fwda`/`fwdb`, exactly as before.

WHY THIS EXERCISES THE HAZARDS YOU WERE DEBUGGING
--------------------------------------------------
The multiply routine (`mul`) shifts and adds in a tight loop:
    mloop: beq x11,x0,mdone / andi x13,x11,1 / beq x13,x0,mskip /
           add x12,x12,x10  / mskip: slli x10,x10,1 / srli x11,x11,1 / j mloop
Every iteration writes x10, x11, and reads them back 2-3 instructions later --
so a still-broken load-use stall or register-file bypass will surface almost
immediately (compare_trace.py will catch it on one of the first few hundred
writes, long before you'd notice from final-state checks alone), rather than
staying hidden the way it did in your original 24-instruction test program.

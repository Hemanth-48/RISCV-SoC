"""Generate: (1) instruction hex for pl_instr_mem, (2) data hex for pl_dmem,
   (3) a plot proving the golden (ISA-level) model reconstructs the signal.
   Same math as verify.py / compare_trace.py -- single source of truth for
   sample values so the RTL, the ISA model and the plot can never disagree.
"""
import math
from assemble import assemble, run, sx

N, L, Q = 8, 4, 16384        # 8 input samples, 4x upsampling, Q14 fixed point
T0, TS, PH, AMP = 1000.0, 125.0, 0.4, 0.9
T_FIRST = 62.5               # time (arbitrary units) of x[0]

def q(v): return int(v*Q+0.5) if v >= 0 else -int(-v*Q+0.5)
def sinc(x): return 1.0 if x == 0 else math.sin(math.pi*x)/(math.pi*x)
def analog(t): return AMP*math.sin(2*math.pi*t/T0+PH)

xs = [q(analog(T_FIRST+n*TS)) for n in range(N)]
h  = [q(sinc(i/L)) for i in range(N*L)]

# ---- instruction hex (word-addressed, one 32-bit hex value per line) ----
words, lines, labels = assemble(open("sinc_prog.asm").read())
open("sinc_prog.hex", "w").write("\n".join(f"{w:08x}" for w in words) + "\n")

# ---- data hex, $readmemh with explicit @word_address ----
with open("sinc_data.hex", "w") as f:
    f.write("@00000000\n")
    for v in xs: f.write(f"{v & 0xffffffff:08x}\n")
    f.write("@00000010\n")            # word 16  (byte 0x040)
    for v in h:  f.write(f"{v & 0xffffffff:08x}\n")

# ---- golden run, for the expected-results table baked into the testbench ----
dm = {n: v & 0xffffffff for n, v in enumerate(xs)}
for i, v in enumerate(h): dm[16+i] = v & 0xffffffff
R, steps = run(list(words), dm)
y = [sx(dm[64+k], 32) for k in range(N*L)]
print("instructions:", len(words), " ISA steps to completion:", steps)
print("y (Q14):", y)

with open("expected_y.vh", "w") as f:
    f.write("// auto-generated golden y[k] values (word 64.. = byte 0x100..), Q14 fixed point\n")
    f.write("// Uses plain string literals (not $sformatf) for compatibility with older iverilog,\n")
    f.write("// matching the check32 task style already used in the user's own testbench.\n")
    for k, v in enumerate(y):
        f.write(f"        check32(\"y[{k}]\", uut.mem_stage.pl_dmem1.ram[{64+k}], 32'h{v & 0xffffffff:08x});\n")

# ---- plot: ideal analog curve, the 8 samples, and the sinc reconstruction ----
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

t_dense = np.linspace(T_FIRST-TS, T_FIRST+N*TS, 2000)
t_samp  = [T_FIRST+n*TS for n in range(N)]
t_recon = [T_FIRST+k*TS/L for k in range(N*L)]

fig, ax = plt.subplots(figsize=(10, 4.5))
ax.plot(t_dense, [analog(t) for t in t_dense], color="#999999", lw=1.2, label="ideal analog signal")
ax.stem(t_samp, [v/Q for v in xs], linefmt="C0-", markerfmt="C0o", basefmt=" ", label="x[n] (8 samples, Q14)")
ax.plot(t_recon, [v/Q for v in y], "C3.-", lw=1, ms=3, label="y[k]: sinc reconstruction (RV32 program, 4x)")
ax.set_xlabel("time"); ax.set_ylabel("amplitude"); ax.legend(loc="upper right")
ax.set_title("Real-time signal -> sampling -> sinc-function reconstruction")
fig.tight_layout()
fig.savefig("/mnt/user-data/outputs/sinc_reconstruction.png", dpi=140)

err = [abs(y[k]/Q - analog(t_recon[k])) for k in range(N*L)]
print(f"max error, interior samples (k=4..27): {max(err[4:28]):.5f}")

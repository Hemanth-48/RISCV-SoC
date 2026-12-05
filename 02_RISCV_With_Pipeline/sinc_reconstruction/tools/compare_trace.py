#!/usr/bin/env python3
"""Find the FIRST register write where the Verilog CPU diverges from the ISA model.
  1. run the testbench  -> it writes cpu_trace.txt  (one line per WB write:  <rd> <value-hex>)
  2. python compare_trace.py            (uses sinc_prog.asm + the same data as the testbench)
"""
import math, sys
from assemble import assemble, run, sx
N,L,Q=8,4,16384
def q(v): return int(v*Q+0.5) if v>=0 else -int(-v*Q+0.5)
def sinc(x): return 1.0 if x==0 else math.sin(math.pi*x)/(math.pi*x)
xs=[q(0.9*math.sin(2*math.pi*(62.5+n*125.0)/1000.0+0.4)) for n in range(N)]
dm={n:v&0xffffffff for n,v in enumerate(xs)}
for i in range(N*L): dm[16+i]=q(sinc(i/L))&0xffffffff

src=open("sinc_prog.asm").read()
words,lines,labels=assemble(src)
inv={v:k for k,v in labels.items()}
ref=[]; run(words,dm,trace=ref)
cpu=[(int(a),int(b,16)) for a,b in (l.split() for l in open(sys.argv[1] if len(sys.argv)>1 else "cpu_trace.txt"))]
print(f"model writes: {len(ref)}   cpu writes: {len(cpu)}")
for i,((pc,rd,val),(crd,cval)) in enumerate(zip(ref,cpu)):
    if (rd,val)!=(crd,cval):
        print(f"\nFIRST MISMATCH at register-write #{i}")
        print(f"  instruction : ({pc:03x}) {lines[pc//4][2]}   {('<'+inv[pc]+'>') if pc in inv else ''}")
        print(f"  model wrote : x{rd} <= {val:08x}")
        print(f"  cpu wrote   : x{crd} <= {cval:08x}")
        print("  previous writes (both agreed):")
        for j in range(max(0,i-5),i):
            p,r,v=ref[j]; print(f"    #{j:<5} ({p:03x}) {lines[p//4][2]:<24} -> x{r} = {v:08x}")
        sys.exit(1)
if len(ref)!=len(cpu): print("write COUNT differs (extra/missing writes at the end)"); sys.exit(1)
print("cpu trace matches the ISA model exactly")

#!/usr/bin/env python3
"""Tiny assembler + ISA-level simulator for the user's RV32 subset:
add sub slt xor or and | slli srli srai | jalr addi xori ori andi lw | sw | beq bne | jal | lui
Usage: python assemble.py sinc_prog.asm      -> writes sinc_prog.hex and prints listing
"""
import sys, re, math

REG = {f"x{i}": i for i in range(32)}
RT = {"add":(0,0),"sub":(0x20,0),"slt":(0,2),"xor":(0,4),"or":(0,6),"and":(0,7)}   # (f7,f3)
IT = {"addi":0,"xori":4,"ori":6,"andi":7}
SH = {"slli":(0,1),"srli":(0,5),"srai":(0x20,5)}

def reg(s): return REG[s.strip()]
def num(s): return int(s.strip(), 0)

def enc(op, a, pc, labels):
    def imm_or_label(x, rel):
        x = x.strip()
        if x in labels: return labels[x] - pc if rel else labels[x]
        return num(x)
    if op in RT:
        f7,f3 = RT[op]; rd,rs1,rs2 = map(reg,a)
        return (f7<<25)|(rs2<<20)|(rs1<<15)|(f3<<12)|(rd<<7)|0x33
    if op in IT:
        rd,rs1 = reg(a[0]),reg(a[1]); im = num(a[2]); assert -2048<=im<2048, (op,im)
        return ((im&0xfff)<<20)|(rs1<<15)|(IT[op]<<12)|(rd<<7)|0x13
    if op in SH:
        f7,f3 = SH[op]; rd,rs1 = reg(a[0]),reg(a[1]); sh = num(a[2]); assert 0<=sh<32
        return (f7<<25)|(sh<<20)|(rs1<<15)|(f3<<12)|(rd<<7)|0x13
    if op in ("lw","jalr"):
        rd = reg(a[0]); m = re.match(r"(.+)\((x\d+)\)", a[1].strip()); im = num(m.group(1)); rs1 = reg(m.group(2))
        assert -2048<=im<2048
        opc,f3 = (0x03,2) if op=="lw" else (0x67,0)
        return ((im&0xfff)<<20)|(rs1<<15)|(f3<<12)|(rd<<7)|opc
    if op=="sw":
        rs2 = reg(a[0]); m = re.match(r"(.+)\((x\d+)\)", a[1].strip()); im = num(m.group(1)); rs1 = reg(m.group(2))
        assert -2048<=im<2048
        return (((im>>5)&0x7f)<<25)|(rs2<<20)|(rs1<<15)|(2<<12)|((im&0x1f)<<7)|0x23
    if op in ("beq","bne"):
        rs1,rs2 = reg(a[0]),reg(a[1]); im = imm_or_label(a[2], True); assert -4096<=im<4096 and im%2==0
        f3 = 0 if op=="beq" else 1; i = im & 0x1fff
        return (((i>>12)&1)<<31)|(((i>>5)&0x3f)<<25)|(rs2<<20)|(rs1<<15)|(f3<<12)|(((i>>1)&0xf)<<8)|(((i>>11)&1)<<7)|0x63
    if op=="jal":
        rd = reg(a[0]); im = imm_or_label(a[1], True); i = im & 0x1fffff
        return (((i>>20)&1)<<31)|(((i>>1)&0x3ff)<<21)|(((i>>11)&1)<<20)|(((i>>12)&0xff)<<12)|(rd<<7)|0x6f
    if op=="lui":
        rd = reg(a[0]); return ((num(a[1])&0xfffff)<<12)|(rd<<7)|0x37
    raise ValueError(op)

def assemble(src):
    lines=[]; labels={}
    for raw in src.splitlines():
        s = raw.split("#")[0].strip()
        if not s: continue
        while ":" in s:
            lab, s = s.split(":",1); labels[lab.strip()] = len(lines)*4; s = s.strip()
        if s:
            op, _, rest = s.partition(" "); a = [x for x in rest.split(",")] if rest.strip() else []
            # pseudo instructions
            if op=="nop": op,a="addi",["x0","x0","0"]
            if op=="ret": op,a="jalr",["x0","0(x1)"]
            if op=="j":   op,a="jal",["x0",a[0]]
            if op=="call":op,a="jal",["x1",a[0]]
            if op=="mv":  op,a="addi",[a[0],a[1],"0"]
            lines.append((op,a,raw.split("#")[0].strip()))
    words=[enc(op,a,i*4,labels) for i,(op,a,_) in enumerate(lines)]
    return words, lines, labels

# ---------------- ISA-level golden simulator (no pipeline) ----------------
def sx(v,b): return v-(1<<b) if v&(1<<(b-1)) else v
def run(words, dmem, max_steps=2_000_000, trace=None):
    R=[0]*32; pc=0; steps=0; M=lambda v: v&0xffffffff
    while steps<max_steps:
        w = words[pc//4]; opc=w&0x7f; rd=(w>>7)&31; f3=(w>>12)&7; rs1=(w>>15)&31; rs2=(w>>20)&31; f7=w>>25
        a,b = sx(R[rs1],32), sx(R[rs2],32); npc=pc+4; wr=None; steps+=1
        if opc==0x33:
            wr = {(0,0):a+b,(0x20,0):a-b,(0,2):int(a<b),(0,4):a^b,(0,6):a|b,(0,7):a&b}[(f7,f3)]
        elif opc==0x13:
            im=sx(w>>20,12)
            if f3==0: wr=a+im
            elif f3==4: wr=a^im
            elif f3==6: wr=a|im
            elif f3==7: wr=a&im
            elif f3==1: wr=a<<rs2
            elif f3==5: wr=(M(a)>>rs2) if f7==0 else (a>>rs2)
        elif opc==0x03: wr=dmem.get(M(a+sx(w>>20,12))>>2,0)
        elif opc==0x23:
            im=sx(((w>>25)<<5)|((w>>7)&31),12); dmem[M(a+im)>>2]=M(b)
        elif opc==0x63:
            im=sx((((w>>31)&1)<<12)|(((w>>7)&1)<<11)|(((w>>25)&0x3f)<<5)|(((w>>8)&0xf)<<1),13)
            if (f3==0 and a==b) or (f3==1 and a!=b): npc=pc+im
        elif opc==0x6f:
            im=sx((((w>>31)&1)<<20)|(((w>>12)&0xff)<<12)|(((w>>20)&1)<<11)|(((w>>21)&0x3ff)<<1),21)
            wr=pc+4; npc=pc+im
        elif opc==0x67: wr=pc+4; npc=M(a+sx(w>>20,12))&~1
        elif opc==0x37: wr=w&0xfffff000
        if wr is not None and rd!=0:
            R[rd]=M(wr)
            if trace is not None: trace.append((pc,rd,M(wr)))
        if npc==pc: return R, steps          # jal x0,self  => finished
        pc=npc
    raise RuntimeError("did not finish")

if __name__=="__main__":
    src=open(sys.argv[1]).read(); words,lines,labels=assemble(src)
    out=sys.argv[1].rsplit(".",1)[0]+".hex"
    open(out,"w").write("\n".join(f"{w:08x}" for w in words)+"\n")
    print(f"{len(words)} instructions -> {out}")
    inv={v:k for k,v in labels.items()}
    for i,(op,a,txt) in enumerate(lines):
        print(f"({i*4:03x}) {words[i]:08x}  {(inv.get(i*4,'')+':'):<8} {txt}")

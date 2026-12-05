def I(op,rd,f3,rs1,imm): return ((imm&0xfff)<<20)|(rs1<<15)|(f3<<12)|(rd<<7)|op
def addi(rd,rs1,imm): return I(0x13,rd,0,rs1,imm)
def lw(rd,imm,rs1): return I(0x03,rd,2,rs1,imm)
def lui(rd,imm20): return ((imm20&0xfffff)<<12)|(rd<<7)|0x37
def sw(rs2,imm,rs1): return (((imm>>5)&0x7f)<<25)|(rs2<<20)|(rs1<<15)|(2<<12)|((imm&0x1f)<<7)|0x23
def add(rd,rs1,rs2): return (rs2<<20)|(rs1<<15)|(rd<<7)|0x33
def jal(rd,off):
    o=off&0x1fffff
    return (((o>>20)&1)<<31)|(((o>>1)&0x3ff)<<21)|(((o>>11)&1)<<20)|(((o>>12)&0xff)<<12)|(rd<<7)|0x6f
mem={}
def put(addr,w): mem[addr//4]=w&0xffffffff
p=0x000
prog=[addi(2,0,0x123), sw(2,0,0),            # RAM[0x000]=0x123
      addi(3,0,0x456), sw(3,0x100,0),        # RAM[0x100]=0x456  (same D-cache line index as 0x000 when 64 lines)
      addi(4,0,0x789), lui(5,1), sw(4,-4,5), # RAM[0xFFC]=0x789  (x5 = 0x1000)
      lw(6,0,0),                             # x6 = 0x123  (miss, fills line)
      lw(7,0x100,0),                         # x7 = 0x456  (conflict-evicts line when index bits small)
      lw(8,0,0),                             # x8 = 0x123  (reload after eviction)
      lw(9,-4,5)]                            # x9 = 0x789
for w in prog: put(p,w); p+=4
put(p, jal(0, 0xC00-p))                      # jump into the top of a 4 KB ROM
p=0xC00
for w in [addi(10,0,0x5A), sw(10,0x7F0,0), lw(11,0x7F0,0), add(12,10,11), jal(0,0)]:  # lw->add = load-use hazard
    put(p,w); p+=4
n=max(mem)+1
open('test.hex','w').write('\n'.join('%08x'%mem.get(i,0) for i in range(n))+'\n')
print(n,"words, last code at 0x%x"%(4*(n-1)))

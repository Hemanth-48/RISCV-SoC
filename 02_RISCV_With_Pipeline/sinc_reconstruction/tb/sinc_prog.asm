# ---------------------------------------------------------------------------
# Sinc reconstruction (4x interpolation) on the 5-stage RV32 core
#   y[k] = ( sum_{n=0..7} x[n] * h[|k-4n|] ) >>> 14 ,  k = 0..31
#   x[n]  : 8 samples, Q14        at byte 0x000 (words 0..7)
#   h[i]  : sinc(i/4), Q14        at byte 0x040 (words 16..47)
#   y[k]  : reconstructed, Q14    at byte 0x100 (words 64..95)
#   done flag = 1 written to byte 0x200 (word 128)
# Register use: x1 ra | x2 k | x3 n | x6 acc | x7,x8,x9 temps
#               mul(x10,x11)->x12, clobbers x10,x11,x13,x14
# ---------------------------------------------------------------------------
main:
    addi x2, x0, 0            # k = 0
kloop:
    addi x3, x0, 0            # n = 0
    addi x6, x0, 0            # acc = 0
nloop:
    slli x7, x3, 2            # 4n
    sub  x7, x2, x7           # m = k - 4n
    slt  x8, x7, x0           # m < 0 ?
    beq  x8, x0, pos
    sub  x7, x0, x7           # m = -m   (|m|)
pos:
    slli x7, x7, 2            # byte offset of h[|m|]
    lw   x11, 64(x7)          # b = h[|m|]
    slli x9, x3, 2
    lw   x10, 0(x9)           # a = x[n]
    call mul                  # x12 = a*b
    add  x6, x6, x12          # acc += a*b
    addi x3, x3, 1
    addi x9, x0, 8
    bne  x3, x9, nloop
    srai x6, x6, 14           # back to Q14
    slli x7, x2, 2
    sw   x6, 256(x7)          # y[k]
    addi x2, x2, 1
    addi x9, x0, 32
    bne  x2, x9, kloop
    addi x9, x0, 1
    sw   x9, 512(x0)          # done flag
done:
    j done

# ---- signed multiply by shift-and-add: x12 = x10 * x11 (|x11| < 2^15) ----
mul:
    add  x12, x0, x0          # product = 0
    slt  x14, x11, x0         # sign of b
    beq  x14, x0, mloop
    sub  x11, x0, x11         # b = |b|
mloop:
    beq  x11, x0, mdone
    andi x13, x11, 1
    beq  x13, x0, mskip
    add  x12, x12, x10
mskip:
    slli x10, x10, 1
    srli x11, x11, 1
    j mloop
mdone:
    beq  x14, x0, mret
    sub  x12, x0, x12         # negate if b was negative
mret:
    ret

# RV32I arithmetic test program
.text
_start:
    addi x1, x0, 10
    addi x2, x0, 5
    add  x3, x1, x2
    sub  x4, x1, x2
    and  x5, x1, x2
    or   x6, x1, x2

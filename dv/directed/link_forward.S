# A jal, once the BTB has learned it, whose target instruction reads the return address straight away.
#include "common.inc"
_start:
    li   s0, 6
    li   a0, 0
loop:
    addi a0, a0, 1
    nop
    jal  ra, target
    nop
    nop
target:
    addi a1, ra, 0
    add  a0, a0, a1
    addi s0, s0, -1
    bnez s0, loop
    FINISH

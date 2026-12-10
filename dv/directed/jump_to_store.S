# A jump, once the BTB has learned it, whose target instruction is a store.
#include "common.inc"
_start:
    la   s1, buffer
    li   s0, 6
    li   a0, 0
loop:
    addi a0, a0, 1
    nop
    j    target
    nop
    nop
target:
    sw   a0, 0(s1)
    lw   a1, 0(s1)
    addi a1, a1, 1
    addi s0, s0, -1
    bnez s0, loop
    FINISH
.section .data
.align 4
buffer: .word 0, 0, 0, 0

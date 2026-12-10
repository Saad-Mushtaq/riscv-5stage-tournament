# A function called from two places: its return must go back to the right caller each time.
#include "common.inc"
_start:
    li   a0, 0
    li   a1, 0
    li   a2, 0
    li   s0, 6
loop:
    jal  ra, func
    addi a0, a0, 1           # only after the first call
    nop
    nop
    jal  ra, func
    addi a1, a1, 16          # only after the second call
    nop
    nop
    addi s0, s0, -1
    bnez s0, loop
    FINISH
func:
    addi a2, a2, 1
    nop
    nop
    ret

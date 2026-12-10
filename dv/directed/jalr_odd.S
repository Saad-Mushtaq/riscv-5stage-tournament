# The spec says jalr clears bit 0 of its target, so an odd address must land on the even one.
#include "common.inc"
_start:
    la   t0, target
    addi t0, t0, 1
    jalr ra, 0(t0)
    nop
    nop
target:
    auipc a0, 0              # reads the pc
    addi a1, ra, 0
    FINISH

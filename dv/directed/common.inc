# Shared by the directed tests: FINISH ends the program on both Spike and the core.
.macro FINISH
    la   t0, tohost          # tells Spike to exit
    li   t1, 1
    sw   t1, 0(t0)
    ecall                    # the core's testbench and compare.py stop here
1:  j    1b
.endm

.section .tohost, "aw"
.align 6
.global tohost
tohost: .dword 0
.align 6
.global fromhost
fromhost: .dword 0
.section .text
.global _start

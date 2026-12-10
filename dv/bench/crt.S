.section .text.start, "ax"
.globl _start
_start:
    la   sp, _end
    li   t0, 65536
    add  sp, sp, t0
    andi sp, sp, -16
    call main
    la   t0, tohost
    li   t1, 1
    sw   t1, 0(t0)
    ecall
1:  j    1b
.section .tohost, "aw"
.align 6
.global tohost
tohost: .dword 0
.align 6
.global fromhost
fromhost: .dword 0

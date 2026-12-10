
    li s0, 0                 # Load address of array into s0
    li t1, 10                # Load size of the array into t1
    
    li t0 2
    sw t0 0(s0)
    
    li t0 4
    sw t0 4(s0)
    
    li t0 1
    sw t0 8(s0)
    
    li t0 5
    sw t0 12(s0)
    
    li t0 0
    sw t0 16(s0)
    
    li t0 9
    sw t0 20(s0)
    
    li t0 13
    sw t0 24(s0)
    
    li t0 10
    sw t0 28(s0)
    
    li t0 20
    sw t0 32(s0)
    
    li t0 8
    sw t0 36(s0)
    
    li t0, 0                     # Initialize i = 0

outer_loop:
    bge t0, t1, exit_outer_loop  # If i >= size, exit outer loop
    add t2, x0, x0               # Initialize j = 0
    sub t3, t1, t0
    addi t3, t3, -1             

inner_loop:
    bge t2, t3, exit_inner_loop  
    addi t4, t2, 1
    slli t5, t2, 2         # j * 4
    slli t4, t4, 2         # (j+1) * 4 
    add t5, s0, t5         # Address of array[j]
    add t4, s0, t4         # Address of array[j+1]
    lw s1, 0(t5)           
    lw s2, 0(t4)          
    blt s1, s2, skip_swap 
    sw s2, 0(t5)
    sw s1, 0(t4)
skip_swap:
    addi t2, t2, 1   # Increment j
    j inner_loop     # Repeat inner loop

exit_inner_loop:
    addi t0, t0, 1   # Increment i
    j outer_loop     # Repeat outer loop

exit_outer_loop:
lw s2 0(s0)
lw s3 4(s0)
lw s4 8(s0)
lw s4 12(s0)
lw s5 16(s0)
lw s6 20(s0)
lw s7 24(s0)
lw s8 28(s0)
lw s9 32(s0)
lw s10 36(s0)
lw s11 40(s0)
lw t3 44(s0)
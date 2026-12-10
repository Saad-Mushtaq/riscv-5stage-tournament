main:
    # Initialize local variables
    li t0, 0               # t0 (a) = 0
    li t1, 0               # t1 (i) = 0

    # Loop: for (i = 0; i < 100; i++)   
    li t2, 100  # Load constant 100 into t2
loop:           
    bge t1, t2, end_loop  # if (i >= 100) break
    addi t0, t0, 1         # a = a + 1
    addi t1, t1, 1         # i = i + 1
    j loop                 # Jump to start of loop

end_loop:

    # Exit the program (typically used in simulators or environments)
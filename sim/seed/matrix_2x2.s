    .text
    .globl main
main:
    # Load matrix A values into registers
    li t0, 1            # a11 = 1
    li t1, 2            # a12 = 2
    li t2, 3            # a21 = 3
    li t3, 4            # a22 = 4

    # Load matrix B values into registers
    li s0, 5            # b11 = 5
    li s1, 6            # b12 = 6
    li s2, 7            # b21 = 7
    li s3, 8            # b22 = 8

    # Calculate c11 = (a11 * b11) + (a12 * b21)
    li s10, 0           # s10 = c11 (initialize c11 to 0)
    mv s5, t0           # s5 = a11 (temporary for a11)
    mv s6, s0           # s6 = b11 (temporary for b11)
    
    # c11 = a11 * b11
multiply_c11_b11:
    beqz s6, add_c11_b21  # if b11 == 0, jump to next part
    add s10, s10, s5      # c11 += a11
    addi s6, s6, -1       # b11--
    j multiply_c11_b11    # loop until b11 == 0

add_c11_b21:
    mv s6, t1           # s6 = a12 (temporary for a12)
    mv s7, s2           # s7 = b21 (temporary for b21)

multiply_c11_b21:
    beqz s7, calc_c12   # if b21 == 0, jump to c12 calculation
    add s10, s10, s6    # c11 += a12
    addi s7, s7, -1     # b21--
    j multiply_c11_b21  # loop until b21 == 0

    # c11 is now in s10

calc_c12:
    li s8, 0            # s8 = c12 (initialize c12 to 0)
    mv s6, t0           # s6 = a11 (temporary for a11)
    mv s7, s1           # s7 = b12 (temporary for b12)

multiply_c12_b12:
    beqz s7, add_c12_b22  # if b12 == 0, jump to next part
    add s8, s8, s6        # c12 += a11
    addi s7, s7, -1       # b12--
    j multiply_c12_b12    # loop until b12 == 0

add_c12_b22:
    mv s6, t1           # s6 = a12 (temporary for a12)
    mv s7, s3           # s7 = b22 (temporary for b22)

multiply_c12_b22:
    beqz s7, calc_c21   # if b22 == 0, jump to c21 calculation
    add s8, s8, s6      # c12 += a12
    addi s7, s7, -1     # b22--
    j multiply_c12_b22  # loop until b22 == 0

    # c12 is now in s8

calc_c21:
    li s9, 0            # s9 = c21 (initialize c21 to 0)
    mv s6, t2           # s6 = a21 (temporary for a21)
    mv s7, s0           # s7 = b11 (temporary for b11)

multiply_c21_b11:
    beqz s7, add_c21_b21  # if b11 == 0, jump to next part
    add s9, s9, s6        # c21 += a21
    addi s7, s7, -1       # b11--
    j multiply_c21_b11    # loop until b11 == 0

add_c21_b21:
    mv s6, t3           # s6 = a22 (temporary for a22)
    mv s7, s2           # s7 = b21 (temporary for b21)

multiply_c21_b21:
    beqz s7, calc_c22   # if b21 == 0, jump to c22 calculation
    add s9, s9, s6      # c21 += a22
    addi s7, s7, -1     # b21--
    j multiply_c21_b21  # loop until b21 == 0

    # c21 is now in s9

calc_c22:
    li s4, 0            # Reuse s4 for c22 (initialize c22 to 0)
    mv s6, t2           # s6 = a21 (temporary for a21)
    mv s7, s1           # s7 = b12 (temporary for b12)

multiply_c22_b12:
    beqz s7, add_c22_b22  # if b12 == 0, jump to next part
    add s4, s4, s6        # c22 += a21
    addi s7, s7, -1       # b12--
    j multiply_c22_b12    # loop until b12 == 0

add_c22_b22:
    mv s6, t3           # s6 = a22 (temporary for a22)
    mv s7, s3           # s7 = b22 (temporary for b22)

multiply_c22_b22:
    beqz s7, end        # if b22 == 0, finish
    add s4, s4, s6      # c22 += a22
    addi s7, s7, -1     # b22--
    j multiply_c22_b22  # loop until b22 == 0

end:
    # Now the results are stored as follows:
    # s10 = c11
    # s8  = c12
    # s9  = c21
    # s4  = c22

    # Exit the program
    li a7, 10           # System call for exit
    ecall

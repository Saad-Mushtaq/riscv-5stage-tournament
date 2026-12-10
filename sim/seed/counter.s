
main:
    # Initialize registers
    li t0, 0          # Initialize counter to 0
    li t1, 60         # Set limit to 60

count_loop:
    # Print current counter value
    mv a0, t0         # Move counter value into a0 (for printing)
    li a7, 1          # Load system call number (1 = print integer)
    ecall             # Make system call to print counter

    # Simulate a short delay
    li t2, 10     # Set delay counter
delay_loop:
    addi t2, t2, -1   # Decrement delay counter
    bnez t2, delay_loop  # Continue delay loop until t2 == 0

    # Increment counter
    addi t0, t0, 1    # Increment counter by 1

    # Check if counter reached 60
    bge t0, t1, reset_counter  # If t0 >= 60, reset counter

    j count_loop      # Repeat loop

reset_counter:
    li t0, 0          # Reset counter to 0
    j count_loop      # Continue the counting loop

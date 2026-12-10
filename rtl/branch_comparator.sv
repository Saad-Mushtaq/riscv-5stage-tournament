`timescale 1ns / 1ps

module branch_comparator(
    input [31:0] A,
    input [31:0] B,
    input BrUn,
    output logic BrEq,
    output logic BrLt
    );

    always_comb
    begin
        BrEq=(A==B);
        if (BrUn)
        begin
            BrLt = (A < B); // Unsigned comparison
        end
        else
        begin
            BrLt = ($signed(A) < $signed(B)); // Signed comparison
        end    
    end
endmodule

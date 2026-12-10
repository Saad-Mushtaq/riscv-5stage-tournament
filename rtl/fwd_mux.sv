`timescale 1ns / 1ps

module fwd_mux(
    input [1:0] sel,
    input [31:0] in1, 
    input [31:0] in2,   // data from data memory
    input [31:0] in3,
    output logic [31:0] out
    );

    always_comb
    begin
        casex (sel)
            2'b00:out=in1;
            2'b01:out=in2;
            2'b10:out=in3;
            default:out=32'bX;
        endcase
    end
endmodule

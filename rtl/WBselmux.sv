`timescale 1ns / 1ps

module WBselmux(
    input [1:0] WBsel,
    input [31:0] ALU_out, // data from ALU
    input [31:0] dataR,   // data from data memory
    input [31:0] adress_jump,
    output logic [31:0] datawrf
    );

    always_comb
    begin
        casex (WBsel)
            2'b00:datawrf=dataR;
            2'b01:datawrf=ALU_out;
            2'b10:datawrf=adress_jump;
            default:datawrf=32'bX;
        endcase
    end
endmodule

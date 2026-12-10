`timescale 1ns / 1ps

module Immediate_gen(
    //input [11:0]imm,
    input [2:0] Immsel,
    input [31:0] instruction,
    output logic [31:0] out_imm
);

always_comb
begin
    case (Immsel[2:0])
        3'b001: out_imm = {{20{instruction[31]}}, instruction[31:20]}; // I-type
        3'b010: out_imm = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]}; // S-type
        3'b011: out_imm = {instruction[31:12], 12'b0}; // U-type
        3'b100: out_imm = {{12{instruction[31]}}, instruction[19:12], instruction[20], instruction[30:21], 1'b0}; // J-type
        3'b101: out_imm = {{20{instruction[31]}}, instruction[7], instruction[30:25], instruction[11:8], 1'b0}; // B-type
        default: out_imm = 32'bx;
    endcase
end    
endmodule
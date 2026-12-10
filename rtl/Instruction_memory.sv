`timescale 1ns / 1ps

module Instruction_memory #(parameter IMEM_DEPTH=64)(
    input [31:0] addr,
    output logic [31:0] instr
);

logic [31:0] instr_mem [0:IMEM_DEPTH-1];
logic [31:0] pc_addr;

always_comb
begin
    pc_addr=addr>>2;
    instr=instr_mem[pc_addr];
end
endmodule

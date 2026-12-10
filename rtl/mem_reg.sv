`timescale 1ns / 1ps

module mem_reg(
    input clk,
    input reset,
    input [31:0] pc,
    input [31:0] alu_out,
    input [31:0] data2,
    input RegWEn,
    input [4:0] rsw,         
    input MemRW,
    input MemRead,
    input [1:0] WBsel,
    input [2:0] funct3,
    output logic [31:0] pc_reg_mem,
    output logic [31:0] alu_out_reg_mem,
    output logic [31:0] data2_reg_mem,
    output logic [4:0] rsw_reg_mem,
    output logic [2:0] funct3_reg_mem,
    output logic RegWEn_reg_mem,
    output logic MemRW_reg_mem,
    output logic MemRead_reg_mem,
    output logic [1:0] WBsel_reg_mem

    );

always_ff@(posedge clk)
begin
    if(!reset)
    begin
        pc_reg_mem<=0;
        alu_out_reg_mem<=0;
        data2_reg_mem<=0;
        rsw_reg_mem<=0;
        RegWEn_reg_mem<=0;
        MemRW_reg_mem<=0;
        WBsel_reg_mem<=0;
        funct3_reg_mem<=0;
        MemRead_reg_mem<=0;
    end
    else
    begin
        pc_reg_mem<=pc;
        alu_out_reg_mem<=alu_out;
        data2_reg_mem<=data2;
        rsw_reg_mem<=rsw;
        RegWEn_reg_mem<=RegWEn;
        MemRW_reg_mem<=MemRW;
        WBsel_reg_mem<=WBsel;
        funct3_reg_mem<=funct3;
        MemRead_reg_mem<=MemRead;
    end
end
endmodule

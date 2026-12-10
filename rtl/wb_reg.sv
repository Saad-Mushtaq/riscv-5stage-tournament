`timescale 1ns / 1ps

module wb_reg(
    input clk,
    input reset,
    input [31:0] pc,
    input [31:0] alu_out,
    input [31:0] dataR,
    input [4:0] rsw,
    input [1:0] WBsel,
    input RegWEn,
    output logic [31:0] pc_reg_wb,
    output logic [31:0] alu_out_reg_wb,
    output logic [31:0] dataR_reg_wb,
    output logic [4:0] rsw_reg_wb,
    output logic RegWEn_reg_wb,
    output logic [1:0] WBsel_reg_wb
    );

always_ff@(posedge clk)
begin
    if(!reset)
    begin
        pc_reg_wb<=0;
        alu_out_reg_wb<=0;
        dataR_reg_wb<=0;
        rsw_reg_wb<=0;
        WBsel_reg_wb<=0;
        RegWEn_reg_wb<=0;
    end
    else
    begin
        pc_reg_wb<=pc;
        alu_out_reg_wb<=alu_out;
        dataR_reg_wb<=dataR;
        rsw_reg_wb<=rsw;
        WBsel_reg_wb<=WBsel;
        RegWEn_reg_wb<=RegWEn;
    end
end
endmodule

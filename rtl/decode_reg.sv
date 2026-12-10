`timescale 1ns / 1ps

module decode_reg (
    input clk,
    input reset,
    input stall,
    input flush, 
    input [31:0] pc,
    input [31:0] data1,
    input [31:0] data2,
    input [31:0] imm,
    input [4:0] rsw,
    input [4:0] rs1,
    input [4:0] rs2,
    input BrUn,
    input RegWEn,      
    input Asel,
    input Bsel,
    input PCsel,    
    input MemRW,
    input MemRead,
    input [3:0] ALU_sel,
    input [1:0] WBsel,
    input [2:0] funct3,
    input        br_flag,
    input [7:0] index_ght_out,
    input [7:0] index_lht_out,
    input br_predicted,
    input [1:0] gl_predicted,
    input [31:0] target_address,
    input [6:0] opcode,
    output logic BrUn_reg_id,
    output logic RegWEn_reg_id,
    output logic Asel_reg_id,
    output logic Bsel_reg_id,
    output logic PCsel_reg_id,
    output logic MemRW_reg_id,
    output logic MemRead_reg_id,
    output logic [3:0] ALU_sel_reg_id,
    output logic [1:0] WBsel_reg_id,
    output logic [31:0] pc_reg_id,
    output logic [31:0] data1_reg_id,
    output logic [31:0] data2_reg_id,
    output logic [31:0] imm_reg_id,
    output logic [4:0] rsw_reg_id,
    output logic [4:0] rs1_reg_id,
    output logic [4:0] rs2_reg_id,
    output logic [2:0] funct3_reg_id,
    output logic br_flag_out_reg_id,
    output logic [7:0] index_ght_out_reg_id,
    output logic [7:0] index_lht_out_reg_id,
    output logic [31:0] target_address_reg_id,
    output logic [1:0] gl_predicted_reg_id,
    output logic br_predicted_reg_id,
    output logic [6:0] opcode_reg_id
);

always_ff@(posedge clk)
begin
    if(!reset)
    begin
        pc_reg_id<=0;
        data1_reg_id<=0;
        data2_reg_id<=0;
        imm_reg_id<=0;
        rsw_reg_id<=0;
        rs1_reg_id<=0;
        rs2_reg_id<=0;
        BrUn_reg_id<=0;
        RegWEn_reg_id<=0;
        Asel_reg_id<=0;
        Bsel_reg_id<=0;
        PCsel_reg_id<=0;
        MemRW_reg_id<=0;
        ALU_sel_reg_id<=0;
        WBsel_reg_id<=0;
        funct3_reg_id<=0;
        MemRead_reg_id<=0;
        br_flag_out_reg_id<=0;
        index_ght_out_reg_id<=0;
        index_lht_out_reg_id<=0;
        br_predicted_reg_id<=0;
        gl_predicted_reg_id<=0;
        target_address_reg_id<=0;
        opcode_reg_id<=0;
    end

    else if(stall || flush)
    begin
        pc_reg_id<=0;
        data1_reg_id<=0;
        data2_reg_id<=0;
        imm_reg_id<=0;
        rsw_reg_id<=0;
        rs1_reg_id<=0;
        rs2_reg_id<=0;
        BrUn_reg_id<=0;
        RegWEn_reg_id<=0;
        Asel_reg_id<=0;
        Bsel_reg_id<=0;
        PCsel_reg_id<=0;
        MemRW_reg_id<=0;
        ALU_sel_reg_id<=0;
        WBsel_reg_id<=0;
        funct3_reg_id<=0;
        MemRead_reg_id<=0;
        br_flag_out_reg_id<=0;
        index_ght_out_reg_id<=0;
        index_lht_out_reg_id<=0;
        br_predicted_reg_id<=0;
        gl_predicted_reg_id<=0;
        target_address_reg_id<=0;
        opcode_reg_id<=0;
    end

    else
    begin
        pc_reg_id<=pc;
        data1_reg_id<=data1;
        data2_reg_id<=data2;
        imm_reg_id<=imm;
        rsw_reg_id<=rsw;
        rs1_reg_id<=rs1;
        rs2_reg_id<=rs2;
        BrUn_reg_id<=BrUn;
        RegWEn_reg_id<=RegWEn;
        Asel_reg_id<=Asel;
        Bsel_reg_id<=Bsel;
        PCsel_reg_id<=PCsel;
        MemRW_reg_id<=MemRW;
        ALU_sel_reg_id<=ALU_sel;
        WBsel_reg_id<=WBsel;
        funct3_reg_id<=funct3;
        MemRead_reg_id<=MemRead;
        br_flag_out_reg_id<=br_flag;
        index_ght_out_reg_id<=index_ght_out;
        index_lht_out_reg_id<=index_lht_out;
        br_predicted_reg_id<=br_predicted;
        gl_predicted_reg_id<=gl_predicted;
        target_address_reg_id<=target_address;
        opcode_reg_id<=opcode;
    end
end
//end
endmodule
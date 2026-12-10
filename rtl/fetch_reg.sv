`timescale 1ns / 1ps

module fetch_reg (
    input clk,  
    input reset,
    input [31:0] instruction,
    input [2:0] funct3,
    input [31:0] pc,
    input stall,
    input flush,
    input [5:0] index_ght_out,
    input [5:0] index_lht_out,
    input br_predicted,
    input [31:0] target_address,
    output logic [31:0] instruction_reg_if,
    output logic [2:0] funct3_reg_if,
    output logic [31:0] pc_reg_if,
    output logic [5:0] index_ght_out_reg_if,
    output logic [5:0] index_lht_out_reg_if,
    output logic [31:0] target_address_reg_if,
    output logic br_predicted_reg_if
);

always_ff @( posedge clk )
begin
    if(stall)
    begin
        instruction_reg_if<=instruction_reg_if;
        pc_reg_if<=pc_reg_if;
        funct3_reg_if<=funct3_reg_if;
        index_ght_out_reg_if<=index_ght_out_reg_if;
        index_lht_out_reg_if<=index_lht_out_reg_if;
        br_predicted_reg_if<=br_predicted_reg_if;
        target_address_reg_if<=target_address_reg_if;
    end
    else
    begin
        if(!reset)
        begin
            instruction_reg_if<=0;
            pc_reg_if<=0;
            funct3_reg_if<=0;
            index_ght_out_reg_if<=0;
            index_lht_out_reg_if<=0;
            br_predicted_reg_if<=0;
            target_address_reg_if<=0;
        end
         
        else if(flush)
        begin
            instruction_reg_if<=0;
            pc_reg_if<=0;
            funct3_reg_if<=0;
            index_ght_out_reg_if<=0;
            index_lht_out_reg_if<=0;
            br_predicted_reg_if<=0;
            target_address_reg_if<=0;
        end 
        
        else
        begin
            instruction_reg_if<=instruction;
            pc_reg_if<=pc;
            funct3_reg_if<=funct3;
            index_ght_out_reg_if<=index_ght_out;
            index_lht_out_reg_if<=index_lht_out;
            br_predicted_reg_if<=br_predicted;
            target_address_reg_if<=target_address;
        end
    end
end
endmodule
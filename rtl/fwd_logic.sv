`timescale 1ns / 1ps

module fwd_logic(
    input [4:0] rs1_reg_id,
    input [4:0] rs2_reg_id,
    input [4:0] rsw_reg_mem,
    input [4:0] rsw_reg_wb,
    input RegWEn_reg_mem,
    input RegWEn_reg_wb,
    output logic [1:0] fwd_A,
    output logic [1:0] fwd_B
    );

    always_comb
    begin
        if(((rs1_reg_id==rsw_reg_mem) && RegWEn_reg_mem) && rs1_reg_id!=0 )
        begin
            fwd_A=2'b01;                                                       // alu_out_reg
        end
        else if(((rs1_reg_id==rsw_reg_wb) && RegWEn_reg_wb) && rs1_reg_id!=0)
        begin
            fwd_A=2'b00;                                                         //dataW
        end
        else
        begin
            fwd_A=2'b10;
        end

        if(((rs2_reg_id==rsw_reg_mem) && (RegWEn_reg_mem) ) && (rs2_reg_id!=0 ))
        begin
            fwd_B=2'b01;
        end
        else if(((rs2_reg_id==rsw_reg_wb) && (RegWEn_reg_wb) ) && (rs2_reg_id!=0))
        begin
            fwd_B=2'b00;
        end
        else
        begin
            fwd_B=2'b10;
        end
    end
endmodule

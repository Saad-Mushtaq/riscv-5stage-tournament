`timescale 1ns / 1ps

module hazard_detection (
    input [4:0] rs1,
    input [4:0] rs2,
    input [4:0] rsw_reg_id,
    input MemRead,
    input PCsel,
    input mispredict_i,
    output logic stall,
    output logic flush
);

always_comb
begin
    if(MemRead==1 &&(rsw_reg_id==rs1 || rsw_reg_id==rs2))
    begin
        stall=1'b1;
    end
    else
    begin
        stall=1'b0;
    end

    if(mispredict_i)
    begin
        flush=1'b1;
    end
    else
    begin
        flush=1'b0;
    end
end





endmodule
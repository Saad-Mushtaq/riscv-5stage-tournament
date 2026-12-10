`timescale 1ns / 1ps

module branch_control(
    input [2:0] funct3,
    input br_flag,
    input BrEq,
    input BrLt,
    input PCsel_in,
    output logic PCsel_out,
    output logic br_taken
    );
always_comb
begin
    if(br_flag)
    begin
        case({funct3[2],funct3[0]})
            2'b00:begin
                if(BrEq)
                begin
                    PCsel_out=1'b1;
                    br_taken=1'b1;
                end
                else
                begin
                    PCsel_out=PCsel_in;
                    br_taken=1'b0;
                end
            end

            2'b01:begin
                if(!BrEq)
                begin
                    PCsel_out=1'b1;
                    br_taken=1'b1;
                end
                else
                begin
                    PCsel_out=PCsel_in;
                    br_taken=1'b0;
                end
            end

            2'b10:begin
                if(BrLt)
                begin
                    PCsel_out=1'b1;
                    br_taken=1'b1;
                end
                else
                begin
                    PCsel_out=PCsel_in;
                    br_taken=1'b0;
                end
            end

            2'b11:begin
                if(!BrLt)
                begin
                    PCsel_out=1'b1;
                    br_taken=1'b1;
                end
                else
                begin
                    PCsel_out=PCsel_in;
                    br_taken=1'b0;
                end
            end
        endcase
    end
    else
    begin
    PCsel_out=PCsel_in;
    br_taken=1'b0;
    end
end
endmodule

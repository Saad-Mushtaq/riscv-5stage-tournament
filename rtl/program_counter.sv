`timescale 1ns / 1ps

module program_counter #(parameter PROG_VALUE=131072)(
    input clk,
    input reset,
    input [31:0] next_addr,
    input stall,
    output logic [31:0] adress,
    output logic [31:0] adress_jump
);

assign adress_jump=adress+4;

always_ff@(posedge clk)
begin
    if(stall)
    begin
        adress<=adress;
    end
    else
    begin
        if(!reset)
        begin
            adress<=32'h00000000;
        end
        
       else
        begin
            adress<=next_addr;
        end
    end
end
endmodule
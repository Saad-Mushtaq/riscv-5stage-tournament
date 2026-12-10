`timescale 1ns / 1ps

module reg_file#(parameter REGF_WIDTH=32, DEPTH=32)(
    input clk,reset,
    input [4:0] rs1,
    input [4:0] rs2,
    input [4:0] rsW,
    input [REGF_WIDTH-1:0] dataW,
    input RegWEn,
    output logic [REGF_WIDTH-1:0]data1,
    output logic [REGF_WIDTH-1:0]data2
    );

    logic [REGF_WIDTH-1:0] register_file [0:DEPTH-1];
    
	integer i;
    initial
    begin
    //$readmemb("test_rf.mem", register_file);
	for(i=0; i<DEPTH; i++)
	begin
		register_file[i]=32'b0;
	end   
    end
    
    always_comb
    begin
        data1 = (rs1==0)? 0: register_file[rs1];
        data2 = (rs2==0)? 0: register_file[rs2];
    end

    always_ff @(negedge clk)
    begin
    if(!reset)
    begin
        register_file = '{default : 0};
    end
    else if(RegWEn && rsW!=0)
            register_file[rsW]<=dataW;
        else
            register_file[rsW]<=register_file[rsW];
    end
endmodule

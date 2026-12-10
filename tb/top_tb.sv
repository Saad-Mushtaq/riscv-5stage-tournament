`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06/10/2024 10:44:38 PM
// Design Name: 
// Module Name: top_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


 module top_tb;

    logic clk;
    logic reset;
    int cycles=0;
    int flush_count=0;
    int branch_count=0;
    int predict_taken_count=0;
    int predict_not_taken_count=0;
    int mispredict_count=0;
    int br_taken_count=0;
    int br_not_taken_count=0;

    top DUT (.clk(clk),.reset(reset));
    initial
    begin
        clk=1'b1;
        forever
        begin
         #20 clk=~clk;
        end
    end

    initial
    begin
        reset=1'b1;
		  #40
        reset=1'b0;
        #40
        reset=1'b1;
        #10000000
        $display("Simulation Timed out");  
        $finish;
   end

    initial
    begin
        $readmemh("test3.mem", DUT.IMEM.instr_mem);

    end

    initial begin 
        forever begin 
        @(posedge clk)
            if(DUT.DMEM.data_memory[11'h7FC>>2] == 32'h32B1ADCF)
            begin 
                $display("Simulation Exit Command Received ... ");
                $display("Ending the simulation ... ");
                $display("Cycles = %0d, Branch_Instructions = %0d, Predict_Taken = %0d, Predict_not_taken = %0d, Mispredictions = %0d, actual taken = %0d, actual not taken = %0d, flushes = %0d",cycles,branch_count,predict_taken_count,predict_not_taken_count,mispredict_count,br_taken_count,br_not_taken_count,flush_count);
                $finish;
            end
        end
    end


    initial 
    begin
        forever
        begin
            @(posedge clk)
            cycles++;
            if(DUT.opcode_reg_id == 7'b1100111 || DUT.opcode_reg_id == 7'b1101111 || DUT.opcode_reg_id == 7'b1100011)
            begin
                branch_count++;

                if(DUT.mispredict_i)
                begin
                    mispredict_count++;
                end

                if(DUT.br_predicted_reg_id)
                begin
                    predict_taken_count++;
                end
                else
                begin
                    predict_not_taken_count++;
                end

                if(DUT.exe_br_taken)
                begin
                    br_taken_count++;
                end

                else
                begin
                    br_not_taken_count++;
                end

                if(DUT.flush)
                begin
                    flush_count++;
                end
                 $display("Cycles = %0d, Branch_Instructions = %0d, Predict_Taken = %0d, Predict_not_taken = %0d, Mispredictions = %0d, actual taken = %0d, actual not taken = %0d, flushes = %0d",cycles,branch_count,predict_taken_count,predict_not_taken_count,mispredict_count,br_taken_count,br_not_taken_count,flush_count);
            end
            
            
        end
    end
endmodule

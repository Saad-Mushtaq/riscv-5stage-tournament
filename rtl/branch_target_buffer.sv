`timescale 1ns / 1ns

module branch_target_buffer#(parameter DATA_WIDTH = 32, index_bits=6, tag_bits=24, data_bits=32, lru_bits=3) (
    input logic clk_i,
    input logic rst_i,
    input logic [31:0] pc_i,
    input logic [31:0] exe_pc_i,
    input logic [DATA_WIDTH-1:0] exe_target_addr_i,
    input logic exe_mispredict_i,
    input logic [6:0] exec_op_i,
    output logic [data_bits-1:0]  pre_target_addr_o,
    output logic hit_o
);

    parameter ways=1<<lru_bits;     // 8 ways
    parameter sets=1<<index_bits;   // 64 sets

    logic valid_mem [ways-1:0][sets-1:0];
    logic [tag_bits-1:0]   tag_mem [ways-1:0] [sets-1:0];
    logic [data_bits-1:0] data_mem [ways-1:0] [sets-1:0];
    logic [lru_bits-1:0]   lru_mem [ways-1:0] [sets-1:0];

    logic [tag_bits-1:0] tag;
    logic [index_bits-1:0] index;

    logic [tag_bits-1:0] exe_tag;
    logic [index_bits-1:0] exe_index;


    assign index = pc_i[7:2];
    assign tag =  pc_i[31:8];

    assign exe_index = exe_pc_i[7:2];
    assign exe_tag =  exe_pc_i[31:8];

    always_comb
    begin
            // $display("INSIDE BTB READ ALWAYS LOOP");
            //        hit_o<=0;
            // pre_target_addr_o=0;            
            for(int i=0; i<ways; i++)
            begin
                
                if(valid_mem[i][index] == 1 && tag_mem[i][index] == tag)
                begin
                    hit_o=1;
                    pre_target_addr_o=data_mem[i][index];

                    for(int n=0; n<ways; n++)
                    begin
                        if(lru_mem[n][index] > lru_mem[i][index])
                        begin
                            lru_mem[n][index] = lru_mem[n][index]-1;
                        end
                    end
                    lru_mem[i][index]=3'b111;
                    break;
                end
                else
                begin
                    hit_o=0;
                    pre_target_addr_o=0;
                    lru_mem[i][index]=lru_mem[i][index];
                end
            end
    end

    always_ff@(posedge clk_i)
    begin
        if(!rst_i)
        begin
            for(int i=0; i<sets; i++)
            begin
                for(int j=0; j<ways; j++)
                begin
                    valid_mem [j][i] <= 0;
                    tag_mem [j][i] <= 0;
                    data_mem [j][i] <= 0;
                    lru_mem [j][i] <= 0;
                end
            end
        end

        else
        begin
            if(exe_mispredict_i || exec_op_i == 7'b1100111 || exec_op_i == 7'b1101111 )
            begin
                for(int a=0; a<ways; a++)
                begin
                    // $display("INSIDE BTB LOOP");
                    if(lru_mem[a][exe_index] == 3'b000)
                    begin
                        valid_mem[a][exe_index] <= 1;
                        tag_mem[a][exe_index] <= exe_tag;
                        data_mem[a][exe_index] <= exe_target_addr_i;
                        for(int b=0; b<ways; b++)
                        begin
                            if(lru_mem[b][exe_index] != 3'b000)
                            begin
                                lru_mem[b][exe_index]<=lru_mem[b][exe_index]-1;
                            end
                        end
                        lru_mem[a][index]<=3'b111;
                        break;
                    end
                end
            end
        end
    end
endmodule

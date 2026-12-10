`timescale 1ns / 1ps

module top(
    input clk,
    input reset
    );

    logic [31:0] instruction;
    logic [31:0] data1;
    logic [31:0] data2;
    logic [31:0] ALU_out;
    logic [31:0] dataW;
    logic [31:0] out_imm;
    logic [31:0] ALU_in2;
    logic [31:0] ALU_in1;
    logic [31:0] dataR;
    logic [31:0] adress_jump;
    logic [31:0] next_addr;

    logic [3:0] ALU_sel;
    logic [2:0] Immsel;
    logic Bsel;
    logic Asel;
    logic RegWEn;
    logic MemRW;
    logic [1:0] WBsel;
    logic PCsel;

    logic BrEq;
    logic BrLt;
    logic BrUn;
    logic [31:0] pc_if;
    logic [31:0] instruction_reg_if;
    logic [2:0] funct3_reg_if;
    logic [31:0] pc_reg_if;
    logic [4:0] rsw_reg_wb;
    logic RegWEn_reg_wb;

    logic BrUn_reg_id;
    logic RegWEn_reg_id;
    logic Asel_reg_id;
    logic Bsel_reg_id;
    logic PCsel_reg_id;
    logic MemRW_reg_id;
    logic [3:0] ALU_sel_reg_id;
    logic [1:0] WBsel_reg_id;
    logic [31:0] pc_reg_id;
    logic [31:0] data1_reg_id;
    logic [31:0] data2_reg_id;
    logic [31:0] imm_reg_id;
    logic [4:0] rsw_reg_id;
    logic [2:0] funct3_reg_id;

    logic [31:0] pc_reg_mem;
    logic [31:0] alu_out_reg_mem;
    logic [31:0] data2_reg_mem;
    logic [4:0] rsw_reg_mem;
    logic [2:0] funct3_reg_mem;
    logic RegWEn_reg_mem;
    logic MemRW_reg_mem;
    logic [1:0] WBsel_reg_mem;

    logic [31:0] alu_out_reg_wb;
    logic [31:0] dataR_reg_wb;
    logic [1:0] WBsel_reg_wb;
    logic [31:0] pc_reg_wb;
    
    logic [1:0] fwd_A;
    logic [1:0] fwd_B;
    logic [31:0] ALU_inA;
    logic [31:0] ALU_inB;

    logic [4:0] rs1_reg_id;
    logic [4:0] rs2_reg_id;

    logic stall;
    logic MemRead;
    logic MemRead_reg_id;
    logic MemRead_reg_mem;
    logic flush;
    logic PCsel_mux;

    logic br_flag_out_reg_id;
    logic br_flag_out;

    logic mispredict_i;
    logic exe_br_taken;

    logic [7:0] index_ght_out;
    logic [7:0] index_lht_out;

    logic [7:0] index_ght_out_reg_if;
    logic [7:0] index_lht_out_reg_if;

    logic [7:0] index_ght_out_reg_id;
    logic [7:0] index_lht_out_reg_id;

    logic [31:0] target_address;
    logic [31:0] target_address_reg_if;
    logic [31:0] target_address_reg_id;
    logic [31:0] exe_target;
    logic [31:0] fwd_mem;
    logic [1:0] gl_predicted;
    logic [1:0] gl_predicted_reg_if;
    logic [1:0] gl_predicted_reg_id;
    logic br_predicted;
    logic br_predicted_reg_if;
    logic br_predicted_reg_id;
    logic [6:0] opcode_reg_id;
    // logic imem_mux_sel;
    logic [31:0] imem_address;

   // for selection between immediate and data2 of reg_file
    // assign next_addr=(PCsel_mux)?ALU_out:(pc_if+4);
    assign ALU_in2=(Bsel_reg_id)?imm_reg_id : ALU_inB;
    assign ALU_in1=(Asel_reg_id)?pc_reg_id:ALU_inA;

    // jalr clears bit 0 of its target
    assign exe_target = (opcode_reg_id==7'b1100111)?{ALU_out[31:1],1'b0}:ALU_out;

    // wrong direction, or right direction but wrong target
    assign mispredict_i = (br_predicted_reg_id^(exe_br_taken | PCsel_reg_id)) ||
                          (br_predicted_reg_id && (target_address_reg_id != exe_target));

    // jal/jalr write back pc+4, not the ALU output
    assign fwd_mem = (WBsel_reg_mem==2'b10)?pc_reg_mem+4:alu_out_reg_mem;
    
    // assign imem_address=(br_predicted)?target_address:pc_if;

    assign imem_address = pc_if;

    always_comb
    begin
        if((mispredict_i && exe_br_taken) || (mispredict_i && PCsel_reg_id) )
        begin
            next_addr = exe_target;
        end
        else if (mispredict_i && ~exe_br_taken) //  
        begin
            next_addr = pc_reg_id + 4;
        end
        else if(br_predicted)
        begin 
            next_addr = target_address;
        end else 
        begin
            next_addr = pc_if+4;
        end
    end

    
    control_unit CU1 (
        .instruction(instruction_reg_if),
        .Immsel(Immsel),
        .RegWEn(RegWEn),
        .Asel(Asel),
        .Bsel(Bsel),
        .PCsel(PCsel),
        .MemRW(MemRW),
        .br_flag(br_flag_out),
        .ALU_sel(ALU_sel),
        .WBsel(WBsel),
        .BrUn(BrUn),
        .BrEq(BrEq),
        .BrLt(BrLt),
        .MemRead(MemRead),
        .funct3(instruction_reg_if[14:12])
        );
        
    fwd_logic fwd(
        .rs1_reg_id(rs1_reg_id),        
        .rs2_reg_id(rs2_reg_id),        
        .rsw_reg_mem(rsw_reg_mem),        
        .rsw_reg_wb(rsw_reg_wb),        
        .RegWEn_reg_mem(RegWEn_reg_mem),        
        .RegWEn_reg_wb(RegWEn_reg_wb),
        .fwd_A(fwd_A),
        .fwd_B(fwd_B)
    );

    hazard_detection hazard(
        .rs1(instruction_reg_if[19:15]),
        .rs2(instruction_reg_if[24:20]),
        .rsw_reg_id(rsw_reg_id),
        .MemRead(MemRead_reg_id),
        .stall(stall),
        .PCsel(PCsel_mux),
        .mispredict_i(mispredict_i),
        .flush(flush)
    );

    branch_control br_ctrl(
        .funct3(funct3_reg_id),
        .br_flag(br_flag_out_reg_id),
        .PCsel_in(PCsel_reg_id),
        .BrEq(BrEq),
        .BrLt(BrLt),
        .PCsel_out(PCsel_mux),
        .br_taken(exe_br_taken)
    );

    program_counter #(131072) PC (
        .reset(reset),
        .stall(stall),
        .clk(clk),
        .next_addr(next_addr),
        .adress(pc_if),
        .adress_jump(adress_jump)
    );

    tournament_predictor branch_predictor(
    .clk_i(clk),
    .rst_i(reset),
    .PCsel(PCsel_reg_id),
    .pc_i(pc_if),
    .exe_pc_i(pc_reg_id),
    .exe_target_addr_i(exe_target),
    .opcode_i(instruction[6:0]),
    .exe_opcode_i(opcode_reg_id),
    .exe_mispredict_i(mispredict_i),
    .exe_br_taken_i(exe_br_taken),
    .exe_index_gbht_i(index_ght_out_reg_id),
    .exe_index_lbht_i(index_lht_out_reg_id),
    .exe_gl_predicted_i(gl_predicted_reg_id),
    .pre_target_addr_o(target_address), 
    .index_ght_o(index_ght_out),
    .index_lht_o(index_lht_out),
    .gl_predicted_o(gl_predicted),
    .imem_mux_sel(br_predicted)
    );

    Instruction_memory #(131072) IMEM (
        .addr(imem_address),
        .instr(instruction)
    );

    fetch_reg fetch (
        .clk(clk),
        .reset(reset),
        .stall(stall),
        .flush(flush),
        .instruction(instruction),
        .funct3(instruction[14:12]),
        .pc(pc_if),
        .index_ght_out(index_ght_out),
        .index_lht_out(index_lht_out),
        .br_predicted(br_predicted),
        .gl_predicted(gl_predicted),
        .target_address(target_address),
        .instruction_reg_if(instruction_reg_if),
        .funct3_reg_if(funct3_reg_if),
        .pc_reg_if(pc_reg_if),
        .index_ght_out_reg_if(index_ght_out_reg_if),
        .index_lht_out_reg_if(index_lht_out_reg_if),
        .br_predicted_reg_if(br_predicted_reg_if),
        .gl_predicted_reg_if(gl_predicted_reg_if),
        .target_address_reg_if(target_address_reg_if)
        );

    Immediate_gen immediate (
        .instruction(instruction_reg_if),
        .Immsel(Immsel),
        .out_imm(out_imm)
    );

    reg_file #(32,32) reg_f(
        .clk(clk),
        .reset(reset),
        .rs1(instruction_reg_if[19:15]),
        .rs2(instruction_reg_if[24:20]),
        .rsW(rsw_reg_wb),
        .dataW(dataW),
        .RegWEn(RegWEn_reg_wb),
        .data1(data1),
        .data2(data2)
        );
    
    branch_comparator branch (
        .A(ALU_inA),
        .B(ALU_inB),
        .BrUn(BrUn_reg_id),
        .BrEq(BrEq),
        .BrLt(BrLt)
    );
    
    decode_reg decode (
        .clk(clk),
        .reset(reset),
        .pc(pc_reg_if),
        .stall(stall),
        .flush(flush),
        .data1(data1),
        .data2(data2),
        .imm(out_imm),
        .rsw(instruction_reg_if[11:7]),
        .rs1(instruction_reg_if[19:15]),
        .rs2(instruction_reg_if[24:20]),
        .BrUn(BrUn),
        .RegWEn(RegWEn),
        .Asel(Asel),
        .Bsel(Bsel),
        .PCsel(PCsel),
        .MemRW(MemRW),
        .MemRead(MemRead),
        .ALU_sel(ALU_sel),
        .WBsel(WBsel),
        .funct3(funct3_reg_if),
        .opcode(instruction_reg_if[6:0]),
        .br_flag(br_flag_out),
        .index_ght_out(index_ght_out_reg_if),
        .index_lht_out(index_lht_out_reg_if),
        .br_predicted(br_predicted_reg_if),
        .gl_predicted(gl_predicted_reg_if),
        .target_address(target_address_reg_if),
        .BrUn_reg_id(BrUn_reg_id),
        .RegWEn_reg_id(RegWEn_reg_id),
        .Asel_reg_id(Asel_reg_id),
        .Bsel_reg_id(Bsel_reg_id),
        .PCsel_reg_id(PCsel_reg_id),
        .MemRW_reg_id(MemRW_reg_id),
        .MemRead_reg_id(MemRead_reg_id),
        .ALU_sel_reg_id(ALU_sel_reg_id),
        .WBsel_reg_id(WBsel_reg_id),
        .pc_reg_id(pc_reg_id),
        .data1_reg_id(data1_reg_id),
        .data2_reg_id(data2_reg_id),
        .imm_reg_id(imm_reg_id),
        .rsw_reg_id(rsw_reg_id),
        .rs1_reg_id(rs1_reg_id),
        .rs2_reg_id(rs2_reg_id),
        .funct3_reg_id(funct3_reg_id),
        .br_flag_out_reg_id(br_flag_out_reg_id),
        .index_ght_out_reg_id(index_ght_out_reg_id),
        .index_lht_out_reg_id(index_lht_out_reg_id),
        .br_predicted_reg_id(br_predicted_reg_id),
        .gl_predicted_reg_id(gl_predicted_reg_id),
        .target_address_reg_id(target_address_reg_id),
        .opcode_reg_id(opcode_reg_id)
    );

    fwd_mux fwd_A_mux (
        .sel(fwd_A),
        .in1(dataW),
        .in2(fwd_mem),
        .in3(data1_reg_id),
        .out(ALU_inA)
    );
 
    fwd_mux fwd_B_mux (
        .sel(fwd_B),
        .in1(dataW),
        .in2(fwd_mem),
        .in3(data2_reg_id),
        .out(ALU_inB)
    );
    
    ALU #(32) ALU_U (
        .srcA(ALU_in1),
        .srcB(ALU_in2),
        .op_code(ALU_sel_reg_id),
        .out(ALU_out)
    );

    mem_reg mem (
        .clk(clk),
        .reset(reset),
        .pc(pc_reg_id),
        .alu_out(ALU_out),
        .data2(ALU_inB),
        .RegWEn(RegWEn_reg_id),
        .rsw(rsw_reg_id),
        .MemRW(MemRW_reg_id),
        .MemRead(MemRead_reg_id),
        .WBsel(WBsel_reg_id),
        .funct3(funct3_reg_id),
        .pc_reg_mem(pc_reg_mem),
        .alu_out_reg_mem(alu_out_reg_mem),
        .data2_reg_mem(data2_reg_mem),
        .rsw_reg_mem(rsw_reg_mem),
        .funct3_reg_mem(funct3_reg_mem),
        .RegWEn_reg_mem(RegWEn_reg_mem),
        .MemRW_reg_mem(MemRW_reg_mem),
        .WBsel_reg_mem(WBsel_reg_mem),
        .MemRead_reg_mem(MemRead_reg_mem)
    );

    data_mem #(32,2048) DMEM (
        .clk(clk),
        .addr(alu_out_reg_mem),
        .dataW(data2_reg_mem),
        .MemRW(MemRW_reg_mem),
        .MemRead(MemRead_reg_mem),
        .out_32bits_e(dataR),
        .funct3(funct3_reg_mem)
        );
    
    wb_reg wb (
        .clk(clk),
        .reset(reset),
        .pc(pc_reg_mem+4),
        .alu_out(alu_out_reg_mem),
        .dataR(dataR),
        .rsw(rsw_reg_mem),
        .WBsel(WBsel_reg_mem),
        .RegWEn(RegWEn_reg_mem),
        .pc_reg_wb(pc_reg_wb),
        .alu_out_reg_wb(alu_out_reg_wb),
        .dataR_reg_wb(dataR_reg_wb),
        .rsw_reg_wb(rsw_reg_wb),
        .RegWEn_reg_wb(RegWEn_reg_wb),
        .WBsel_reg_wb(WBsel_reg_wb)
    );

    WBselmux mux_1(
        .WBsel(WBsel_reg_wb),
        .ALU_out(alu_out_reg_wb),
        .dataR(dataR_reg_wb),
        .adress_jump(pc_reg_wb),
        .datawrf(dataW)
        );

endmodule

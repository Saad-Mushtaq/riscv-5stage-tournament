module tournament_predictor (
    input clk_i,
    input rst_i,
    input PCsel,
    input [31:0] pc_i,
    input [31:0] exe_pc_i,
    input [31:0] exe_target_addr_i,
    input [6:0] opcode_i,
    input [6:0] exe_opcode_i,
    input exe_mispredict_i,
    input exe_br_taken_i,
    input [7:0] exe_index_gbht_i,
    input [7:0] exe_index_lbht_i,
    input [1:0] exe_gl_predicted_i,
    output logic [31:0] pre_target_addr_o,
    output logic [7:0] index_ght_o,
    output logic [7:0] index_lht_o,
    output logic [1:0] gl_predicted_o,   // {global, local} prediction
    output logic imem_mux_sel
);

    logic hit_btb;

    logic g_br_predicted;
    logic l_br_predicted;

    logic choice_predict_sel;
    logic mux_out_o;
    logic [31:0] target_address;
    assign target_address = exe_br_taken_i ? exe_target_addr_i :(PCsel ? exe_target_addr_i :  exe_pc_i + 4);

    assign gl_predicted_o = {g_br_predicted, l_br_predicted};
    assign imem_mux_sel = hit_btb & (mux_out_o || opcode_i ==  7'b1100111 || opcode_i == 7'b1101111);
//pht for g predictor
  gshare ghr (
    .clk_i(clk_i), 
    .rst_i(rst_i), 
    .pc_i(pc_i), 
    .op_i(exe_opcode_i),   // br_taken_i is the EX stage outcome, so the opcode must be too
    .br_taken_i(exe_br_taken_i), 
    .index_o(index_ght_o)  // ghr output .... index for select table, ght, 
    );

//bht for g predictor
  bht#(256
) g_bht(
    .rst_i(rst_i),
    .clk_i(clk_i),
    .exe_index_i(exe_index_gbht_i),
    .exec_op_i(exe_opcode_i),
    .op_i(opcode_i),
    .index_i(index_ght_o),   // ghr
    .br_taken_i(exe_br_taken_i),
    .br_predicted_o(g_br_predicted) // to selsect mux
);

//pht for l predctor
local_history l_pht (
    .clk_i(clk_i),
    .rst_i(rst_i),
    .pc_i(pc_i),
    .exe_pc_i(exe_pc_i),
    .exec_op_i(exe_opcode_i),
    .br_taken_i(exe_br_taken_i),
    .index_o(index_lht_o)    // input of l_bht
);

//bht for l predictr
 bht#(256
) l_bht(
    .rst_i(rst_i),
    .clk_i(clk_i),
    .exe_index_i(exe_index_lbht_i),
    .exec_op_i(exe_opcode_i),
    .op_i(opcode_i),
    .index_i(index_lht_o),     // output of pht
    .br_taken_i(exe_br_taken_i),
    .br_predicted_o(l_br_predicted) // to select mux
);

//2 bit counter array for selector
selection_predictor sp(
    .clk_i(clk_i),
    .rst_i(rst_i),
    .exe_index_i(exe_index_gbht_i),
    .exec_op_i(exe_opcode_i),
    .op_i(opcode_i),
    .index_i(index_ght_o),   // ghr
    .br_taken_i(exe_br_taken_i),
    .g_predicted_i(exe_gl_predicted_i[1]),
    .l_predicted_i(exe_gl_predicted_i[0]),
    .sel_pred_o(choice_predict_sel)   // select for mux
);

//mux for selecting g predictor or l predictor
mux_sel mux_sel1(
 .rst_i(rst_i),
 .sel_pred_i(choice_predict_sel),  // from selection predictor
 .l_br_predicted_i(l_br_predicted),  // output of l predictor
 .g_br_predicted_i(g_br_predicted),  // output of g predictor
 .mux_out_o(mux_out_o)          // final prediction
);

//actual btb -- 
branch_target_buffer#(32,6,24,32,3) btb(
    .clk_i(clk_i),
    .rst_i(rst_i),
    .pc_i(pc_i),
    .exe_pc_i(exe_pc_i),
    .exec_op_i(exe_opcode_i),
    .exe_target_addr_i(target_address),
    .exe_mispredict_i(exe_mispredict_i && (exe_br_taken_i || PCsel)),   // a not-taken branch has no target to store
    .pre_target_addr_o(pre_target_addr_o),
    .hit_o(hit_btb)
);

endmodule

module selection_predictor #(parameter DEPTH = 256 )  (
    input clk_i,
    input rst_i,
    input [7:0] exe_index_i,
    input [6:0] exec_op_i,
    input [6:0] op_i,
    input [7:0] index_i,
    input logic br_taken_i,
    input g_predicted_i,   // what each predictor said about the branch now in EX
    input l_predicted_i,
    output logic sel_pred_o
);
  logic g_right;
  assign g_right = (g_predicted_i == br_taken_i);
  logic [1:0] S_BHT [DEPTH-1:0];

  always_comb begin
    if (!rst_i)
      sel_pred_o = 0;
    else if (op_i == 7'b1100011)
      sel_pred_o = S_BHT[index_i][1];
    else
      sel_pred_o = 0;
  end

  always @(posedge clk_i) begin
    if (!rst_i) begin
      for (int i = 0; i < DEPTH; i++) begin
        S_BHT[i] = 2'b01;  //initialize with local predictor weakly choosen 
      end
    end else begin
      // count towards whichever predictor was right: 1x = global, 0x = local
      if (exec_op_i == 7'b1100011 && g_predicted_i != l_predicted_i) begin
        case (S_BHT[exe_index_i])
          2'b00: S_BHT[exe_index_i] <= g_right ? (S_BHT[exe_index_i] + 1) : S_BHT[exe_index_i];
          2'b01:
          S_BHT[exe_index_i] <= g_right ? (S_BHT[exe_index_i] + 1) : S_BHT[exe_index_i] - 1;
          2'b10:
          S_BHT[exe_index_i] <= g_right ? (S_BHT[exe_index_i] + 1) : S_BHT[exe_index_i] - 1;
          2'b11: S_BHT[exe_index_i] <= g_right ? S_BHT[exe_index_i] : S_BHT[exe_index_i] - 1;
          default: ;
        endcase
      end
    end
  end

endmodule

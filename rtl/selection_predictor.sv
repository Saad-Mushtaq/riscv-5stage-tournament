module selection_predictor #(parameter DEPTH = 64 )  (
    input clk_i,
    input rst_i,
    input [5:0] exe_index_i,
    input [6:0] exec_op_i,
    input [6:0] op_i,
    input [5:0] index_i,
    input logic br_taken_i,
    input mispredict_i,
    output logic sel_pred_o
);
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
        S_BHT[i] = 2'b10;  //initialize with local predictor weakly choosen 
      end
    end else begin
      if (exec_op_i == 7'b1100011) begin
        case (S_BHT[exe_index_i])
          2'b00: S_BHT[exe_index_i] <= mispredict_i ? (S_BHT[exe_index_i] + 1) : S_BHT[exe_index_i];
          2'b01:
          S_BHT[exe_index_i] <= mispredict_i ? (S_BHT[exe_index_i] + 1) : S_BHT[exe_index_i] - 1;
          2'b10:
          S_BHT[exe_index_i] <= mispredict_i ? (S_BHT[exe_index_i] + 1) : S_BHT[exe_index_i] - 1;
          2'b11: S_BHT[exe_index_i] <= mispredict_i ? S_BHT[exe_index_i] : S_BHT[exe_index_i] - 1;
          default: ;
        endcase
      end
    end
  end

endmodule

module bht #(
    DEPTH = 256
) (
    input clk_i,
    input rst_i,
    input [7:0] exe_index_i,
    input [6:0] exec_op_i,
    input [6:0] op_i,
    input [7:0] index_i,
    input logic br_taken_i,
    output logic br_predicted_o
);
  logic [1:0] BHT[DEPTH-1:0];

  always_comb begin
    if (!rst_i) br_predicted_o = 0;
    else if (op_i == 7'b1100011) begin
      br_predicted_o = BHT[index_i][1];
    end else br_predicted_o = 0;
  end

  always @(posedge clk_i) begin
    if (!rst_i) begin
      for (int i = 0; i < DEPTH; i++) begin
        BHT[i] = 2'b10;  //initialize with weakly taken 
      end
    end else begin
      if (exec_op_i == 7'b1100011) begin
        case (BHT[exe_index_i])
          2'b00:   BHT[exe_index_i] <= br_taken_i ? (BHT[exe_index_i] + 1) : BHT[exe_index_i];
          2'b01:   BHT[exe_index_i] <= br_taken_i ? (BHT[exe_index_i] + 1) : BHT[exe_index_i] - 1;
          2'b10:   BHT[exe_index_i] <= br_taken_i ? (BHT[exe_index_i] + 1) : BHT[exe_index_i] - 1;
          2'b11:   BHT[exe_index_i] <= br_taken_i ? BHT[exe_index_i] : BHT[exe_index_i] - 1;
          default: ;
        endcase
      end

    end
  end
endmodule
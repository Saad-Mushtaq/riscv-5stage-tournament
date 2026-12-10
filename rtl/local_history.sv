// Local predictor: remembers the last 2 outcomes of each branch.
// The index is {branch address, its history}, so branches do not share counters.
module local_history (
    input clk_i,
    input rst_i,
    input [31:0] pc_i,
    input [31:0] exe_pc_i,
    input [6:0] exec_op_i,
    input br_taken_i,
    output logic [7:0] index_o
);

  logic [1:0] history[0:63];

  assign index_o = {pc_i[7:2], history[pc_i[7:2]]};

  always @(posedge clk_i) begin
    if (!rst_i) begin
      for (int i = 0; i < 64; i++) begin
        history[i] <= 0;
      end
    end else if (exec_op_i == 7'b1100011) begin
      history[exe_pc_i[7:2]] <= {history[exe_pc_i[7:2]][0], br_taken_i};
    end
  end
endmodule

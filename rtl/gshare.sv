`timescale 1ns / 1ps

module gshare (
    input clk_i,
    input rst_i,
    input [31:0] pc_i,
    input [6:0] op_i,
    input br_taken_i,
    output logic [5:0] index_o
);

  logic [5:0] ghr;
  assign index_o = ghr ^ pc_i;
  always @(posedge clk_i) begin
    if (!rst_i) begin
      ghr = 0;
    end else if (op_i == 7'b1100011) begin
      ghr = {ghr[4:0], br_taken_i};
    end
  end
endmodule




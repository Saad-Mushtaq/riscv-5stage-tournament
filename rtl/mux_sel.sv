module mux_sel (
    input rst_i,
    input sel_pred_i,
    input l_br_predicted_i,
    input g_br_predicted_i,
    output logic mux_out_o
);
always_comb begin
    if(!rst_i)
        mux_out_o=0;
    else begin
        mux_out_o = sel_pred_i ?  g_br_predicted_i : l_br_predicted_i;
    end
end

endmodule
module ddc_duc_props (
  input logic               clk,
  input logic               rst_n,
  input logic               en,
  input logic signed [11:0] in_i,
  input logic signed [11:0] in_q,
  input logic [3:0]         ftw
);
  logic               ddc_vld, duc_vld;
  logic signed [11:0] ddc_i, ddc_q, duc_i, duc_q;

  mkDdcDucFormalTop dut (
    .CLK(clk),
    .RST_N(rst_n),
    .step_en(en),
    .step_inI(in_i),
    .step_inQ(in_q),
    .step_ftw(ftw),
    .ddcValid(ddc_vld),
    .ddcI(ddc_i),
    .ddcQ(ddc_q),
    .ducValid(duc_vld),
    .ducI(duc_i),
    .ducQ(duc_q)
  );

  logic init = 1'b1;
  logic prev_en = 1'b0;
  always @(posedge clk) begin
    if (init) begin
      assume (!rst_n);
      init <= 1'b0;
      prev_en <= 1'b0;
    end else begin
      assume (rst_n);
      if (prev_en) begin
        p_duc_vld: assert (duc_vld);
      end else begin
        p_duc_idle: assert (!duc_vld);
        p_ddc_idle: assert (!ddc_vld);
      end
      prev_en <= en;
    end
  end
endmodule

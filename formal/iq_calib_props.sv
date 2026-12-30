module iq_calib_props (
  input logic               clk,
  input logic               rst_n,
  input logic               en,
  input logic               dcoc_en,
  input logic signed [11:0] g,
  input logic signed [11:0] p,
  input logic signed [11:0] in_i,
  input logic signed [11:0] in_q
);
  logic               vld;
  logic signed [11:0] out_i, out_q;

  mkIqCalibFormalTop dut (
    .CLK(clk),
    .RST_N(rst_n),
    .step_en(en),
    .step_dcocEn(dcoc_en),
    .step_g(g),
    .step_p(p),
    .step_inI(in_i),
    .step_inQ(in_q),
    .outValid(vld),
    .outI(out_i),
    .outQ(out_q)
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
        p_iq_vld: assert (vld);
      end else begin
        p_iq_idle: assert (!vld);
      end
      prev_en <= en;
    end
  end
endmodule

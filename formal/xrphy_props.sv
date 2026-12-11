module xrphy_props (
  input logic clk,
  input logic rst_n,
  input logic en_in,
  input logic scan_en
);
  logic       gated_en;
  logic [3:0] cyc;

  mkXrphyFormalTop dut (
    .CLK(clk),
    .RST_N(rst_n),
    .en_e(en_in),
    .en_scanEn(scan_en),
    .gatedEn(gated_en)
  );

  initial cyc = 4'd0;
  always @(posedge clk) begin
    cyc <= (cyc == 4'hF) ? 4'hF : (cyc + 4'd1);
  end

  always @(*) assume (rst_n == (cyc != 4'd0));

  always @(posedge clk) if (cyc >= 4'd2) begin
    p_cg_scan_bypass:   assert (!$past(scan_en) || gated_en == 1'b1);
    p_cg_off_when_idle: assert (($past(en_in) || $past(scan_en)) || gated_en == 1'b0);
    p_cg_functional_on: assert (!$past(en_in) || gated_en == 1'b1);
  end
endmodule

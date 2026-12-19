module serdes_scram_props(
  input clk, input rst_n,
  input [63:0] d1, input [63:0] d2, input [57:0] stTx, input [57:0] stRx,
  input [127:0] w1, input [127:0] w2, input [22:0] sTx, input [22:0] sRx
);
  wire ok;
  mkFormalScram dut(
    .CLK(clk), .RST_N(rst_n),
    .step_d1(d1), .step_d2(d2), .step_stTx(stTx), .step_stRx(stRx),
    .step_w1(w1), .step_w2(w2), .step_sTx(sTx), .step_sRx(sRx),
    .ok(ok)
  );
  always @(*) assert(ok);
endmodule

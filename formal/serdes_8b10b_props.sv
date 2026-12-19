module serdes_8b10b_props(
  input clk, input rst_n,
  input [7:0] d, input isk, input rd
);
  wire ok;
  mkFormal8b10b dut(.CLK(clk), .RST_N(rst_n), .step_d(d), .step_isk(isk), .step_rd(rd), .ok(ok));
  always @(*) assert(ok);
endmodule

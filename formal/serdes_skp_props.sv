module serdes_skp_props(input clk, input rst_n, input [9:0] d, input isSkp, input doEnq, input doDeq);
  wire ok;
  mkFormalSkpElastic dut(.CLK(clk), .RST_N(rst_n), .step_d(d), .step_isSkp(isSkp), .step_doEnq(doEnq), .step_doDeq(doDeq), .ok(ok));
  reg f_past = 1'b0;
  always @(posedge clk) begin
    f_past <= 1'b1;
    if (!f_past) assume(!rst_n); else assume(rst_n);
    if (f_past && rst_n) assert(ok);
  end
endmodule

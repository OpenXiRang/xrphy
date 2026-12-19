module serdes_deskew_props(input clk, input rst_n, input [9:0] d0, input [9:0] d1, input [1:0] mk);
  wire ok;
  mkFormalDeskew dut(.CLK(clk), .RST_N(rst_n), .step_d0(d0), .step_d1(d1), .step_mk(mk), .ok(ok));
  reg f_past = 1'b0;
  always @(posedge clk) begin
    f_past <= 1'b1;
    if (!f_past) assume(!rst_n); else assume(rst_n);
    if (f_past && rst_n) assert(ok);
  end
endmodule

module dfi_turn_props(input clk, input rst_n, input isWr, input isRd);
  wire ok;
  mkFormalDfiTurn dut(.CLK(clk), .RST_N(rst_n), .req_isWr(isWr), .req_isRd(isRd), .ok(ok));
  reg f_past = 1'b0;
  always @(posedge clk) begin
    f_past <= 1'b1;
    if (!f_past) assume(!rst_n); else assume(rst_n);
    if (f_past && rst_n) assert(ok);
  end
endmodule

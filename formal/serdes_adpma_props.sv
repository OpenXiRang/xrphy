module serdes_adpma_props(
  input        clk,
  input        rst_n,
  input        txEn,
  input        rxEn,
  input  [2:0] rate,
  input  [1:0] pd,
  input [19:0] txSym
);
  wire        pllLock;
  wire  [1:0] cdrLock;
  wire [19:0] rxSym;

  mkFormalAdSerdesPma dut (
    .CLK(clk),
    .RST_N(rst_n),
    .ctrl_txEn(txEn),
    .ctrl_rxEn(rxEn),
    .ctrl_rate(rate),
    .ctrl_pd(pd),
    .ctrl_txSym(txSym),
    .pllLock(pllLock),
    .cdrLock(cdrLock),
    .rxSym(rxSym)
  );

  reg [3:0] cyc = 4'd0;
  reg [3:0] active_run = 4'd0;
  reg       prev_pd3 = 1'b0;
  always @(posedge clk) begin
    if (!rst_n) begin
      cyc <= 4'd0;
      active_run <= 4'd0;
      prev_pd3 <= 1'b0;
    end else begin
      cyc <= (cyc == 4'd15) ? 4'd15 : cyc + 4'd1;
      prev_pd3 <= (pd == 2'b11);
      if (txEn && rxEn && pd == 2'b00)
        active_run <= (active_run == 4'd15) ? 4'd15 : active_run + 4'd1;
      else
        active_run <= 4'd0;
    end
  end

  always @(posedge clk) begin
    if (cyc == 4'd0) assume(!rst_n);
    else assume(rst_n);
    if (cyc >= 4'd1 && rst_n) begin
      if (prev_pd3) begin
        assert(!pllLock);
        assert(cdrLock == 2'b00);
      end
      if (active_run >= 4'd6) begin
        assert(pllLock);
        assert(cdrLock == 2'b11);
      end
      cover(pllLock && cdrLock == 2'b11);
    end
  end
endmodule

module serdes_eq_bert_props (
  input  wire        clk,
  input  wire [1:0]  pam_in,
  input  wire [15:0] eq_y,
  input  wire [15:0] eq_d1,
  input  wire [30:0] prbs_st
);
  wire [1:0]  pam_rt;
  wire [15:0] dfe_out;
  wire [30:0] prbs_nxt;

  mkFormalSerdesDsp dut (
    .CLK(clk),
    .RST_N(1'b1),
    .pam_rt_pam_in(pam_in),
    .pam_rt(pam_rt),
    .dfe_out_eq_y(eq_y),
    .dfe_out_eq_d1(eq_d1),
    .dfe_out(dfe_out),
    .prbs_nxt_prbs_st(prbs_st),
    .prbs_nxt(prbs_nxt)
  );

  always @(*) begin
    // PAM4 Gray encoder/decoder bijection holds for all 4 symbols
    assert(pam_rt == pam_in);
    // DFE 1-tap h1=0.5 (Q8.8=128) matches arithmetic subtraction
    assert($signed(dfe_out) == ($signed(eq_y) - ($signed(eq_d1) >>> 1)));
    // PRBS-31 feedback matches x^31 + x^28 + 1
    assert(prbs_nxt[30:1] == prbs_st[29:0]);
    assert(prbs_nxt[0] == (prbs_st[30] ^ prbs_st[27]));
  end
endmodule

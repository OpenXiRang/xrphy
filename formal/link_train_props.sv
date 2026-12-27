module link_train_props (
  input logic       clk,
  input logic       rst_n,
  input logic       start,
  input logic [1:0] ack_bits,
  input logic       sts_trained,
  input logic       sts_rx_rdy,
  input logic [7:0] fom,
  input logic       pol_err,
  input logic       lane_rev,
  input logic [1:0] pd_bits
);
  logic [2:0] state_bits;
  logic [1:0] op_bits;
  logic [4:0] tap_pre;
  logic [5:0] tap_main;
  logic [4:0] tap_post;
  logic       trained;
  logic       timed_out;

  mkLinkTrainFormalTop dut (
    .CLK(clk),
    .RST_N(rst_n),
    .step_start(start),
    .step_ackBits(ack_bits),
    .step_stsTrained(sts_trained),
    .step_stsRxRdy(sts_rx_rdy),
    .step_fom(fom),
    .step_polErr(pol_err),
    .step_laneRev(lane_rev),
    .step_pdBits(pd_bits),
    .stateBits(state_bits),
    .opBits(op_bits),
    .tapPre(tap_pre),
    .tapMain(tap_main),
    .tapPost(tap_post),
    .trained(trained),
    .timedOut(timed_out)
  );

  logic init = 1'b1;
  always @(posedge clk) begin
    if (init) begin
      assume (!rst_n);
      init <= 1'b0;
    end else begin
      assume (rst_n);
      // Tap bounds always respected (pre <= 12, 12 <= main <= 40, post <= 16)
      p_pre_bound:  assert (tap_pre <= 5'd12);
      p_main_min:   assert (tap_main >= 6'd12);
      p_main_max:   assert (tap_main <= 6'd40);
      p_post_bound: assert (tap_post <= 5'd16);
      // Valid state encoding (0..6)
      p_state_valid: assert (state_bits <= 3'd6);
      // Trained and timed_out are mutually exclusive
      p_excl_term: assert (!(trained && timed_out));
      // Hold op when in locked or timeout state
      if (state_bits == 3'd5 || state_bits == 3'd6) begin
        p_hold_terminal: assert (op_bits == 2'd0);
      end
    end
  end
endmodule

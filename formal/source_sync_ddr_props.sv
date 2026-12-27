module source_sync_ddr_props (
  input logic        clk,
  input logic        rst_n,
  input logic [15:0] tx_flit,
  input logic        tx_val,
  input logic        cred_ret,
  input logic [3:0]  mask,
  input logic [7:0]  rx_rise,
  input logic [7:0]  rx_fall,
  input logic        rx_val
);
  logic        tx_ready;
  logic [7:0]  ddr_tx_rise;
  logic [7:0]  ddr_tx_fall;
  logic [15:0] rx_flit;
  logic        rx_valid;
  logic [7:0]  credits_free;
  logic [3:0]  active_lanes;

  mkSourceSyncDdrFormalTop dut (
    .CLK(clk),
    .RST_N(rst_n),
    .step_txFlit(tx_flit),
    .step_txVal(tx_val),
    .step_credRet(cred_ret),
    .step_mask(mask),
    .step_rxRise(rx_rise),
    .step_rxFall(rx_fall),
    .step_rxVal(rx_val),
    .txReady(tx_ready),
    .ddrTxRise(ddr_tx_rise),
    .ddrTxFall(ddr_tx_fall),
    .rxFlit(rx_flit),
    .rxValid(rx_valid),
    .creditsFree(credits_free),
    .activeLanes(active_lanes)
  );

  logic init = 1'b1;
  always @(posedge clk) begin
    if (init) begin
      assume (!rst_n);
      init <= 1'b0;
    end else begin
      assume (rst_n);
      // Credit counter strictly bounded [0..4]
      p_cred_bound: assert (credits_free <= 8'd4);
      // Active lane mask never drops to zero (deadlock guard)
      p_mask_nonzero: assert (active_lanes != 4'd0);
      // tx_ready agrees with credits > 0
      p_ready_match: assert (tx_ready == (credits_free > 8'd0));
    end
  end
endmodule

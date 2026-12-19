module serdes_gearbox_props(
  input logic        clk,
  input logic        rst_n,
  input logic        do_enq,
  input logic [63:0] din,
  input logic        do_deq
);
  wire         up_can_enq, up_out_valid;
  wire [65:0]  up_out_data;
  wire [131:0] up_acc;
  wire [7:0]   up_cnt;
  wire         dn_can_enq, dn_out_valid;
  wire [63:0]  dn_out_data;
  wire [131:0] dn_acc;
  wire [7:0]   dn_cnt;

  wire bridge_fire = up_out_valid && dn_can_enq;
  wire enq_fire    = do_enq && up_can_enq;
  wire deq_fire    = do_deq && dn_out_valid;

  mkGb64to66Dut gb_up(
    .CLK(clk), .RST_N(rst_n),
    .enq_1(din), .EN_enq(enq_fire),
    .canEnq(up_can_enq),
    .outValid(up_out_valid),
    .outData(up_out_data),
    .EN_deq(bridge_fire),
    .obs_acc(up_acc),
    .obs_cnt(up_cnt)
  );

  mkGb66to64Dut gb_dn(
    .CLK(clk), .RST_N(rst_n),
    .enq_1(up_out_data), .EN_enq(bridge_fire),
    .canEnq(dn_can_enq),
    .outValid(dn_out_valid),
    .outData(dn_out_data),
    .EN_deq(deq_fire),
    .obs_acc(dn_acc),
    .obs_cnt(dn_cnt)
  );

  reg [263:0] ref_bits;
  reg [8:0]   ref_cnt;

  wire [263:0] mask_up = (up_cnt >= 8'd132) ? 264'h0 : (({264{1'b1}}) << up_cnt);
  wire [263:0] mask_dn = (dn_cnt >= 8'd132) ? 264'h0 : (({264{1'b1}}) << dn_cnt);

  reg f_past = 1'b0;
  reg [263:0] b1;
  reg [8:0]   c1;
  always @(posedge clk) begin
    f_past <= 1'b1;
    if (!f_past) begin
      assume(!rst_n);
      ref_bits <= 264'd0;
      ref_cnt  <= 9'd0;
    end else begin
      assume(rst_n);
    end

    if (!rst_n) begin
      ref_bits <= 264'd0;
      ref_cnt  <= 9'd0;
    end else begin
      b1 = deq_fire ? (ref_bits >> 64) : ref_bits;
      c1 = deq_fire ? (ref_cnt - 9'd64) : ref_cnt;
      ref_bits <= enq_fire ? (b1 | ({200'd0, din} << c1)) : b1;
      ref_cnt  <= enq_fire ? (c1 + 9'd64) : c1;
    end
  end

  always @(*) begin
    if (f_past && rst_n) begin
      assert(up_cnt <= 8'd132);
      assert(dn_cnt <= 8'd132);
      assert(ref_cnt == ({1'b0, up_cnt} + {1'b0, dn_cnt}));
      assert(({132'd0, up_acc} & mask_up) == 264'd0);
      assert(({132'd0, dn_acc} & mask_dn) == 264'd0);
      assert((({132'd0, dn_acc}) | ({132'd0, up_acc} << dn_cnt)) == ref_bits);
      if (dn_out_valid) begin
        assert(ref_cnt >= 9'd64);
        assert(dn_out_data == ref_bits[63:0]);
      end
    end
  end
endmodule

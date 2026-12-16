package SerdesPhyTb;

import Vector::*;
import SerdesAbi::*;
import SerdesPma::*;
import SerdesPcs::*;

(* synthesize *)
module mkSerdesPhyTb(Empty);
  BehavPmaIfc#(10) pma <- mkBehavPmaLane(2);
  OversampleCdrIfc cdr <- mkOversampleCdr;
  SerdesMultiLaneIfc#(2, 10) pcs <- mkSerdesPcsMultiLane(Code8b10b);
  PrbsGenChkIfc prbs <- mkPrbsGenChk;

  Reg#(Bit#(8)) step <- mkReg(0);

  rule run_test;
    if (step == 0) begin
      // Verify 64b/66b scrambler/descrambler invertibility
      let enc = scram64Step(58'h123456789ABCDEF, 64'hCAFEBABE_DEADBEEF);
      let dec = descram64Step(58'h123456789ABCDEF, tpl_2(enc));
      if (tpl_2(dec) != 64'hCAFEBABE_DEADBEEF) $finish(1);
      // Verify 8b/10b K28.5 encode/decode
      Codec8b10b c8 = Codec8b10b { dummy: 0 };
      Tuple2#(Bit#(10), Bit#(1)) k = lineEncode(c8, True, 8'hBC, 1'b0);
      Tuple4#(Bit#(8), Bool, Bool, Bit#(1)) kd = lineDecode(c8, tpl_1(k), 1'b0);
      if (tpl_1(kd) != 8'hBC || !tpl_2(kd)) $finish(1);
      step <= 1;
    end else if (step < 5) begin
      pcs.lanes[0].pmaRx(10'b0011111010, True);
      pcs.lanes[1].pmaRx(10'b0011111010, True);
      cdr.sample4x(4'b0101);
      let b <- prbs.nextTx;
      prbs.checkRx(b);
      step <= step + 1;
    end else begin
      if (!pcs.allLocked) $finish(1);
      if (prbs.errCount != 0) $finish(1);
      $display("PASS SerdesPhyTb");
      $finish(0);
    end
  endrule
endmodule
endpackage

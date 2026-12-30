package RfDspTb;

import RfAbi::*;
import DdcDuc::*;
import IqCalib::*;

(* synthesize *)
module mkRfDspTb(Empty);
  RfDdcIfc   ddc <- mkRfDdc;
  RfDucIfc   duc <- mkRfDuc;
  IqCalibIfc cal <- mkIqCalib;

  Reg#(UInt#(8)) cyc <- mkReg(0);
  Reg#(Bool) sawDdc  <- mkReg(False);
  Reg#(Bool) sawDuc  <- mkReg(False);
  Reg#(Bool) sawCal  <- mkReg(False);

  rule tick;
    cyc <= cyc + 1;
    IqSample#(12) tone = IqSample { i: 12'd512, q: 12'd0 };
    ddc.step(cyc < 20, tone, 4'd1);
    duc.step(cyc < 20, tone, 4'd1);
    cal.cfg(12'd1024, 12'd0);
    cal.step(cyc < 20, False, IqSample { i: 12'd400, q: -12'd300 });

    if (ddc.outValid) sawDdc <= True;
    if (duc.outValid) sawDuc <= True;
    if (cal.outValid) begin
      if (cal.outSample.i != 12'd400 || cal.outSample.q != -12'd300) begin
        $display("FAIL_IQ_UNITY i=%0d q=%0d", cal.outSample.i, cal.outSample.q);
        $fatal(1);
      end
      sawCal <= True;
    end
    if (cyc == 24) begin
      if (!(sawDdc && sawDuc && sawCal)) begin
        $display("FAIL_RF_DSP_MISSING ddc=%0d duc=%0d cal=%0d", sawDdc, sawDuc, sawCal);
        $fatal(1);
      end
      $display("RF_DSP_TB_PASS");
      $finish(0);
    end
  endrule
endmodule

endpackage

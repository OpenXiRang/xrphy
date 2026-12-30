package IqCalibFormalTop;

import RfAbi::*;
import IqCalib::*;

interface IqCalibFormalIfc;
  (* always_ready, always_enabled *)
  method Action step(Bool en, Bool dcocEn, Int#(12) g, Int#(12) p, Int#(12) inI, Int#(12) inQ);
  (* always_ready *) method Bool     outValid;
  (* always_ready *) method Int#(12) outI;
  (* always_ready *) method Int#(12) outQ;
endinterface

(* synthesize *)
module mkIqCalibFormalTop(IqCalibFormalIfc);
  IqCalibIfc dut <- mkIqCalib;

  method Action step(Bool en, Bool dcocEn, Int#(12) g, Int#(12) p, Int#(12) inI, Int#(12) inQ);
    dut.cfg(g, p);
    dut.step(en, dcocEn, IqSample { i: inI, q: inQ });
  endmethod
  method Bool     outValid = dut.outValid;
  method Int#(12) outI     = dut.outSample.i;
  method Int#(12) outQ     = dut.outSample.q;
endmodule

endpackage

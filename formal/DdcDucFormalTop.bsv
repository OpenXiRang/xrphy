package DdcDucFormalTop;

import RfAbi::*;
import DdcDuc::*;

interface DdcDucFormalIfc;
  (* always_ready, always_enabled *)
  method Action step(Bool en, Int#(12) inI, Int#(12) inQ, Bit#(4) ftw);
  (* always_ready *) method Bool     ddcValid;
  (* always_ready *) method Int#(12) ddcI;
  (* always_ready *) method Int#(12) ddcQ;
  (* always_ready *) method Bool     ducValid;
  (* always_ready *) method Int#(12) ducI;
  (* always_ready *) method Int#(12) ducQ;
endinterface

(* synthesize *)
module mkDdcDucFormalTop(DdcDucFormalIfc);
  RfDdcIfc ddc <- mkRfDdc;
  RfDucIfc duc <- mkRfDuc;

  method Action step(Bool en, Int#(12) inI, Int#(12) inQ, Bit#(4) ftw);
    IqSample#(12) s = IqSample { i: inI, q: inQ };
    ddc.step(en, s, ftw);
    duc.step(en, s, ftw);
  endmethod
  method Bool     ddcValid = ddc.outValid;
  method Int#(12) ddcI     = ddc.outSample.i;
  method Int#(12) ddcQ     = ddc.outSample.q;
  method Bool     ducValid = duc.outValid;
  method Int#(12) ducI     = duc.outSample.i;
  method Int#(12) ducQ     = duc.outSample.q;
endmodule

endpackage

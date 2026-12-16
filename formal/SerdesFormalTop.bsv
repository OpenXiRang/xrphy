package SerdesFormalTop;

import SerdesAbi::*;
import SerdesPcs::*;

interface SerdesFormalIfc;
  (* always_ready, always_enabled *)
  method Action step(Bit#(64) din, Bit#(58) st);
  (* always_ready *) method Bool ok;
endinterface

(* synthesize *)
module mkSerdesFormalTop(SerdesFormalIfc);
  Wire#(Bool) okW <- mkDWire(True);

  method Action step(Bit#(64) din, Bit#(58) st);
    let enc = scram64Step(st, din);
    let dec = descram64Step(st, tpl_2(enc));
    okW <= (tpl_2(dec) == din);
  endmethod

  method Bool ok = okW;
endmodule
endpackage

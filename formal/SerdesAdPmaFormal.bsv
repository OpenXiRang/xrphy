package SerdesAdPmaFormal;

import TechAbi::*;
import SerdesPma::*;

interface FormalAdSerdesPmaIfc;
  (* always_ready, always_enabled *)
  method Action ctrl(Bool txEn, Bool rxEn, Bit#(3) rate, Bit#(2) pd, Bit#(20) txSym);
  (* always_ready *) method Bool     pllLock;
  (* always_ready *) method Bit#(2)  cdrLock;
  (* always_ready *) method Bit#(20) rxSym;
endinterface

(* synthesize *)
module mkFormalAdSerdesPma(FormalAdSerdesPmaIfc);
  AdSerdesPmaIfc#(2, 10) dut <- mkAllDigitalSerdesPma(2);
  method Action ctrl(Bool txEn, Bool rxEn, Bit#(3) rate, Bit#(2) pd, Bit#(20) txSym);
    dut.phy.laneCtrl(txEn, rxEn, rate, pd);
    dut.phy.txSym(txSym);
  endmethod
  method Bool     pllLock = dut.phy.pllLock;
  method Bit#(2)  cdrLock = dut.phy.cdrLock;
  method Bit#(20) rxSym   = dut.phy.rxSym;
endmodule

endpackage

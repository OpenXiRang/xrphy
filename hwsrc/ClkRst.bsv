package ClkRst;

import Clocks::*;
import SysIf::*;

module mkBitSync#(Clock srcClk, Reset srcRst, Clock dstClk)(BitSyncIfc);
  SyncBitIfc#(Bool) s <- mkSyncBitToCC(srcClk, srcRst);
  method Action put(Bool v) = s.send(v);
  method Bool get = s.read;
endmodule

module mkTechCg(TechCgIfc);
  Reg#(Bool) latchedEn <- mkReg(False);
  Wire#(Bool) wEn <- mkDWire(False);
  Wire#(Bool) wScan <- mkDWire(False);

  rule upd;
    latchedEn <= wEn || wScan;
  endrule

  method Action en(Bool e, Bool scanEn);
    wEn <= e;
    wScan <= scanEn;
  endmethod

  method Bool gatedEn = latchedEn;
endmodule

module mkRstSync#(Clock dstClk, Reset srcRst, Bool bypass)(Reset);
  MakeResetIfc r <- mkReset(2, False, dstClk);
  rule drive (bypass);
    r.assertReset;
  endrule
  return r.new_rst;
endmodule

module mkClkMux#(Clock c0, Clock c1, Bool sel)(Clock);
  return sel ? c1 : c0;
endmodule

endpackage

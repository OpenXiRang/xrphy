package PadRing;

import Pad::*;
import TechAbi::*;

interface DebounceIfc;
  (* always_ready, always_enabled *) method Action rawIn(Bool v);
  (* always_ready *) method Bool stableOut;
endinterface

module mkDebouncer#(Integer cycles)(DebounceIfc);
  Reg#(Bool)     stableR <- mkReg(False);
  Reg#(UInt#(8)) cntR    <- mkReg(0);
  Wire#(Bool)    wIn     <- mkDWire(False);

  rule tick;
    if (wIn == stableR) begin
      cntR <= 0;
    end else if (cntR + 1 >= fromInteger(cycles)) begin
      stableR <= wIn;
      cntR <= 0;
    end else begin
      cntR <= cntR + 1;
    end
  endrule

  method Action rawIn(Bool v);
    wIn <= v;
  endmethod
  method Bool stableOut = stableR;
endmodule

interface EdgeSyncIfc;
  (* always_ready, always_enabled *) method Action rawIn(Bool v);
  (* always_ready *) method Bool synced;
  (* always_ready *) method Bool risePulse;
  (* always_ready *) method Bool fallPulse;
endinterface

module mkEdgeSync(EdgeSyncIfc);
  Reg#(Bool)  s0   <- mkReg(False);
  Reg#(Bool)  s1   <- mkReg(False);
  Reg#(Bool)  prev <- mkReg(False);
  Wire#(Bool) wIn  <- mkDWire(False);

  rule step;
    s0   <= wIn;
    s1   <= s0;
    prev <= s1;
  endrule

  method Action rawIn(Bool v);
    wIn <= v;
  endmethod
  method Bool synced    = s1;
  method Bool risePulse = s1 && !prev;
  method Bool fallPulse = !s1 && prev;
endmodule

module mkPadDriver#(TechPadIfc#(n) tp, PadCtl#(n) ctl)(TechPadIfc#(n));
  method Action drive(PadCtl#(n) c, Bit#(n) outData) = tp.drive(c, outData);
  method Bit#(n) padIn = tp.padIn;
endmodule

endpackage

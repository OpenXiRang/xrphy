package SerdesFormalSuites;

import Vector::*;
import SerdesAbi::*;
import SerdesPcs::*;
import Code8b10b::*;
import DfiTrain::*;

interface Formal8b10bIfc;
  (* always_ready, always_enabled *)
  method Action step(Bit#(8) d, Bool isk, Bit#(1) rd);
  (* always_ready *) method Bool ok;
endinterface

(* synthesize *)
module mkFormal8b10b(Formal8b10bIfc);
  Wire#(Bool) okW <- mkDWire(True);
  method Action step(Bit#(8) d, Bool isk, Bit#(1) rd);
    let validK = isValidK(d);
    let enc = encode8b10b(d, isk, rd);
    let dec = decode8b10b(enc.sym, rd);
    Bit#(4) ones = zeroExtend(pack(countOnes(enc.sym)));
    Bool balanced = (ones == 4) || (ones == 5) || (ones == 6);
    Bool checkBijective = (dec.dat == d && dec.isk == isk && !dec.err && dec.rd == enc.rd);
    okW <= (!isk || validK) ? (balanced && checkBijective) : True;
  endmethod
  method Bool ok = okW;
endmodule

interface FormalScramIfc;
  (* always_ready, always_enabled *)
  method Action step(Bit#(64) d1, Bit#(64) d2, Bit#(58) stTx, Bit#(58) stRx,
                     Bit#(128) w1, Bit#(128) w2, Bit#(23) sTx, Bit#(23) sRx);
  (* always_ready *) method Bool ok;
endinterface

(* synthesize *)
module mkFormalScram(FormalScramIfc);
  Wire#(Bool) okW <- mkDWire(True);
  method Action step(Bit#(64) d1, Bit#(64) d2, Bit#(58) stTx, Bit#(58) stRx,
                     Bit#(128) w1, Bit#(128) w2, Bit#(23) sTx, Bit#(23) sRx);
    Codec64b66b c64 = Codec64b66b { tag: 0 };
    let e64_1 = lineEncode(c64, False, d1, stTx);
    let d64_1 = lineDecode(c64, e64_1.sym, stRx);
    let e64_2 = lineEncode(c64, False, d2, e64_1.next);
    let d64_2 = lineDecode(c64, e64_2.sym, d64_1.next);

    Codec128b130b c128 = Codec128b130b { tag: 0 };
    let e128_1 = lineEncode(c128, False, w1, sTx);
    let d128_1 = lineDecode(c128, e128_1.sym, sRx);
    let e128_2 = lineEncode(c128, False, w2, e128_1.next);
    let d128_2 = lineDecode(c128, e128_2.sym, d128_1.next);

    okW <= (d64_2.dat == d2 && !d64_2.err && e64_2.next == d64_2.next &&
            d128_2.dat == w2 && !d128_2.err && e128_2.next == d128_2.next);
  endmethod
  method Bool ok = okW;
endmodule

interface FormalSkpIfc;
  (* always_ready, always_enabled *)
  method Action step(Bit#(10) d, Bool isSkp, Bool doEnq, Bool doDeq);
  (* always_ready *) method Bool ok;
endinterface

(* synthesize *)
module mkFormalSkpElastic(FormalSkpIfc);
  ElasticBufIfc#(10) eb <- mkSkpElasticBuf;
  Wire#(Bit#(10)) dW   <- mkDWire(0);
  Wire#(Bool)     skpW <- mkDWire(False);
  Wire#(Bool)     enqW <- mkDWire(False);
  Wire#(Bool)     deqW <- mkDWire(False);

  rule tick;
    let c = eb.count;
    if (enqW && (c < 8 || (skpW && c >= 6))) eb.enq(dW, skpW);
    else if (deqW && c > 0) begin
      let _ <- eb.deq;
    end
  endrule

  method Action step(Bit#(10) d, Bool isSkp, Bool doEnq, Bool doDeq);
    dW <= d; skpW <= isSkp; enqW <= doEnq; deqW <= doDeq;
  endmethod
  method Bool ok = !(eb.overflow || eb.underflow);
endmodule

interface FormalDeskewIfc;
  (* always_ready, always_enabled *)
  method Action step(Bit#(10) d0, Bit#(10) d1, Bit#(2) mk);
  (* always_ready *) method Bool ok;
endinterface

(* synthesize *)
module mkFormalDeskew(FormalDeskewIfc);
  LaneDeskewIfc#(2, 10) dsk <- mkLaneDeskew;
  Reg#(Bit#(2)) seenModel <- mkReg(0);
  Wire#(Bit#(10)) d0W <- mkDWire(0);
  Wire#(Bit#(10)) d1W <- mkDWire(0);
  Wire#(Bit#(2))  mkW <- mkDWire(0);

  rule tick;
    Vector#(2, Bit#(10)) dv = newVector;
    dv[0] = d0W;
    dv[1] = d1W;
    dsk.feed(dv, mkW);
    seenModel <= seenModel | mkW;
  endrule

  method Action step(Bit#(10) d0, Bit#(10) d1, Bit#(2) mk);
    d0W <= d0; d1W <= d1; mkW <= mk;
  endmethod
  method Bool ok = (dsk.aligned == (seenModel == 2'b11));
endmodule

interface FormalDfiTurnIfc;
  (* always_ready, always_enabled *)
  method Action req(Bool isWr, Bool isRd);
  (* always_ready *) method Bool ok;
endinterface

(* synthesize *)
module mkFormalDfiTurn(FormalDfiTurnIfc);
  DfiTrainIfc fsm <- mkDfiTrainFsm(2, 2);
  Reg#(Bool) prevWr <- mkReg(False);
  Reg#(Bool) prevRd <- mkReg(False);
  Wire#(Bool) wW    <- mkDWire(False);
  Wire#(Bool) rW    <- mkDWire(False);
  Wire#(Bool) okW   <- mkDWire(True);

  rule check;
    Bool fireWr = wW && fsm.allowWr;
    Bool fireRd = rW && fsm.allowRd;
    fsm.busReq(fireWr, fireRd);
    okW <= !((fireWr && prevRd && fsm.turnaroundActive) ||
             (fireRd && prevWr && fsm.turnaroundActive));
    if (fireWr) begin prevWr <= True; prevRd <= False; end
    else if (fireRd) begin prevRd <= True; prevWr <= False; end
  endrule

  method Action req(Bool isWr, Bool isRd);
    wW <= isWr;
    rW <= isRd;
  endmethod
  method Bool ok = okW;
endmodule

endpackage

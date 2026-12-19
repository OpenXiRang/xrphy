package DfiTrain;

import Vector::*;
import DfiAbi::*;

// DFI 4.0/5.0 training FSM enforcing read/write turnaround guard cycles (tWTR / tRTW).
typedef enum {
  DfiIdle   = 0,
  DfiGate   = 1,
  DfiRdEye  = 2,
  DfiWrLvl  = 3,
  DfiReady  = 4
} DfiTrainState deriving (Bits, Eq, FShow);

interface DfiTrainIfc;
  (* always_ready, always_enabled *) method Action start(Bit#(3) mode);
  (* always_ready, always_enabled *) method Action busReq(Bool isWr, Bool isRd);
  (* always_ready *) method Bool allowWr;
  (* always_ready *) method Bool allowRd;
  (* always_ready *) method Bool turnaroundActive;
  (* always_ready *) method Bool trainDone;
  (* always_ready *) method Bool initComplete;
  (* always_ready *) method DfiTrainState state;
endinterface

module mkDfiTrainFsm#(UInt#(4) tWtr, UInt#(4) tRtw)(DfiTrainIfc);
  Reg#(DfiTrainState) stR       <- mkReg(DfiReady);
  Reg#(UInt#(4))      trainCnt  <- mkReg(0);
  Reg#(UInt#(4))      guardCnt  <- mkReg(0);
  Reg#(Bool)          lastWasWr <- mkReg(False);
  Reg#(Bool)          lastWasRd <- mkReg(False);
  Reg#(Bool)          doneR     <- mkReg(True);

  Wire#(Bit#(3))      startW    <- mkDWire(0);
  Wire#(Bool)         reqWrW    <- mkDWire(False);
  Wire#(Bool)         reqRdW    <- mkDWire(False);

  Bool canWrNow = (stR == DfiReady) && ((guardCnt == 0) || lastWasWr);
  Bool canRdNow = (stR == DfiReady) && ((guardCnt == 0) || lastWasRd);

  rule update;
    if (startW != 0 && stR == DfiReady) begin
      stR      <= (startW == 1) ? DfiGate : (startW == 2) ? DfiRdEye : DfiWrLvl;
      trainCnt <= 4;
      doneR    <= False;
    end else if (stR != DfiReady) begin
      if (trainCnt == 0) begin
        stR   <= DfiReady;
        doneR <= True;
      end else begin
        trainCnt <= trainCnt - 1;
      end
    end else begin
      if (reqWrW && canWrNow) begin
        lastWasWr <= True;
        lastWasRd <= False;
        guardCnt  <= tWtr;
      end else if (reqRdW && canRdNow) begin
        lastWasWr <= False;
        lastWasRd <= True;
        guardCnt  <= tRtw;
      end else if (guardCnt > 0) begin
        guardCnt  <= guardCnt - 1;
      end
    end
  endrule

  method Action start(Bit#(3) mode);
    startW <= mode;
  endmethod
  method Action busReq(Bool isWr, Bool isRd);
    reqWrW <= isWr;
    reqRdW <= isRd;
  endmethod
  method Bool allowWr = canWrNow;
  method Bool allowRd = canRdNow;
  method Bool turnaroundActive = guardCnt > 0;
  method Bool trainDone = doneR;
  method Bool initComplete = (stR == DfiReady) && doneR;
  method DfiTrainState state = stR;
endmodule

endpackage

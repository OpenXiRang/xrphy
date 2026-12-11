package XrphyTb;

import Vector::*;
import RegIf::*;
import Pad::*;
import TechAbi::*;
import PadRing::*;
import SramWrap::*;

module mkMockSram(TechSramIfc#(8, 32));
  Vector#(16, Reg#(Bit#(32))) mem <- replicateM(mkReg(0));
  Reg#(Bool)     rv <- mkReg(False);
  Reg#(Bit#(32)) rd <- mkReg(0);
  Wire#(Bool)               inV <- mkDWire(False);
  Wire#(TechSramReq#(8, 32)) inR <- mkDWire(unpack(0));

  rule step;
    if (inV) begin
      Bit#(4) idx = truncate(inR.addr);
      if (inR.write) mem[idx] <= applyStrb(mem[idx], inR.wdata, inR.wstrb);
      rd <= mem[idx];
      rv <= True;
    end else begin
      rv <= False;
    end
  endrule

  method Action req(Bool valid, TechSramReq#(8, 32) r);
    inV <= valid;
    inR <= r;
  endmethod
  method Bool     ready  = True;
  method Bool     rvalid = rv;
  method Bit#(32) rdata  = rd;
endmodule

module mkMockPad(TechPadIfc#(4));
  Reg#(Bit#(4)) d <- mkReg(0);
  Wire#(Bit#(4)) wO <- mkDWire(0);
  rule upd; d <= wO; endrule
  method Action drive(PadCtl#(4) ctl, Bit#(4) outData); wO <= outData; endmethod
  method Bit#(4) padIn = d;
endmodule

(* synthesize *)
module mkXrphyTb(Empty);
  TechSramIfc#(8, 32) mSram <- mkMockSram;
  RegTarget#(8, 32)   sramT <- mkTechSramRegTarget(mSram);
  TechPadIfc#(4)      mPad  <- mkMockPad;
  PadCtl#(4) dummyCtl = (interface PadCtl;
    method Bit#(4) ie = 4'hF;
    method Bit#(4) oe = 4'hF;
    method Bit#(4) od = 0;
    method Bit#(4) pu = 0;
    method Bit#(4) pd = 0;
    method Bit#(4) schmitt = 0;
    method Bit#(8) ds = 0;
    method Bit#(4) analog = 0;
  endinterface);
  TechPadIfc#(4)      pDrv <- mkPadDriver(mPad, dummyCtl);
  DebounceIfc         deb  <- mkDebouncer(3);
  EdgeSyncIfc         es   <- mkEdgeSync;

  Reg#(Bit#(4)) cyc <- mkReg(0);
  Reg#(Bool) gotRd <- mkReg(False);

  rule drive;
    deb.rawIn(cyc >= 1 && cyc <= 6);
    es.rawIn(cyc >= 1);
    pDrv.drive(dummyCtl, 4'hA);

    if (cyc == 0)
      sramT.req(True, RegReq { addr: 8'h05, write: True, wdata: 32'h1357_2468, wstrb: 4'hF });
    else if (cyc == 3)
      sramT.req(True, RegReq { addr: 8'h05, write: False, wdata: 0, wstrb: 0 });
    else
      sramT.req(False, unpack(0));
  endrule

  rule step;
    if (sramT.rspValid && !gotRd && cyc >= 4) begin
      if (sramT.rsp.rdata != 32'h1357_2468 || sramT.rsp.err) begin
        $display("FAIL SramWrap rdata=%h", sramT.rsp.rdata);
        $finish(1);
      end
      gotRd <= True;
    end
    if (cyc == 8) begin
      if (!gotRd || !deb.stableOut || !es.synced || pDrv.padIn != 4'hA) begin
        $display("FAIL XrphyTb rd=%0d deb=%0d es=%0d pad=%h", gotRd, deb.stableOut, es.synced, pDrv.padIn);
        $finish(1);
      end
      $display("PASS XrphyTb: SramWrap + Debouncer + EdgeSync + PadDriver passed");
      $finish(0);
    end
    cyc <= cyc + 1;
  endrule
endmodule

endpackage

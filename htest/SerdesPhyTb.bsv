package SerdesPhyTb;

import Vector::*;
import SerdesAbi::*;
import SerdesPma::*;
import SerdesPcs::*;
import Code8b10b::*;
import DfiTrain::*;
import TechAbi::*;

(* synthesize *)
module mkSerdesPhyTb(Empty);
  BehavPmaIfc#(10) pma <- mkBehavPmaLane(2);
  OversampleCdrIfc cdr <- mkOversampleCdr;
  SerdesMultiLaneIfc#(2, 10) pcs <- mkSerdesPcsMultiLane(Code8b10b);
  PrbsGenChkIfc prbs <- mkPrbsGenChk;
  GearboxIfc#(64, 66) gbUp <- mkGearbox64to66;
  GearboxIfc#(66, 64) gbDn <- mkGearbox66to64;
  BlockLock66Ifc bl <- mkBlockLock66;
  ElasticBufIfc#(10) eb <- mkSkpElasticBuf;
  LaneDeskewIfc#(2, 10) dsk <- mkLaneDeskew;
  DfiTrainIfc dfi <- mkDfiTrainFsm(2, 2);
  AdSerdesPmaIfc#(2, 10) adpma <- mkAllDigitalSerdesPma(2);

  Reg#(Bit#(8)) step <- mkReg(0);
  Reg#(Bit#(58)) scStTx <- mkReg(codecInit(Codec64b66b { tag: 0 }));
  Reg#(Bit#(58)) scStRx <- mkReg(codecInit(Codec64b66b { tag: 0 }));
  Reg#(Bit#(23)) s128Tx <- mkReg(codecInit(Codec128b130b { tag: 0 }));
  Reg#(Bit#(23)) s128Rx <- mkReg(codecInit(Codec128b130b { tag: 0 }));
  Reg#(Bit#(1))  rdTx   <- mkReg(0);
  Reg#(Bit#(1))  rdRx   <- mkReg(0);

  rule s0 (step == 0 && gbUp.canEnq);
    Codec8b10b c8 = Codec8b10b { tag: 0 };
    let k = lineEncode(c8, True, 8'hBC, rdTx);
    let kd = lineDecode(c8, k.sym, rdRx);
    if (kd.dat != 8'hBC || !kd.isK || kd.err) $finish(1);
    rdTx <= k.next;
    rdRx <= kd.next;

    Codec64b66b c64 = Codec64b66b { tag: 0 };
    let e64 = lineEncode(c64, False, 64'hCAFEBABE_DEADBEEF, scStTx);
    let d64 = lineDecode(c64, e64.sym, scStRx);
    if (d64.dat != 64'hCAFEBABE_DEADBEEF || d64.err || e64.next == scStTx) $finish(1);
    scStTx <= e64.next;
    scStRx <= d64.next;

    Codec128b130b c128 = Codec128b130b { tag: 0 };
    let e128 = lineEncode(c128, False, 128'h01234567_89ABCDEF_FEDCBA98_76543210, s128Tx);
    let d128 = lineDecode(c128, e128.sym, s128Rx);
    if (d128.dat != 128'h01234567_89ABCDEF_FEDCBA98_76543210 || d128.err) $finish(1);
    s128Tx <= e128.next;
    s128Rx <= d128.next;

    CodecBmc cb = CodecBmc { tag: 0 };
    let eb1 = lineEncode(cb, False, 1'b1, codecInit(cb));
    let db1 = lineDecode(cb, eb1.sym, codecInit(cb));
    if (db1.dat != 1'b1 || db1.err) $finish(1);

    CodecDataStrobe cds = CodecDataStrobe { tag: 0 };
    let eds = lineEncode(cds, False, 1'b1, codecInit(cds));
    let dds = lineDecode(cds, eds.sym, codecInit(cds));
    if (dds.dat != 1'b1 || dds.err) $finish(1);

    gbUp.enq(64'h11223344_55667788);
    dfi.busReq(True, False);
    adpma.phy.laneCtrl(True, True, 3'd1, 2'b11);
    adpma.setLoopback(True);
    adpma.setDeemph(4'd0);
    step <= 1;
  endrule

  rule s1 (step == 1 && gbUp.canEnq);
    gbUp.enq(64'h99AABBCC_DDEEFF00);
    if (dfi.allowRd || !dfi.turnaroundActive) $finish(1);
    Codec64b66b c64 = Codec64b66b { tag: 0 };
    let e64 = lineEncode(c64, True, 64'h0000_1111_2222_3333, scStTx);
    let d64 = lineDecode(c64, e64.sym, scStRx);
    if (d64.dat != 64'h0000_1111_2222_3333 || !d64.isK || d64.err) $finish(1);
    dsk.feed(replicate(10'h0FA), 2'b01);
    eb.enq(10'h0FA, False);
    if (adpma.phy.pllLock || adpma.phy.cdrLock != 2'b00) $finish(1);
    adpma.phy.laneCtrl(True, True, 3'd2, 2'b00);
    adpma.phy.txSym({10'h0FA, 10'h305});
    step <= 2;
  endrule

  rule s_bridge (step >= 2 && step < 6 && gbUp.outValid && gbDn.canEnq);
    gbDn.enq(gbUp.outData);
    gbUp.deq;
  endrule

  rule s_step (step >= 2 && step < 6);
    pcs.lanes[0].pmaRx(10'b0011111010, True);
    pcs.lanes[1].pmaRx(10'b0011111010, True);
    cdr.sample4x(4'b0101);
    bl.feedHdr(2'b01);
    dsk.feed(replicate(10'h0FA), 2'b10);
    let b <- prbs.nextTx;
    prbs.checkRx(b);
    adpma.phy.laneCtrl(True, True, 3'd2, 2'b00);
    adpma.phy.txSym({10'h0FA, 10'h305});
    adpma.rxSample4x(8'b0101_1010);
    step <= step + 1;
  endrule

  rule s_done (step >= 6);
    if (!pcs.allLocked) $finish(1);
    if (!dsk.aligned) $finish(1);
    if (prbs.errCount != 0) $finish(1);
    if (!gbDn.outValid || gbDn.outData != 64'h11223344_55667788) $finish(1);
    if (!dfi.allowRd) $finish(1);
    if (!adpma.phy.pllLock || adpma.phy.cdrLock != 2'b11) $finish(1);
    if (adpma.phy.rxSym != {10'h0FA, 10'h305}) $finish(1);
    if (adpma.curRate != 3'd2 || adpma.curPd != 2'b00) $finish(1);
    $display("PASS SerdesPhyTb (7 codecs + Gearbox + Deskew + BlockLock66 + DfiTrain + AdSerdesPma)");
    $finish(0);
  endrule
endmodule
endpackage

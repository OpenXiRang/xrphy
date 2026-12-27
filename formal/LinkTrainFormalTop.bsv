package LinkTrainFormalTop;

import SerdesAbi::*;
import LinkTrain::*;

interface LinkTrainFormalIfc;
  (* always_ready, always_enabled *)
  method Action step(Bool start, Bit#(2) ackBits, Bool stsTrained, Bool stsRxRdy,
                     Bit#(8) fom, Bool polErr, Bool laneRev, Bit#(2) pdBits);
  (* always_ready *) method Bit#(3)  stateBits;
  (* always_ready *) method Bit#(2)  opBits;
  (* always_ready *) method UInt#(5) tapPre;
  (* always_ready *) method UInt#(6) tapMain;
  (* always_ready *) method UInt#(5) tapPost;
  (* always_ready *) method Bool     trained;
  (* always_ready *) method Bool     timedOut;
endinterface

(* synthesize *)
module mkLinkTrainFormalTop(LinkTrainFormalIfc);
  LinkTrainCtrlIfc#(4) dut <- mkLinkTrainFsm(12'd40);

  method Action step(Bool start, Bit#(2) ackBits, Bool stsTrained, Bool stsRxRdy,
                     Bit#(8) fom, Bool polErr, Bool laneRev, Bit#(2) pdBits);
    dut.start(start);
    dut.remoteSts(LinkTrainSts {
      ack: unpack(ackBits), tapSel: 0, trained: stsTrained, rxReady: stsRxRdy
    });
    dut.fomMetric(fom);
    dut.rxPolErr(polErr);
    dut.laneRevDet(laneRev);
    dut.powerDownReq(unpack(pdBits));
  endmethod
  method Bit#(3)  stateBits = pack(dut.state);
  method Bit#(2)  opBits    = pack(dut.cmd.op);
  method UInt#(5) tapPre    = dut.tapPre;
  method UInt#(6) tapMain   = dut.tapMain;
  method UInt#(5) tapPost   = dut.tapPost;
  method Bool     trained   = dut.trained;
  method Bool     timedOut  = dut.timedOut;
endmodule

endpackage

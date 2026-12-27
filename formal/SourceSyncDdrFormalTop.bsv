package SourceSyncDdrFormalTop;

import SerdesAbi::*;
import SourceSyncDdr::*;

interface SourceSyncDdrFormalIfc;
  (* always_ready, always_enabled *)
  method Action step(Bit#(16) txFlit, Bool txVal, Bool credRet, Bit#(4) mask,
                     Bit#(8) rxRise, Bit#(8) rxFall, Bool rxVal);
  (* always_ready *) method Bool     txReady;
  (* always_ready *) method Bit#(8)  ddrTxRise;
  (* always_ready *) method Bit#(8)  ddrTxFall;
  (* always_ready *) method Bit#(16) rxFlit;
  (* always_ready *) method Bool     rxValid;
  (* always_ready *) method UInt#(8) creditsFree;
  (* always_ready *) method Bit#(4)  activeLanes;
endinterface

(* synthesize *)
module mkSourceSyncDdrFormalTop(SourceSyncDdrFormalIfc);
  SourceSyncDdrPhyIfc#(4, 16) dut <- mkSourceSyncDdrPhy(8'd4);

  method Action step(Bit#(16) txFlit, Bool txVal, Bool credRet, Bit#(4) mask,
                     Bit#(8) rxRise, Bit#(8) rxFall, Bool rxVal);
    dut.link.tx_flit(txFlit);
    dut.link.tx_valid(txVal);
    dut.link.credit_ret(credRet);
    dut.link.lane_mask(mask);
    dut.ddrRxEdge(rxRise, rxFall, rxVal);
  endmethod
  method Bool     txReady     = dut.link.tx_ready;
  method Bit#(8)  ddrTxRise   = dut.ddrTxRise;
  method Bit#(8)  ddrTxFall   = dut.ddrTxFall;
  method Bit#(16) rxFlit      = dut.link.rx_flit;
  method Bool     rxValid     = dut.link.rx_valid;
  method UInt#(8) creditsFree = dut.creditsFree;
  method Bit#(4)  activeLanes = dut.activeLanes;
endmodule

endpackage

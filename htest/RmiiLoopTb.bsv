package RmiiLoopTb;

import GetPut::*;
import RmiiTx::*;
import RmiiRx::*;

(* synthesize *)
module mkRmiiLoopTb(Empty);
  RmiiTxIfc tx <- mkRmiiTx;
  RmiiRxIfc rx <- mkRmiiRx;

  Reg#(Bit#(16)) cyc <- mkReg(0);
  Reg#(Bit#(4))  sent <- mkReg(0);
  Reg#(Bit#(4))  got <- mkReg(0);
  Reg#(Bool)     done <- mkReg(False);

  rule tick;
    cyc <= cyc + 1;
    if (cyc > 1000) begin
      $display("TIMEOUT");
      $finish(1);
    end
  endrule

  rule wire_loop;
    rx.pins.wire_in(tx.pins.txd, tx.pins.tx_en, False);
  endrule

  rule feed (sent < 4 && cyc >= 2);
    Bit#(8) b = 8'hA0 + zeroExtend(sent);
    tx.tx.put(tuple2(b, sent == 3));
    sent <= sent + 1;
  endrule

  rule sink (!done);
    let r <- rx.rx.get;
    if (r.last) begin
      if (!r.fcsOk || got != 8) begin
        $display("FAIL fcsOk=%0d got=%0d", r.fcsOk, got);
        $finish(1);
      end
      $display("PASS RmiiLoopTb");
      done <= True;
      $finish(0);
    end else begin
      if (got < 4 && r.dat != (8'hA0 + zeroExtend(got))) begin
        $display("FAIL byte mismatch idx=%0d got=%h", got, r.dat);
        $finish(1);
      end
      got <= got + 1;
    end
  endrule
endmodule

endpackage

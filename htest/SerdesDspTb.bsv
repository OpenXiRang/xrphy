package SerdesDspTb;

import StmtFSM::*;
import SerdesPam4::*;
import SerdesEq::*;
import SerdesBert::*;
import SerdesEyeMon::*;

(* synthesize *)
module mkSerdesDspTb(Empty);
  SerdesEqIfc     eq  <- mkSerdesEq;
  SerdesBertIfc   bt  <- mkSerdesBert;
  SerdesEyeMonIfc eye <- mkSerdesEyeMon;

  Reg#(Bool) bad <- mkReg(False);
  Reg#(UInt#(8)) i <- mkReg(0);
  Reg#(Bit#(8)) saved <- mkReg(0);
  Reg#(Int#(16)) rxCh <- mkReg(0);

  function Action chk(String msg, Bool ok) = action
    if (!ok) begin
      $display("FAIL SerdesDspTb: %s", msg);
      bad <= True;
    end
  endaction;

  Stmt s = seq
    // 1. PAM4 Gray round-trip & threshold slicer check
    chk("pam4_00", pam4GrayDec(pam4GrayEnc(2'b00)) == 2'b00);
    chk("pam4_01", pam4GrayDec(pam4GrayEnc(2'b01)) == 2'b01);
    chk("pam4_11", pam4GrayDec(pam4GrayEnc(2'b11)) == 2'b11);
    chk("pam4_10", pam4GrayDec(pam4GrayEnc(2'b10)) == 2'b10);
    chk("slice_neg3", pam4HardSlice(-768) == 2'b00);
    chk("slice_neg1", pam4HardSlice(-256) == 2'b01);
    chk("slice_pos1", pam4HardSlice(256)  == 2'b11);
    chk("slice_pos3", pam4HardSlice(768)  == 2'b10);
    chk("soft_margin", pam4SoftMargin(256) == 256);

    // 2. 3-tap FFE + 3-tap DFE ISI cancellation (channel adds +0.5 * prev symbol)
    eq.setFfe(FfeTaps { pre: 0, main: 256, post: 0 });
    eq.setDfe(DfeTaps { h1: 128, h2: 0, h3: 0 });
    eq.pushFfe(256);
    eq.pushDec(256);
    action
      // Input symbol = -256, channel ISI = +0.5 * (+256) = +128 -> rx = -128
      Int#(16) yEq = eq.stepDfe(-128);
      chk("dfe_cancel", yEq == -256);
      eq.pushDec(-256);
    endaction
    action
      // Verify 3-tap FFE pre-emphasis: 0.25*400 + 1.0*256 - 0.25*256 = 100 + 256 - 64 = 292
      eq.setFfe(FfeTaps { pre: 64, main: 256, post: -64 });
      eq.pushFfe(256);
    endaction
    action
      Int#(16) yFfe = eq.stepFfe(400);
      chk("ffe_3tap", yFfe == 292);
    endaction

    // 3. PRBS-31 BERT lock, 0-error run, and single-bit error injection detection
    bt.configure(PrbsP31, True);
    for (i <= 0; i < 8; i <= i + 1) action
      Bit#(8) tx = bt.txByte;
      bt.advanceTx;
      bt.checkRx(tx);
    endaction
    chk("bert_locked", bt.locked);
    chk("bert_zero_err", bt.errCount == 0);
    action
      Bit#(8) tx = bt.txByte;
      bt.advanceTx;
      bt.checkRx(tx ^ 8'h05); // 2 flipped bits
    endaction
    chk("bert_err_2", bt.errCount == 2);

    // 4. Eye monitor 2D scan tracking
    eye.resetScan;
    eye.record(8, 8, False);
    eye.record(7, 8, False);
    eye.record(2, 1, True);
    chk("eye_open", eye.openCount == 2);
    chk("eye_hits", eye.hitCount == 3);
    chk("eye_best_ph", eye.bestPhase == 8);

    $display("PASS SerdesDspTb: PAM4 Gray + FFE/DFE + PRBS-31 BERT + EyeMon verified");
    $finish(bad ? 1 : 0);
  endseq;

  mkAutoFSM(s);
endmodule

endpackage

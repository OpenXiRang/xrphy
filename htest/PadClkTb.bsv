package PadClkTb;

import Pad::*;
import SysIf::*;
import ClkRst::*;

(* synthesize *)
module mkPadClkTb(Empty);
  TechCgIfc cg <- mkTechCg;
  Reg#(Bit#(4)) cyc <- mkReg(0);

  rule drive;
    cg.en(cyc == 1, cyc == 3);
  endrule

  rule check;
    if (cyc == 2 && !cg.gatedEn) begin
      $display("FAIL TechCg normal en");
      $finish(1);
    end
    if (cyc == 4 && !cg.gatedEn) begin
      $display("FAIL TechCg scanEn bypass");
      $finish(1);
    end
    if (cyc == 6) begin
      $display("PASS PadClkTb: TechCg normal + scanEn bypass passed");
      $finish(0);
    end
    cyc <= cyc + 1;
  endrule
endmodule

endpackage

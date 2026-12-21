package SerdesDspFormalTop;

import SerdesPam4::*;
import SerdesEq::*;
import SerdesBert::*;

interface FormalSerdesDspIfc;
  (* always_ready *) method Bit#(2)  pam_rt(Bit#(2) pam_in);
  (* always_ready *) method Int#(16) dfe_out(Int#(16) eq_y, Int#(16) eq_d1);
  (* always_ready *) method Bit#(31) prbs_nxt(Bit#(31) prbs_st);
endinterface

(* synthesize *)
module mkFormalSerdesDsp(FormalSerdesDspIfc);
  method Bit#(2) pam_rt(Bit#(2) pam_in) = pam4GrayDec(pam4GrayEnc(pam_in));
  method Int#(16) dfe_out(Int#(16) eq_y, Int#(16) eq_d1) =
    dfeApply3(DfeTaps { h1: 128, h2: 0, h3: 0 }, eq_y, eq_d1, 0, 0);
  method Bit#(31) prbs_nxt(Bit#(31) prbs_st) =
    tpl_1(prbsNextBit(PrbsP31, prbs_st));
endmodule

endpackage

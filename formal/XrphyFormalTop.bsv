package XrphyFormalTop;

import SysIf::*;
import ClkRst::*;

(* synthesize *)
module mkXrphyFormalTop(TechCgIfc);
  TechCgIfc dut <- mkTechCg;
  return dut;
endmodule

endpackage

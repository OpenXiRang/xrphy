import SerdesPcs::*;
(* synthesize *) module mkGb64to66Dut(GearboxIfc#(64, 66)); let m <- mkGearbox64to66; return m; endmodule
(* synthesize *) module mkGb66to64Dut(GearboxIfc#(66, 64)); let m <- mkGearbox66to64; return m; endmodule

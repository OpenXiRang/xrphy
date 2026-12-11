package SramWrap;

import RegIf::*;
import TechAbi::*;

// Adapts a PDK-neutral TechSramIfc provider into a standard RegTarget#(aw, dw).
module mkTechSramRegTarget#(TechSramIfc#(aw, dw) mem)(RegTarget#(aw, dw));
  Reg#(Bool)            busy <- mkReg(False);
  Reg#(Bool)            sent <- mkReg(False);
  Reg#(RegReq#(aw, dw)) held <- mkReg(unpack(0));

  Wire#(Bool)            inV  <- mkDWire(False);
  Wire#(RegReq#(aw, dw)) inR  <- mkDWire(unpack(0));
  Wire#(Bool)            gotW <- mkDWire(False);
  Wire#(Bool)            doneW <- mkDWire(False);

  rule drive;
    Bool go = busy && !sent;
    mem.req(go, TechSramReq {
      addr:  held.addr,
      write: held.write,
      wdata: held.wdata,
      wstrb: held.wstrb
    });
    if (go && mem.ready) gotW <= True;
    if (busy && mem.rvalid) doneW <= True;
  endrule

  rule upd;
    if (doneW) begin
      busy <= False;
      sent <= False;
    end else if (!busy && inV) begin
      busy <= True;
      sent <= False;
      held <= inR;
    end else if (gotW) begin
      sent <= True;
    end
  endrule

  method Action req(Bool valid, RegReq#(aw, dw) r);
    inV <= valid;
    inR <= r;
  endmethod
  method Bool        ready    = !busy;
  method Bool        rspValid = busy && mem.rvalid;
  method RegRsp#(dw) rsp      = RegRsp { rdata: mem.rdata, err: False };
endmodule

endpackage

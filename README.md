<div align="center">

<h1>xrphy</h1>

<a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v2.0.0-4C6A92?style=flat-square"></a>
<img alt="lang" src="https://img.shields.io/badge/lang-BH+BSV-4C6A92?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>OpenXiRang L2 digital SerDes PCS/PMA, DFI training, synthesizable AMS loops, DFT/MBIST, and PDK-agnostic PHY primitives.</sub>

</div>

<hr>

### Modules

- **Clock, Reset, Pad & SRAM (`ClkRst`, `PadRing`, `SramWrap`)**: `mkBitSync`, `mkTechCg`, `mkRstSync`, `mkClkMux`, `mkDebouncer`, `mkEdgeSync`, `mkPadDriver`, `mkTechSramRegTarget`.
- **Serial PHY (`SerdesPcs`, `Code8b10b`, `SerdesPma`, `SerdesPam4`, `SerdesEq`, `SerdesBert`, `SerdesEyeMon`)**: 7 stateful `LineCodec` instances (Raw, full Widmer-Franaszek `8b/10b`, TMDS, `64b/66b`, `128b/130b`, BMC, Data-Strobe), `mkGearbox`, `mkSkpElasticBuf`, `mkLaneDeskew`, PAM4 Gray mapper, CTLE+DFE equalizer, PRBS BERT, eye monitor, and all-digital oversampling PMA.
- **RF Baseband DSP (`hwsrc/rf/{DdcDuc,IqCalib}`)**: `mkRfDdc`, `mkRfDuc`, `ncoCos`, `ncoSin`, `sat12`, and `mkIqCalib` (leaky-integrator DCOC + Q1.10 IQ gain/phase mismatch compensator).
- **Parallel Memory & RMII (`DfiTrain`, `RmiiRx`, `RmiiTx`)**: DFI 4.0/5.0 phase adapter and gate/eye training FSM plus RMII MAC PHY primitives.
- **Synthesizable AMS Loops (`AdpllCtrl`, `DldoLoop`, `TdcCalib`, `TrngHealth90B`)**: PDK-agnostic digital feedback loops bound to `xrabi::TechAbi` analog leaf sockets.
- **DFT (`Mbist`, `Bscan`)**: transparent 10N March C- `mkSramMbist` decorator and IEEE 1149.1 `mkBoundaryScanRing`.

### Usage

```console
$ ran lint xrphy
$ ran test xrphy
```

<hr>

### License

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).

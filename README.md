<div align="center">

<h1>xrphy</h1>

<a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v2.0.0-4C6A92?style=flat-square"></a>
<img alt="lang" src="https://img.shields.io/badge/lang-BSV-4C6A92?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>OpenXiRang L2 PDK-agnostic clock, reset, pad ring, and TechSram adapters bound to xrabi TechABI.</sub>

</div>

<hr>

### Modules

- `ClkRst`: `mkBitSync`, `mkTechCg`, `mkRstSync`, `mkClkMux`.
- `PadRing`: `mkDebouncer`, `mkEdgeSync`, `mkPadDriver`.
- `SramWrap`: `mkTechSramRegTarget`.
- `SerdesPma` / `SerdesPcs` **(RC/RFC)**: `mkBehavPmaLane`, `mkOversampleCdr`, `mkPmaPinBridge`, `mkSerdesPcsLane`, `mkSerdesPcsMultiLane` (provisional until next full-architecture freeze).

### Usage

```console
$ ran lint xrphy
$ ran test xrphy
```

<hr>

### License

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).

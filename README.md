# moonbit-rulesorigin

MoonBit 原产地与供应链累积判定引擎。它提供多层 BOM、CTC/CTH/CTS、RVC、完全获得、加工工序、区域累积、证据链和 JSON/JSONL CLI。

首版只接受结构化数据，不做 OCR、联网取数或数据库接入。完整说明、快速开始、包结构和比赛提案见 [`README.mbt.md`](README.mbt.md)。

```bash
moon check --target all --deny-warn
moon test --target all --deny-warn
moon run cmd/rulesorigin -- --demo
```

项目采用 Apache-2.0，来源和生态重合检查见 [`docs/source-attribution.md`](docs/source-attribution.md) 与 [`findings.md`](findings.md)。

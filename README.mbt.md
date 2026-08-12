# moonbit-rulesorigin

MoonBit 原产地与供应链累积判定引擎。它把商品、材料、供应商声明、加工步骤、产品编码和证据链组织成可复盘的 BOM 判定输入，并输出 `Qualified`、`NotQualified` 或 `InsufficientInformation` 三态结果。

本项目面向 2026 年 8 月 MoonBit 黑客松的第一阶段交付：结构化数据输入、类型安全的规则库、JSON/JSONL CLI 和可审计的证据引用。第一阶段不做 OCR、联网取数或数据库接入，保证核心判定可测试、可嵌入、可复盘。

## What it covers

- 多层 BOM 图：节点、边、数量、金额、拓扑校验和环检测。
- 原产地事实：完全获得、原产/非原产/未知状态、供应商区域与声明引用。
- 税则改变：CTC、CTH、CTS 的 2/4/6 位级别比较和例外位。
- 区域价值成分：以整数基点表示百分比，避免浮点边界误差。
- 加工规则：必需工序、指定区域和最小加工禁止工序。
- 累积：无累积、双边累积、区域累积和跨境加工模式。
- 规则版本基础字段：协定编号、版本、生效日期、成员区域。
- 证据链：每个材料返回状态、主体和说明，缺失事实单独列出。
- 结构化 JSON 输入与 JSONL 批处理输出。

CLI 参数、退出码和 shell 适配说明见 [`docs/api/cli-contract.md`](docs/api/cli-contract.md)。当前跨目标测试矩阵为 21/21。

## Quick start

需要最新版 MoonBit 工具链。当前仓库开发验证版本记录在 CI 中。

```bash
moon check --target all --deny-warn
moon test --target all --deny-warn
moon fmt --check
moon info
git diff --exit-code
```

运行仓库内置的端到端示例：

```bash
moon run cmd/rulesorigin -- --demo
```

JSON codec 和 CLI 单元测试覆盖结构化输入。Unix shell 可以把短 JSON 作为单个参数传给 `--json`；批量程序调用使用 `--jsonl`。Windows shell 对 JSON 引号的转义规则不同，推荐先在程序中调用 `codec`，或使用 `--demo` 验证安装。

```powershell
moon run cmd/rulesorigin -- --demo
```

输入字段和规则示例见 [`examples/basic.json`](examples/basic.json)，领域语义见 [`docs/domain/rules-of-origin.md`](docs/domain/rules-of-origin.md)。

## Package layout

| Package | Responsibility |
| --- | --- |
| `core` | 原产地事实、证据、协定版本和输入错误 |
| `evaluate` | BOM 图校验、三态决策、规则结果和证据引用 |
| `rules` | 税则改变、RVC、加工和累积策略 |
| `codec` | JSON DTO、领域转换和稳定 JSON 输出 |
| `cli` | `--json` / `--jsonl` 命令逻辑 |
| `cmd/rulesorigin` | 可执行入口 |

## Scope and extension points

首版只接受结构化数据；后续可在 codec 外增加 OCR 适配器、原产地证书生成、供应商协同、规则差异比较和采购替代分析。核心库不依赖网络、文件系统或数据库，调用方可以在服务端、批处理或 WASM 环境中复用它。

## Ecosystem overlap check

提交前在 MoonCakes 以 `origin`、`customs`、`tariff`、`supply chain`、`BOM`、`provenance`、`rules of origin` 等关键词检索，没有发现成熟的 MoonBit 原产地判定引擎。`moonflowgraph`、`graph-algebra` 和 `license_checker` 是相邻但不同的图、算法或许可证工具，本项目没有复制或依赖它们；差异记录在 [`findings.md`](findings.md)。

## Competition proposal and provenance

- 黑客松一页提案：[`docs/competition/proposal.md`](docs/competition/proposal.md)
- 领域边界：[`docs/domain/rules-of-origin.md`](docs/domain/rules-of-origin.md)
- 来源与原创性说明：[`docs/source-attribution.md`](docs/source-attribution.md)
- 自查清单：[`docs/competition/osc2026-self-audit.md`](docs/competition/osc2026-self-audit.md)

本项目是原创 MoonBit 实现，不是第三方项目移植。所有有效提交使用仓库创建者 `hjuuhj` 的 Git 身份完成。

## License

Apache-2.0，见 [`LICENSE`](LICENSE)。

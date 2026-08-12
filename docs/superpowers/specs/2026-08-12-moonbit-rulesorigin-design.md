# MoonBit RulesOrigin 设计说明

## 1. 项目定位

`moonbit-rulesorigin` 是一个面向供应链与贸易合规场景的 MoonBit 原产地与供应链累积判定引擎。它将产品、供应商材料、BOM 层级、加工步骤、产品编码、证据和协定版本组织为可复盘的结构化模型，并对典型原产地规则给出：

- 合格（`Qualified`）
- 不合格（`NotQualified`）
- 信息不足（`InsufficientInformation`）

第一期交付为可复用的类型化 MoonBit 库和 JSON/JSONL CLI 示例。不做 OCR、不连接网络、不依赖数据库、不自动下载或解释外部法规。规则配置和业务事实分离，便于未来接入证书生成、供应商协同、规则差异比较和采购替代分析。

项目属于规则引擎/供应链分析方向，已对 MoonCakes 中的原产地、关税、供应链、BOM、规则引擎、图和溯源关键词进行检索。没有发现直接实现 CTC/CTH/CTS、RVC、完全获得或区域累积判定的成熟 MoonBit 包。通用图与溯源包不提供贸易原产地语义，因此项目将自有领域模型与评估逻辑作为核心，不复制或依赖其实现。

## 2. 目标与非目标

### 目标

1. 用类型化模型表达产品、材料、供应商声明、编码、加工步骤、证据和协定版本。
2. 构建可验证的多层 BOM 图，检测断链、重复节点和环。
3. 支持 CTC、CTH、CTS、RVC、完全获得、加工工序、最小加工和累积策略。
4. 保留规则逐项结果、计算输入、缺失信息和材料级证据链。
5. 支持按协定版本和生效日期复盘历史判定。
6. 提供可执行 JSON/JSONL 示例、稳定的 JSON/Markdown 报告和清晰的退出码。
7. 通过 MoonBit 最新工具链的格式、信息、检查、测试、构建和 CI 验证。

### 非目标

1. 第一期不做 OCR、扫描件解析、网页抓取或法规自动更新。
2. 第一期不实现数据库、网络服务、供应商登录协作或前端界面。
3. 第一期不宣称提供法律意见，也不替用户选择未提供的协定规则。
4. 不实现通用规则 DSL；先使用类型化规则构造器，待领域模型稳定后再评估 DSL。
5. 不移植第三方实现；核心算法和领域模型以原创 MoonBit 代码实现。

## 3. 架构

```text
moonbit-rulesorigin/
├── core/                 # 产品、BOM、材料、证据、版本等公共领域类型
├── rules/                # 原产地规则类型与规则组合器
├── evaluate/             # 图验证、累积计算、规则评估和证据链聚合
├── codec/                # JSON/JSONL 输入输出与字段校验
├── cmd/rulesorigin/      # CLI 入口和报告输出
├── examples/             # 多个可运行 BOM 与边界案例
├── docs/                 # 设计、申报、领域说明和决策记录
└── scripts/              # 本地验收、规模统计和仓库自查
```

公共具体类型由 `core`、`rules` 或 `evaluate` 等公开职责包拥有；`internal/*` 只用于不暴露公共领域类型的实现辅助。各包通过明确的输入/输出边界协作，CLI 只调用公开库 API，不把规则逻辑复制到命令行代码中。

## 4. 领域模型

### 4.1 事实模型

- `Product`：产品 ID、产品编码、申报价值、目标区域、BOM 根节点和生产信息。
- `MaterialNode`：材料 ID、数量、价值、编码、原产地状态、供应商和声明引用。
- `ProcessStep`：步骤 ID、节点引用、工序类型、所在国家/区域、顺序和可选持续时间。
- `SupplierDeclaration`：供应商、材料、声明的原产地、协定区域、有效期和证据引用。
- `Evidence`：来源类型、来源引用、提供方、材料/步骤关联、可信状态和说明。
- `AgreementVersion`：协定 ID、版本、生效日期、成员区域、规则集和累积策略。
- `OriginRule`：完全获得、税则改变、RVC、加工要求、最小加工等类型化规则。

所有实体使用稳定字符串 ID。引用只通过 ID 建立，便于 JSONL 聚合、诊断和未来接入其他存储。

### 4.2 数值和日期

- 金额使用整数最小货币单位或明确的定点整数，不使用浮点数参与资格判定。
- RVC 使用整数基点或百分比整数，并由规则明确比较符；临界值不会因浮点舍入改变结果。
- 协定版本和生效日期是显式输入，不依赖当前默认版本。

### 4.3 BOM 图

BOM 边表示材料节点对装配产品的贡献。构建器检查：重复 ID、未知引用、产品/材料关系错误、负数数量、空根节点和环。合法图按拓扑顺序评估，保留每一层的中间贡献和证据。

## 5. 规则与判定

### 5.1 规则族

- `CompleteAcquisition`：检查产品及材料是否满足指定完全获得条件；缺少必要事实时返回信息不足。
- `TariffShift`：按编码位数和允许/排除范围支持 CTC、CTH、CTS，并支持协定特定例外。
- `RegionalValueContent`：支持 build-down 与 build-up 公式；记录分子、分母、阈值和比较符。
- `ProcessingRequirement`：检查规定工序、国家/区域、顺序和必要步骤。
- `MinimalProcessing`：识别仅包装、分装、清洁、贴标、保存等不足以赋予原产地的操作。
- `Accumulation`：显式配置双边累积、区域累积和跨境加工；只有成员关系、材料原产地和加工条件均满足才计入。

### 5.2 结果语义

- `Qualified`：必要事实完整，且规则集要求的规则通过。
- `NotQualified`：必要事实完整，并存在明确失败规则或禁止条件。
- `InsufficientInformation`：材料来源、BOM 引用、RVC 分母、加工地点或证据等必要事实缺失。

结构错误不是业务判定结果：重复节点、环、非法编码、负数量和版本日期冲突返回明确的输入/图错误。

规则组合器必须明确“任一规则通过”还是“全部必要规则通过”，不能隐式猜测。每个规则结果包含规则 ID、协定版本、状态、计算输入、结论、缺失字段和证据引用。

## 6. 证据链

```text
Decision
└── RuleEvaluation[]
    ├── rule_id / agreement_version
    ├── status
    ├── calculation_inputs
    ├── conclusion
    └── EvidenceRef[]
        ├── material/process node
        ├── evidence kind
        ├── source reference
        ├── provider
        └── confidence/status
```

评估器不只返回最终布尔值。每个中间计算节点均关联到材料、加工步骤或声明，形成从最终判定回溯到输入事实的证据链。证据缺失导致信息不足时，报告列出缺失字段和修复建议。

## 7. 数据流与错误处理

```text
JSON/JSONL
   ↓
结构化解码与字段校验
   ↓
BOM 图构建与拓扑验证
   ↓
规则评估与证据链聚合
   ↓
三态结果 + JSON/Markdown 报告
```

顶层输入包含 `schema_version`、`agreement`、`products`、`materials`、`process_steps` 和 `evidence`。规则配置与业务事实分离，同一 BOM 可以用不同协定版本重复评估。

错误分类：

1. `InputError`：JSON 类型、缺字段、重复 ID、非法编码、负数和无效日期。
2. `GraphError`：BOM 断链、环、根节点不一致和节点关系错误。
3. `EvaluationWarning`：证据缺失、信息不足或规则未覆盖；允许其他独立规则继续评估。

JSONL 解析错误包含行号和字段路径。CLI 对输入/图错误返回非零退出码；业务上的不合格和信息不足仍输出完整报告，并使用稳定退出码供脚本区分。

## 8. CLI

```text
moon run cmd/rulesorigin -- \
  --input examples/phone.json \
  --format markdown \
  --agreement RCEP \
  --effective-date 2026-01-01

moon run cmd/rulesorigin -- \
  --input examples/boundary-rvc.jsonl \
  --format json
```

CLI 负责读取结构化输入、选择显式协定版本、执行公开评估 API 并输出 JSON 或 Markdown。报告至少包含状态、协定/版本/日期、逐规则结果、RVC 计算细节、税则改变细节、材料级证据链、缺失字段和建议。

## 9. 测试策略

测试以黑盒公共 API 为主，并辅以必要的白盒图验证测试。覆盖：

- 完全获得成功与缺失事实。
- CTC、CTH、CTS 的位数边界和例外范围。
- RVC 临界值、分母为零、build-up、build-down。
- 最小加工命中与未命中。
- 双边累积、区域累积和跨境加工。
- 多层 BOM、孤立节点、断链和环。
- 缺失证据、协定版本和生效日期边界。
- JSON/JSONL 错误位置、报告稳定性和 CLI 退出码。

README 的 `mbt check` 示例与 examples 目录共享公开 API，并纳入 `moon check`/`moon test`。边界案例使用固定输入，避免时间、网络和随机性造成不稳定结果。

## 10. 文档、CI 与交付检查

仓库必须包含完整 README、OSI 认可的开源许可证、来源说明、范围说明、示例、更新日志、设计记录和 CI。CI 参考 MoonBit 社区三平台模板，覆盖当前 MoonBit CLI、`moon version --all`、依赖更新、全目标检查/测试、格式化和信息生成差异检查。项目本地与 CI 目标包括：

```text
moon fmt --deny-warn
moon info --deny-warn
moon check --deny-warn
moon test --deny-warn
moon test --target native --deny-warn
moon build --target all
```

具体命令以安装的最新工具链实际支持的参数为准；若某个参数在工具链中不存在，CI 必须采用等价的当前官方检查方式，并在文档中记录原因，而不是静默跳过质量门槛。

## 11. 后续扩展

在一期模型和证据链稳定后，可增加：

- 原产地证书生成和模板化导出。
- 供应商声明收集、有效期提醒和协同工作流。
- 不同协定/版本的规则差异比较。
- 采购替代、材料来源变化和敏感性分析。
- 面向法规专家的可配置规则 DSL。
- OCR 或外部法规数据接入，但必须保留来源、版本和人工复核边界。

## 12. 自检结论

- 范围足够宽，可覆盖多种协定和供应链层级，但一期边界仍可在一个实现周期内交付。
- 领域类型、规则评估、编码和 CLI 职责分离，后续功能不需要重写核心判定器。
- 业务三态结果与结构错误分离，避免把坏输入伪装成“信息不足”。
- 数值判定采用定点整数，避免临界 RVC 的浮点误差。
- 项目为原创实现，不是其他语言项目移植，不引入来源不明代码或素材。
- 已明确 MoonCakes 邻近包的边界，不把通用图/溯源库宣称为同类替代品。

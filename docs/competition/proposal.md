# MoonBit 原产地与供应链累积判定引擎

## Existing basis

项目已经具备 MoonBit 原生的事实模型、BOM 图校验、CTC/CTH/CTS、整数 RVC、加工规则、累积策略、证据链、JSON codec、JSONL CLI 和跨目标测试。当前基础通过 `moon check --target all --deny-warn`、`moon test --target all --deny-warn`，并有可运行的 `examples/basic.json`。

## Planned additions

黑客松阶段将继续扩大规则组合能力：补齐供应商声明的有效期与证据冲突处理、完善双边/区域/跨境累积的边界案例、增加规则版本比较和更完整的审计输出。外围方向保持可扩展，但不在第一阶段引入 OCR、网络服务或数据库。

## Goal and technical route

核心采用“领域事实 -> 可组合规则 -> 证据化决策”的三层路线。`core` 保存输入事实和版本信息；`evaluate` 校验 DAG 并汇总规则；`rules` 只表达可测试的贸易规则；`codec` 和 CLI 负责结构化输入输出。百分比用整数基点计算，结果固定为合格、不合格、信息不足三态，并为每条规则返回原因和材料证据引用。

## Functionality, tests, and documentation

测试覆盖多层 BOM、缺失节点、环、临界 RVC、未知原产地、最小加工失败、CTC/CTH/CTS、累积成员边界、JSON/JSONL 和跨目标运行。README、领域语义、来源说明、CHANGELOG、CI 和自查清单随仓库提交。

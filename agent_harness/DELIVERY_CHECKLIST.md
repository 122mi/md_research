# MD 三份交付物的交付前校验

版本：1.0；来源：[用户最低清单](../learning/checklist.md)，以及直接完整读取的四份反馈/历史报告原文：[learning/v2+v3/v2+v3suggestion.md](../learning/v2+v3/v2+v3suggestion.md)、[learning/v2+v3/v2report.md](../learning/v2+v3/v2report.md)、[learning/v2+v3/v3report.md](../learning/v2+v3/v3report.md)、[learning/error.md](../learning/error.md)。本表实例化原清单，不修改原始学习文件；历史报告/PASS 不认证当前算法。适用于完整算法功能任务；纯文档/工具任务可按 scope 说明缩减。

## 如何使用

三份交付物为算法报告、独立 `preprocessing.md`、实际 MATLAB `.m` 源码及测试。先从每份交付物独立抽取算法清单和参数表，再交叉比较；不要从同一手写清单复制三次后宣称一致。

1. 按需求声明 `profile`：`force-field`、`integrator`、`coupling` 或 `mixed`。前者检查完整势能/力和参数段；积分器检查连续/离散更新、外部力/维里合同及明确测试势；耦合器检查耦合方程、状态和上游力合同。混合任务叠加适用检查。
2. 下表每项给 `pass / fail / n/a / pending / blocked / stale`，严重性 `Blocker / Warning / Info`，证据文件与定位、修复建议。`n/a` 须有来自需求范围的非空文字理由，不能因缺证或失败而使用。完整算法交付的基础项 C01–C03、A01/A03、M01–M03、X01/X02、L01、V01 不能豁免；未执行就是 pending/blocked。Blocker 的关键存疑项保持 pending，不降级为 Warning 以放行。
3. 用 `reports/templates/self-check.json` 的结构记录三份报告及汇总；按下表补齐检查 ID。每个 pass 必须有实际证据定位；源文件、输入、运行日志应在数值证据 manifest 中绑定版本/hash。
4. `python3 tools/check_delivery_self_check.py reports/<task>/self-check.json` 只校验结构、覆盖、计数和证据路径/可选哈希。它不阅读证据含义，不能判断科学正确性。人工或审查代理仍须核对原文、方程和日志。
5. Blocker 全部适用项通过，三向一致性通过，才是 `READY_FOR_REVIEW`；不是专家批准，也不是 `FINAL_ACCEPTED`。科学、实际源码执行、全部必需模块/组合参考检查和要求的性能另行验收。

## 检查 ID 与最低要求

| ID | 适用交付物 | 默认级别 | 核对内容 | 原清单 |
|---|---|---|---|---|
| C01 | 三份各查 | Warning | 标题/版本/日期/agent，需求复述、范围与假设；代码可由同包说明覆盖 | §1 |
| C02 | 三份各查 | Blocker | 关键数值、单位、参数来源或推导；物理/单位/平台定标区分 | §1、§3–4 |
| C03 | 三份各查 | Blocker | 关键参考真实可定位，抽查原文或代码实际存在 | §1 |
| A01 | 算法报告 | Blocker | 先对照用户已确认来源核对目标模型、物理状态与传播职责；再对所选类型给完整数学模型：力场 E(r) / 积分器 SDE+离散式 / 耦合更新；F=-∇E 及外部力/应力合同；测试 U、F 明确 | §2及需求忠实性 |
| A02 | 算法报告 | Blocker | 积分方法、Δt依据、PBC/截断/邻居/长程处理；系综与温压控制适用条件 | §2 |
| A03 | 算法报告 | Blocker | I/O、数据结构、上下游接口和完整单步表，模块及具体改动 | §2、循环兼容性 |
| A04 | 算法报告 | Warning | 原理引用、验证方案与已完成结果分清，候选取舍有证据 | §2 |
| P01 | 前处理文档 | Blocker | 参数/控制/结构文件字段、类型和组的分配、参数段覆盖适用算法清单 | §3 |
| P02 | 前处理文档 | Blocker | 数值/来源/单位；Δt、截断或不使用理由、邻居、系综、温压及随机参数；非法值规则 | §3 |
| P03 | 前处理文档 | Blocker | 与参考软件的字段、单位、默认值和更新频率映射；缺失接口明确标识 | §3 |
| P04 | 前处理文档 | Warning | ctl/机器格式示例、bin布局（若实际使用），可复现输入/运行命令 | §3 |
| M01 | MATLAB代码 | Blocker | 实际 `.m` 可在明确输入下直接由 Octave 执行，无报错/死循环 | §4 |
| M02 | MATLAB代码 | Blocker | 能量/力及适用状态有限、量级合理；非法输入不能静默传播 NaN/Inf | §4 |
| M03 | MATLAB代码 | Blocker | 适用势能/力项或离散更新全覆盖，公式和实现一致；无静默桩模块 | §4 |
| M04 | MATLAB代码 | Warning | I/O/单位与原理注释、参数化及可读性；MathWorks和Octave执行区别 | §4 |
| X01 | 汇总 | Blocker | 三方分别与用户已确认需求/来源一致，再核对算法/能项/传播子清单；不能因三份错误模型互相一致就通过 | §5及需求忠实性 |
| X02 | 汇总 | Blocker | 参数值/单位/类型/组映射一致；控制、状态、RNG关联及频率一致 | §5，按算法类型扩展 |
| L01 | 汇总 | Blocker | 每个模块落在哪些既有/新增节点，为什么，谁推进坐标与速度 | 文末循环兼容性 |
| L02 | 汇总 | Blocker | SHAKE/RATTLE或所选约束拓扑、冻结对象、参数/能量/随机项影响；无约束需说明 | 同上 |
| L03 | 汇总 | Blocker | 快/慢力划分及更新频率，Δt/子步与约束一致；是否真有MTS须有依据 | 同上 |
| L04 | 汇总 | Blocker | 完整维里/应力符号及分解、动能非对角项、生产者与刷新时间 | 同上 |
| L05 | 汇总 | Blocker | NVT/NPT、温压/形变、COM/PBC组合假设；更改状态后依赖闭合 | 同上及BD需求 |
| V01 | 汇总 | Blocker | 当前实现逐模块与全组合的必需执行/独立/参考检查有证据；统计和收敛性质适用且达标 | 项目验收要求，扩展 |
| V02 | 汇总 | Blocker | 性能若要求：同物理目标同达标精度的可复现实测；未要求可有理由n/a | 用户验收要求，扩展 |

Force-field 额外核对真实选用族的能项、阶数、交叉项、非键形式及其来源（原清单 §6 的 PCFF 是示例，不能用作所有力场真值）。对 integrator/coupling，“无新增能项”须指出所依赖的力场、测试势、力/维里与传播子；不能用空能项数组绕过 X01。

V01 的证据必须链接逐模块和完整支持组合的需求—证据矩阵，并逐行审读；单一V01勾选不能覆盖漏测模块。当前结构校验器不枚举任务特定模块/组合，也不核实日志结论，必须由独立审查核对实际矩阵。

## JSON 字段约定

顶层包含 `schema_version`、`profile`、`requirement`、`deliverables`、`summary`。

- 三个 deliverable 的 `deliverable` 固定为 `algorithm` / `preprocessing` / `matlab`；均有 `requirement`、`overall_verdict`、`summary`、`checks`、`blocker_count`、`warning_count`。
- 汇总 `summary` 也有这些结果/计数字段，并有 `checks`（X/L/V项）和 `cross_consistency`。后者保留原 schema 的 `energy_term_inventory_consistent` 并增加 `algorithm_inventory_consistent`、`parameters_units_consistent`；取值 true/false/null，null 表示尚未检查。能项字段对积分器检查实际依赖势及“无新增势”的一致声明，不能静默填 true。
- 每条 check 有 `id`、`item`、`category`、`severity`、`status`、`evidence`、`fix`；n/a 另有 `reason`。`evidence` 是 `[{"path":"…","locator":"章节/行号/测试ID","sha256":"可选"}]`，path 为项目根相对路径，仅引用项目内实际证据。
- 计数按未解决项计算：fail/pending/blocked/stale；允许n/a的项有理由则不计阻塞。各交付物计自身检查，summary计自身与三份交付物未解决项之和。Blocker未解决 → verdict FAIL；仅Warning未解决 → WARN；全适用项通过 → PASS。Info 不改变 verdict。能项/算法不一致或尚未查明须使X01未解决，参数/单位不一致须使X02未解决。

原始清单的结构化例子未覆盖 blocked/stale；本项目扩展这些状态以避免把缺证算通过。自检结论是有证据的审查记录，不能用 schema/regex 的成功输出替代科学判断。

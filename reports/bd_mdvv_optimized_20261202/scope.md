# 修订范围与来源

2026-12-02；状态：本轮明确参考范围的修订与验证已交付。用户已授权基于独立欠阻尼版本优化并生成新目录；旧目录`../bd_mdvv_underdamped_20261201/`完整只读，573文件的初始SHA256/大小见`evidence/baseline-freeze.json`。不复制其完成状态；复用代码及独立参考输入时重新绑定、运行或重新分析。

本轮是跨模块修订，使用brainstorming校准设计、writing-plans记录顺序，再在本会话逐项执行。用户已明确同意上轮提出的修订路线及自主推进，description.md也授权常规研究/设计选择；不重复增加审批。非Git工作区，以独立目录隔离，不虚构worktree/commit。没有调用子代理。

| 来源原文位置 | 身份 | 要求与影响 |
|---|---|---|
| 用户本轮指令 | confirmed | 旧目录不动，完整重读历史原文，按COM测度→候选成本→关键验证→工程优化顺序形成新版本 |
| error.md:2,5–6；确认上下文 | confirmed | 欠阻尼Langevin，物理q/v，md-vv传播、控温位OU；不重新选择过阻尼EM |
| error.md:7–8,11–12 | confirmed义务、具体组合open | 约束/COM/压力联合闭合；控压以原流程为起点，必要替换必须说明 |
| suggestion.md:7 | 专家认可方向 | 不是具体完整算法证明 |
| suggestion.md:17–18 | 提问而非专家回答 | gamma、投影成本、SCR组合均须独立核实 |
| suggestion.md:21–25,49–50 | 专家意见 | 少改≠不能改；完整流程/计算细节；允许删、拆、重排，正确性优先 |
| suggestion.md:26–42；v2report.md:377–413 | 引用流程/历史设计 | 不代表GJF/SCR方程及每个节点获专家认证 |
| v2report.md:105–113,283–341 | 历史候选/公式 | 不继承排除边界OU的理由、压力公式或PASS |
| v3report.md:27–34,99–125,174–205 | 历史投影OU设计 | gamma和投影条件需验证；不得复用“唯一改动”或流程不可变的结论 |
| description.md §四–五 | confirmed | 实际MATLAB/Octave、逐模块及组合、匹配LAMMPS、性能、三份一致交付 |
| 正交盒、等温、标量gamma、分子组=约束连通分量 | inferred明确范围 | 不扩展化学拓扑、长程、各向异性、真MTS、硬件、并行和生产API |
| NPT配置测度 | 本轮设计选择 | 必须显式选择full或translation_quotient；动量COM与测度分离，主验证采用full；保留旧quotient模式 |

四份learning原文均已直接完整重读（包括本轮上下文恢复后再次全文读取）；输入hash见`evidence/input-hashes.json`。未找到生产引擎/API；交付reference modules和adapter合同，不声称生产接入。MathWorks未执行时单独披露。

当前AGENTS/skills已由用户另行更新为四原文入口；旧版本提到的learning/expert-lessons.md已不存在。已实际尝试读取并记录缺失，不依赖该摘要、不恢复删除文件；四份现有原文及确认上下文均完整核对，因此不由缺失旧摘要冻结新的物理选择。

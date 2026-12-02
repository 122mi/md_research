# Brownian Dynamics 适配 md-vv：完整任务提示

进入项目后启动 Codex：

```bash
cd /data/users/lmj/md_research
source env.sh
codex
```

将下面的任务提示提交给 Codex。

## 可复制的任务提示

```text
请按照本项目 AGENTS.md 和 agent_harness/WORKFLOW.md，完整研究并实现：

Brownian Dynamics 在适配 md-vv 积分器下的 MD 计算流程，包含控压、约束、
消除平动、周期性边界条件、随机项、力和应力刷新，以及模块间状态同步。

任务目录使用 reports/bd_mdvv_full_flow/。

必须执行完整流程：

1. 阅读项目上下文：
   - AGENTS.md
   - md算法计算流程.md
   - learning/v2+v3/v2+v3suggestion.md
   - learning/v2+v3/v2report.md
   - learning/v2+v3/v3report.md
   - learning/error.md
   - 相关 memory/ 和当前任务已有产物
   - knowledge/ 中的相关资料
   - 实际目标软件源码、构建方式、接口和现有测试（如果存在）
   上述四份 learning 原文必须直接完整读取，作为专家反馈与历史报告入口，
   无需另行生成经验总结，摘要和记忆不能替代原文。区分专家实际回复、提问
   转述与报告自述；历史推荐、代码和 PASS 声明不能直接视为当前实现事实。
   核对源文件、测试和证据是否真实存在且可重现。

2. 进行公开文献和本地知识库检索，记录来源、页码、方程、适用条件和关键结论。
   按项目 skill 路由使用知识库和 freesearch MCP；获取原文核验，不仅引用摘要。
   明确 overdamped BD 与保留速度的 inertial Langevin 模型的区别，
   先继承 agent_harness/BD_MD_VV_CONTEXT.md 中本任务已确认的欠阻尼Langevin、物理q/v及md-vv传播要求；不能以Brownian标签重置它们。OU是认可的工程方向，具体完整算法仍须核验，不继承历史PASS。
   不因已有报告而预设结论，无法从上下文消解的物理目标歧义才请求澄清。

3. 将需求转换为 requirements.md 和可测量的验收标准。
   显式列出单位、状态变量、支持组合、不支持组合、推断和未解决问题。

4. 将 md算法计算流程.md 视为候选模块目录，不默认使用全部模块。
   对每个候选模块标记 required、supporting dependency、optional、modified、
   replaced 或 excluded，说明原因，并闭合所选模块的数据和控制依赖。

5. 对研究文档中出现的 ABAB、OBAB、GJF、BAOAB、SCR 等候选流程或方法，
   先核对具体名称和含义，再进行实际模块编排分析：
   - 哪些节点修改、新增、删除或重排；
   - 对接口、状态、力、应力、邻居表、约束、PBC、COM、随机数和控压的影响；
   - 实现复杂度、运行成本和验证复杂度；
   - 科学性质、适用条件和排除理由。
   区分积分器候选与控压候选，比较可组合的完整方案，不只比较名称。
   只有数学算子已定义时才使用算子分裂论证，不凭标签推断数值阶或可逆性。
   候选冻结前给出实际循环映射和改动向量，再选推荐方案。
   少改是在科学可行方案中的优化；必要新增、删减、拆分和重排均允许，不能
   为适配旧流程引入错误算法。精确OU或自由粒子性质不能代替完整组合验证，
   非对称/一次额外投影不能自动作为排除依据。
   若选择更复杂的方案，给出与验收目标相关的证据、调用成本和理由。

6. 设计最终选定的 MD 流程，输出：
   - design.md
   - module-selection.md
   - module-flow.md
   - preprocessing.md（独立前预处理规格：参数/来源、类型及组、控制与文件格式、
     单位/算法映射/物理定标/所需平台缩放，真实输入与错误检查）
   - 每个模块的接口、输入输出、状态修改、前置条件和依赖；
   - 初始化、完整时间步顺序、循环边界和刷新时机；
   - 约束、控压、COM 消除、PBC 与随机更新的相互作用；
   - 异常行为和不兼容组合。
   完成设计评审，记录决定；核心物理或接口问题未解决前，不冻结相关实现。
   常规实施选择自主推进，仅对影响物理目标或无法推断的关键问题请求澄清。

7. 设计确定后实现每个选定模块的代码。
   若没有生产 MD 软件源码，交付可独立验证的 reference modules 和明确的
   adapter contract，不声称已经嵌入生产软件。
   维护需求→模块→接口→代码→测试→集成证据的追踪链。
   保留无关用户改动。

8. 逐模块验证，再验证组合流程。
   使用 Octave 进行独立解析、统计、收敛和随机性质分析。
   适用时使用 LAMMPS 做模型、方程、单位、系综和边界条件匹配的参考比较。
   验证自由扩散、随机矩和协方差、确定性极限、平衡分布、约束残差、
   COM 策略、PBC/image、控压统计及所选组合的状态一致性。
   根据物理模型选取适用检查，记录不适用项及理由。
   不将 smoke test 当作算法正确性证明，也不把参考软件当作绝对真值。
   环境阻断时记录失败命令和限制，不将未执行检查标记为通过。

9. 生成 verification.md 和 solution-report.md。
   报告必须包括：
   - 需求背景、算法原理（LaTeX公式）、算法实现、算法验证四部分；
   - 最终选中的模块和被排除模块的理由；
   - 完整有序流程及每个模块的代码路径；
   - 每个模块和集成流程的验证结果；
   - 命令、参数、随机种子、样本量、容差、统计不确定性和证据路径；
   - 实际完成状态、适用范围、未完成项和限制；
   - 生产接入所需接口及尚未验证的假设。
   持续将事实和证据写入任务目录；新会话、压缩或交接后重新完整读取第1步
   所列四份 learning 原文，并重读任务产物、源码和测试状态，再继续设计决策。
   按 agent_harness/DELIVERY_CHECKLIST.md 对算法报告/前处理/MATLAB三份交付物
   做一致性和循环兼容性自检，输出 self-check.json。结构自检通过只允许review，
   所有必需科学/数值/参考/性能门槛通过后才是最终验收。
   仅将持久决策、已核验事实和未解决问题写入 memory/。
```

## 预期任务产物

```text
reports/bd_mdvv_full_flow/
├── scope.md
├── literature-review.md
├── requirements.md
├── module-selection.md
├── design.md
├── module-flow.md
├── verification.md
├── preprocessing.md
├── self-check.json
└── solution-report.md
```

实现代码和测试放在符合项目约定的位置，并由任务报告链接；详细日志和数值证据保存在任务目录中。上述清单是预期交付物，不代表已经实现或验证。

## 环境及框架检查命令

```bash
bash tools/apply_codex_config.sh --check
codex mcp list
codex plugin list
bash tools/check_workflow_contract.sh
source env.sh
cat verification/BD_VALIDATION_PLAN.md
```

这些命令检查配置、框架契约和工具链可用性；实际 BD 正确性必须由本次任务的专项测试和科学验证建立。

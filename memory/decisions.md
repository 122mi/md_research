> **清理状态（2026-12-01）：** 本轮错误过阻尼版本已按用户要求删除，旧完成结论无效。确认需求见 learning/error.md 和 agent_harness/BD_MD_VV_CONTEXT.md。

# Project Decisions

## 2026-12-02：移除未使用的 AtomisticSkills 项目技能

- 状态：按用户明确要求执行。
- 独立欠阻尼任务 scope.md:30 记录该工具能力与积分器任务无直接关联，未启动服务；用户据此要求删除此 skill。
- 已删除项目入口技能及发现链接，清理 AGENTS、WORKFLOW、技能索引及项目/Harness 说明中的技能路由；当前为 7 个 MD 技能和 4 个工具技能。
- 本次仅移除项目技能，独立上游工具库、环境、MCP 配置及历史任务证据保留。

## 2026-12-02：专家反馈入口改为四份原文

- 状态：用户明确要求，作为当前入口；取代下述历史经验总结入口和单独只读 error.md 的恢复规则。
- 直接完整读取 learning/v2+v3/v2+v3suggestion.md、learning/v2+v3/v2report.md、learning/v2+v3/v3report.md、learning/error.md，再进行研究问题界定、需求解释、选型与设计决策；新会话或上下文恢复后重读。
- 不再要求已删除的 v1 材料或独立经验总结，也无需重新生成总结；摘要、记忆和上下文表不能替代四份原文。区分专家实际回复、提问转述和报告自述，历史推荐/PASS 不作为当前正确性证据。
- 当前规则入口：AGENTS.md、description.md、agent_harness/WORKFLOW.md 及对应研究/需求/算法/流程/恢复技能；不改变已确认的物理目标或既有数值证据。
- 修改范围及验证记录：reports/expert_sources_update_20261202/verification.md。

## 2026-12-01: Reset rejected BD/md-vv task artifacts

- Status: accepted explicit user instruction.
- The user declared the previous generated research documents, process code and final report incorrect and requested their deletion while keeping developed skills and similar reusable infrastructure.
- Removed the task report/evidence tree, MATLAB and Python reference implementations, dedicated tests and verification drivers, generated logs/caches, and identified temporary task builds/scripts.
- Removed scientific design, verification and performance claims from project memory. They must not be reused as established facts or completion evidence.
- Retained skills/, agent_harness/, reports/templates/, tools/, environment/configuration, generic smoke sources and original input/knowledge documents. Retaining these files does not certify their scientific contents; the user intends to revise them next.
- Prior workflow preferences remain encoded in the retained skills. Later explicit user instructions take precedence. No prior integrator, constraint, ensemble or coupling choice is carried forward as an accepted scientific baseline.

## 2026-12-01: Expert learning and workflow correction

- Status: implemented and checked for workflow scope, under the user's explicit instruction to learn expert experience first and revise the development/design process before todo work.
- Historical evidence: the then-generated experience summary (subsequently deleted by the user) and reports/expert_workflow_revision/{scope-and-plan,verification,solution-report}.md. Original learning inputs remained unchanged at that time; v3 report was empty then. This historical entry does not prescribe current reading; see the 2026-12-02 decision above.
- Physical objective is independent of API convenience. Minimal change is optimized among scientifically valid schemes, allowing necessary insertion/removal/splitting/reordering. No OU/GJF/overdamped/barostat choice was approved as a new scientific baseline.
- Before candidate freeze, give concrete loop mappings and engineering change/call/state inventories. Full delivery has algorithm report, standalone preprocessing specification and actual MATLAB modules/tests, with current direct execution and appropriate independent/reference evidence.
- Delivery record validation checks structure/coverage/provenance paths, not scientific validity. Current implementation tests and independent scenario review are recorded; their success does not prove a future BD algorithm.
- Todo investigation began only after the prerequisite completion snapshot in reports/expert_workflow_revision/evidence/prerequisite-gate.json. Retrieval/OCR/calibration findings are in todo-assessment.md; no vector/OCR system was deployed or MD implementation restored.

## 2026-12-01: User-supplied v3 follow-up and input readiness

- Status: verified document receipt/read; workflow clarification implemented, no new scientific acceptance.
- The user supplied the previously empty v3 report; all 309 lines were read. Earlier empty-file snapshots are retained as historical evidence. New hash/path audit and conclusions: reports/expert_workflow_revision/{v3-followup-and-input-readiness.md,evidence/v3-followup-audit.json}.
- Its explicit inertial reinterpretation of BD, candidate-specific projected-OU interface assumptions, absent paired LAMMPS results and acknowledged long-time/production gaps do not approve a current design.
- Added reports/templates/task-input.md and routed it from requirements/workflow/usage: reuse existing loop, minimal-change definition, expert feedback and delivery defaults; agents derive scientific algorithms/tests, while actual user objectives and unavailable production specifications are identified separately. Existing basic inputs permit research startup, not a blanket claim of production readiness.

## 2026-12-01：用户纠正模型需求，撤回本轮验收

- 状态：用户明确确认，生效；本轮错误过阻尼任务的完成/适用性结论已否决。
- learning/error.md:2、5–8已说明欠阻尼Langevin与物理q/v；Agent仍用通用Brownian术语解释覆盖具体工程认可方向，属于需求继承失败。删除旧产物不撤销已确认要求。
- 当前目标是md-vv继续传播q/v，以控温位OU和沿用既有控压为工程起点；具体完整算法未冻结，任何旧PASS不可直接继承。18步是目录，允许必要增删拆排。
- 本轮错误源码/数据现已删除，不再作为追溯材料保留。确认来源入口为 learning/error.md、agent_harness/BD_MD_VV_CONTEXT.md；新任务状态须从其独立任务目录核实。

## 2026-12-01：再次删除错误版本，保留开发流程

- 状态：按用户明确指令执行。
- 已删除 reports/bd_mdvv_full_flow/、reference/bd_mdvv/、tests/bd_mdvv_matlab/、verification/bd_mdvv_matlab/，包含错误研究文档、最终报告、源码、测试、日志、证据及旧归档；不保留副本。
- 保留 skills、Harness、模板、工具环境、原始 learning/knowledge、description.md，以及独立新任务 reports/bd_mdvv_underdamped_20261201/。本次清理不认证或变更新任务的科学状态。
- 当前任务要求在需求解释、候选选型及上下文恢复后直接完整读取 learning/error.md；经验凝练和 memory 不能替代原文。删除错误产物不撤销已确认的欠阻尼物理 q/v 目标。

## 2026-12-01: Independent underdamped reference delivery

- Status: verified within the task's declared finite-statistical/reference scope, not a universal production baseline.
- Evidence: reports/bd_mdvv_underdamped_20261201/{solution-report,verification,final-evidence-review,cross-consistency}.md and current source/manifest state. Physical q/v and md-vv conservative propagation retained, thermostat-site projectedOU; explicit molecularSCR replacement and COMquotient disclosed.
- Actual12MATLAB modules executed under Octave;21modulechecks+numericboundary,6independentstatistics+Gramreanalysis,8ideal+4NPTrefinements,8interacting uniform600k comparisons and serial equal-accuracybenchmark pass. Independent reviewer recomputed raw traces and107hash bindings.
- NativeLAMMPS finiteDOF/COM measure and constrainedNPT output layers can differ from the intended quotient/strictconstraint target; component/mapped-state, continuous/ensemble and independentMC evidence must remain distinct. MC used native energy only and exact conditionalV>8 target; finite admitted-domain comparison does not prove global boundary equivalence or unboundedLJequilibrium.
- No production/API source was found; no MathWorks/hardware/parallel integration is claimed. Future changes must recheck applicable requirements, source hashes and affected full-flow evidence.

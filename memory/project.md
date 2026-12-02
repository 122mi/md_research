> **清理状态（2026-12-01）：** 用户要求删除本轮错误过阻尼版本，其报告、代码、测试、验证脚本和证据已删除；旧完成结论无效。确认需求见 learning/error.md 和 agent_harness/BD_MD_VV_CONTEXT.md。

# Project Facts

Last reviewed: 2026-12-02.

- Scope: MD algorithm research and local numerical validation. Project instructions are in AGENTS.md; reusable workflow and skills are in agent_harness/ and skills/.
- Skills have one canonical source under skills/; .agents/skills/ provides discovery symlinks. Report templates are under reports/templates/.
- 2026-12-02: Removed the unused AtomisticSkills project entry skill and discovery link at the user's request, and cleared its active instruction/workflow/catalog routes. Current project catalog: seven MD skills plus four tool skills. The separate upstream toolkit, installed environments and MCP configuration were retained.
- md算法计算流程.md is a candidate module catalog, not a mandatory integration sequence. Select modules from the current requirements and close their dependencies.
- Original research inputs and local knowledge sources remain available; knowledge/references/common/ and knowledge/references/MD_research/ contain relevant references. Inputs are not implementation or verification evidence.
- env.sh configures the installed Octave and LAMMPS toolchain. verification/ retains the generic validation plan and toolchain smoke scripts; those scripts alone do not validate an algorithm.
- 2026-12-01: The user invalidated the prior BD/md-vv research, implementation and final delivery. Its generated reports, source, dedicated tests, verification scripts and numerical evidence have been deleted. No previous design, PASS claim or performance conclusion is an accepted current result.
- Reusable skills, workflow, templates, configuration, tools, installed environments and original inputs were retained. The user subsequently authorized expert-learning and workflow revision, completed under reports/expert_workflow_revision/; this does not authorize restoring the discarded scientific implementation.
- Expert-feedback/historical-report entry (2026-12-02 user instruction): directly read all four originals in full: learning/v2+v3/v2+v3suggestion.md, learning/v2+v3/v2report.md, learning/v2+v3/v3report.md, and learning/error.md. No separate experience summary is required. Historical model recommendations/PASS and missing supporting files are not accepted current evidence.
- Full algorithm tasks use the revised workflow and agent_harness/DELIVERY_CHECKLIST.md: algorithm report, standalone preprocessing specification and actual MATLAB modules/tests. Structural review readiness is separate from scientific/final acceptance.
- Current-session retrieval audit found 61 corpus files including 50 PDFs; no local BGE/FAISS index was found in the inspected project scope. PDF document reading via freesearch exec/doc.read worked on two sampled files, with mathematical extraction defects. See reports/expert_workflow_revision/todo-assessment.md for exact scope and raw evidence; tool availability must be rechecked in future sessions.
- 2026-12-01: Installed the user-selected tanis90/pdf-converter-mineru skill at skills/tools/pdf-converter/ (upstream name pdf-converter), with discovery symlink and project-local mineru-open-api 0.5.9 available via env.sh. Two cloud flash extractions succeeded, including the 8-page local Brownian PDF. Some LaTeX is recovered, but a random-force formula is corrupted and images are placeholders. Precision extraction is not authenticated/verified. See reports/pdf_mineru_setup/solution-report.md and evidence/; installation does not establish formula fidelity or a search index.

- 新任务启动恢复规则：直接完整读取上述四份 learning 原文，再进行需求解释与选型；新会话、压缩或交接后，在继续受影响设计决策前重新完整读取。摘要、memory 和上下文表不能替代原文，无需另行生成经验总结。恢复时还须重读当前独立任务的产物、源码和数值状态。
- 本轮错误版本已按用户要求再次删除，不保留其归档或数值证据。开发 skills、Harness、原始 learning/knowledge、description.md 和独立欠阻尼任务目录保留；不得恢复错误实现或继承其 PASS。

- 2026-12-01: The independent replacement task `reports/bd_mdvv_underdamped_20261201/` completed its explicitly scoped MATLAB/Octave reference delivery. Its solution-report/preprocessing v1.0, actual12modules, current verification and final-evidence-review are the source of truth; this does not reinstate discarded artifacts or establish production integration/MathWorks execution.

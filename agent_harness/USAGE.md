# MD Research Agent 使用教程

先进入项目目录，并确认 Codex 配置、MCP 和技能发现状态：

```bash
cd /data/users/lmj/md_research
bash tools/apply_codex_config.sh --check
```

常用命令：

| 命令 | 含义 |
|---|---|
| `codex` | 在当前项目启动 Codex；新会话读取 `AGENTS.md` 并发现 `.agents/skills/` 下技能。 |
| `codex mcp list` | 查看 freesearch、websearch、AtomisticSkills 等 MCP 是否已注册并启用。 |
| `codex plugin list` | 查看 Superpowers 插件及其技能是否启用。 |
| `bash tools/apply_codex_config.sh --check` | 只读检查技能软链接、MCP、插件、反向代理和本地 PDF 根目录配置。 |
| `bash tools/apply_codex_config.sh --dry-run` | 预览项目 Codex 配置与用户级配置之间的差异，不写文件。 |
| `bash tools/apply_codex_config.sh` | 备份并安装项目 Codex 配置到 `~/.codex/config.toml`，尝试重启 app-server；在有权限的用户终端执行，之后重开 Codex。 |
| `bash tools/search_knowledge.sh 'Brownian|Langevin|随机' knowledge/references/MD_research` | 在指定知识库目录检索关键词；PDF shell 检索需要 Poppler。 |
| `bash tools/install_pdf_tools.sh` | 尝试把 Poppler 安装到项目独立环境；需要可访问 Conda 源的网络。 |
| `source env.sh` | 加载项目 Octave、LAMMPS 和可选 PDF 工具环境。 |
| `bash verification/run_smoke_tests.sh` | 运行 Octave 与 LAMMPS 工具链冒烟测试；不等价于 MD/BD 算法正确性验证。 |
| `tools/AtomisticSkills/venv/run --doctor` | 检查 AtomisticSkills MCP 环境；仅在相关原子模拟/MLIP 工作需要时使用。 |

## 在 Codex 中提出研究任务

新建科学功能任务时，可以这样描述：

> 按 `agent_harness/WORKFLOW.md` 研究并实现 Brownian Dynamics 需求。根据物理需求从 `md算法计算流程.md` 选择模块，不要默认全选。先直接完整读取 `learning/v2+v3/v2+v3suggestion.md`、`learning/v2+v3/v2report.md`、`learning/v2+v3/v3report.md` 和 `learning/error.md`，再完成文献和本地知识检索、需求/验收标准、模块矩阵与有序流程设计；区分物理目标与接口便利。在科学可行方案中按具体节点/接口/调用成本少改，必要时允许拆分或重排。关键物理问题解决后实现MATLAB模块，由Octave直接执行并做匹配LAMMPS验证。交付算法报告、独立前处理规格和真实源码，按交付清单完成三向一致性及循环兼容性自检。

请求中可显式指定 `$bd-research`、`$knowledge-research`、`$web-research`、`$bd-requirements`、`$bd-algorithm`、`$md-workflow`、`$bd-implementation`、`$md-validation` 和 `$bd-report`。完整任务由 `AGENTS.md` 与 `agent_harness/WORKFLOW.md` 路由，不需要每轮手工点名所有 skills。

网页搜索通过 `freesearch` MCP；当前自定义 `deeplearn` provider 不支持原生 `codex --search`，不要用该参数代替项目 MCP。若 freesearch 故障，按 `web-research` skill 回退到 `websearch` MCP，并核验来源页面。

## PDF 知识库

项目配置模板将 `SEARCH_MCP_DOCUMENT_ROOT` 限定为 `knowledge/references/`，供 freesearch MCP 的 `exec` → `doc.read` 读取本地 PDF/DOCX。配置修改后运行 `bash tools/apply_codex_config.sh` 并重启 Codex，MCP server 才会获得该变量。未安装 `pdftotext` 时 MCP 是文本型 PDF 的主要读取路径；扫描件仍需要 OCR，当前没有配置 OCR。

## 原始专家反馈和交付校验

- 专家反馈与历史报告入口仅为上述四份 learning 原文，须直接完整读取，无需另行生成经验总结；新会话或上下文恢复后、继续设计决策前重读。摘要和记忆不能替代原文，过往推荐或 PASS 不能当作当前正确性证据。
- 流程：`WORKFLOW.md`；结构校验规则：`DELIVERY_CHECKLIST.md`；模板：`reports/templates/`。
- 完整算法任务交付 `solution-report.md`、`preprocessing.md`、实际 MATLAB `.m` 和测试；此外保留需求、文献、模块映射及数值证据。
- `python3 tools/check_delivery_self_check.py reports/<task>/self-check.json` 检查自检记录，退出0表示记录结构允许review；退出1为记录本身错误，退出2为记录有效但有未解决Blocker。它不判科学正确性，不能替代Octave/LAMMPS。
- `python3 -m unittest discover -s verification/harness -v` 测试上述校验器，属于流程工具测试，不是BD算法验证。
- `learning/todo.md` 按当前任务范围和适用前置条件开展；不再以生成经验总结为前置步骤。`reports/expert_workflow_revision/` 保留历史流程修订记录，当前入口以本页及 `WORKFLOW.md` 为准。

## 新需求需要的输入

使用 [需求输入单](../reports/templates/task-input.md)。循环、最小改动定义、工程师反馈和默认交付要求已在项目中，无需重复提交。用户主要补充实际用途、目标交付层级、额外不可变边界，以及已有代码/输入/基线的路径。Agent先从资料和源码发现事实，负责模型推荐、方程、选型、模块与测试设计；仅在关键目标无法推断时澄清。当前BD示例准备情况见 [v3补读和输入核对](../reports/expert_workflow_revision/v3-followup-and-input-readiness.md)。

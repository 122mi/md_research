# md_research — BD/md-vv 研究开发 Harness 与优化版交付

本仓库包含两部分内容：

1. **技术开发 Harness**：用于驱动「文献检索 → 需求 → 算法设计 → 模块流程 → 实现 → 验证 → 报告」的 Agent 工作流、技能、配置与校验工具。
2. **最终优化版产物**：欠阻尼 Langevin（Brownian Dynamics）适配 `md-vv` 的完整研究交付，位于
   [`reports/bd_mdvv_optimized_20261202/`](reports/bd_mdvv_optimized_20261202/)。

> 本仓库是经过筛选的发布副本，不包含环境二进制、第三方上游仓库、本地知识库、历史会话记忆、旧版报告与缓存。

## 最终产物入口

| 内容 | 路径 |
|---|---|
| 算法交付报告（需求背景 / 算法原理 / 实现 / 验证） | [`reports/bd_mdvv_optimized_20261202/solution-report.md`](reports/bd_mdvv_optimized_20261202/solution-report.md) |
| 独立前处理规格 | [`reports/bd_mdvv_optimized_20261202/preprocessing.md`](reports/bd_mdvv_optimized_20261202/preprocessing.md) |
| MATLAB 参考模块（16 个 `.m`） | [`reports/bd_mdvv_optimized_20261202/matlab/`](reports/bd_mdvv_optimized_20261202/matlab/) |
| 测试与验证脚本 | [`reports/bd_mdvv_optimized_20261202/tests/`](reports/bd_mdvv_optimized_20261202/tests/) |
| 数值 / LAMMPS / 性能证据 | [`reports/bd_mdvv_optimized_20261202/evidence/`](reports/bd_mdvv_optimized_20261202/evidence/) |
| 验证说明与结果表 | [`verification.md`](reports/bd_mdvv_optimized_20261202/verification.md)、[`results-tables.md`](reports/bd_mdvv_optimized_20261202/results-tables.md) |
| 自检记录 | [`self-check.json`](reports/bd_mdvv_optimized_20261202/self-check.json) |

该版本在声明的参考范围内完成实现与数值验证；生产引擎接入、MathWorks MATLAB 执行、全局压力边界等限制在报告中明确保留。详见 `solution-report.md` 与 `verification.md`。

## Harness 结构

```
AGENTS.md                     # Agent 自动发现的顶层指令与任务路由
agent_harness/                # 工作流、检查清单、任务上下文、Codex 配置模板
  WORKFLOW.md                 # 分阶段研究开发流程与门禁
  DELIVERY_CHECKLIST.md       # 三向一致性与循环兼容性检查
  codex-config.toml           # 项目级 Codex 配置副本（不含 API key）
skills/                       # 技能唯一来源
  md/                         # 7 个 MD 研究流程技能
  tools/                      # knowledge-research / web-research / pdf-converter / memory-management
.agents/skills/               # Codex 扁平发现视图（指向 skills/ 的软链接）
memory/                       # 项目级持久事实、决策与开放问题
knowledge/                    # 本地知识库清单（语料未随仓库上传）
tools/                        # harness 辅助脚本（不含第三方 AtomisticSkills 仓库）
verification/                 # 验证计划 + 交付自检工具测试
reports/templates/            # 任务输入与交付报告模板
reports/bd_mdvv_optimized_20261202/   # 最终优化版交付
```

### 快速开始

先阅读 [`AGENTS.md`](AGENTS.md) 与 [`agent_harness/WORKFLOW.md`](agent_harness/WORKFLOW.md)。

```bash
# 检查项目 Codex 配置与技能发现
bash tools/apply_codex_config.sh --check

# 运行交付自检结构校验（不判科学正确性）
python3 tools/check_delivery_self_check.py reports/bd_mdvv_optimized_20261202/self-check.json

# 运行 harness 自身测试
python3 -m unittest discover -s verification/harness -v
```

### 运行最终产物的验证

环境要求：GNU Octave（直接执行 MATLAB `.m`）、LAMMPS（对照参考）、Python 3。仓库不附带这些二进制，原项目通过 `env.sh` 加载 Octave/LAMMPS；请按本机实际安装路径调整。

```bash
# 模块 / 数值 / 修订测试（在最终产物目录内）
cd reports/bd_mdvv_optimized_20261202
octave-cli --quiet --eval "addpath('matlab');addpath('tests');test_revision();test_modules();test_numeric_boundary();"
```

## 不包含的内容

| 内容 | 原因 |
|---|---|
| `env/`（Octave、LAMMPS、Miniforge） | 约 19 GB 二进制环境 |
| `tools/AtomisticSkills/` | 约 22 GB 第三方上游仓库与虚拟环境 |
| `knowledge/` 语料 | 约 114 MB 本地参考文献库；仓库仅保留 [`knowledge/README.md`](knowledge/README.md) 文件清单与恢复说明 |
| `learning/` | 历史专家反馈原文与任务输入；`description.md` 与相关 skills 仍保留路径引用，需另行放入 |
| `verification/` 冒烟脚本 | Octave/LAMMPS 冒烟脚本依赖未上传的 `env/`；仓库保留验证计划与自检工具测试 |
| `reports/` 其它历史版本 | 旧版报告与评审记录（最终版已单独保留） |
| `tools/mineru-open-api/`、`__pycache__/` | 第三方工具与缓存 |

因此，`agent_harness/codex-config.toml` 与部分证据日志中保留了原开发机的绝对路径
（`/data/users/lmj/md_research/...`）；迁移到其他机器时请按需替换。配置中的 API key
始终存放在仓库之外（如 `~/.codex/auth.json`、`~/.config/atomistic_skills.yaml`），本仓库不含密钥。

## 已知边界

- 交付代码是可在 Octave 中独立执行的 **reference modules**，不是生产 MD 引擎补丁；未声明 GROMACS/LAMMPS 生产接入。
- LAMMPS 仅作为对照参考，不是绝对真值；自定义桥接不能替代独立积分器验证。
- 详细适用条件、容差、随机种子与证据来源见 `solution-report.md`、`verification.md` 和 `evidence/`。

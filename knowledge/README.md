# 本地知识库清单（语料未随仓库上传）

原开发环境的 `knowledge/` 包含 **62 个文件，约 113.6 MiB**，用于 `knowledge-research` 技能和 `tools/search_knowledge.sh`。
为避免仓库体积过大并保护内部参考资料，GitHub 发布副本只保留此清单。

## 期望目录结构

```text
knowledge/references/
├── common/       # 通用研发流程与规范文档
├── MD_research/  # MD 算法、力场、控压等研究文档与 LAMMPS 算例
└── ref/          # 外部参考文献（PLUMED、QEq、ReaxFF 等）
```

## 恢复方式

把本地语料按上述结构放回 `knowledge/references/`。`tools/search_knowledge.sh` 默认搜索该目录，`knowledge-research` skill 和 `codex-config.toml` 中的 `SEARCH_MCP_DOCUMENT_ROOT` 也按此路径工作。

## 文件清单

| 相对路径 | 大小 |
|---|---:|
| `SKILL.md` | 0.5 KiB |
| `references/MD_research/10w_vrescale_testcase/10w_vrescale_testcase/md.ctl` | 0.2 KiB |
| `references/MD_research/10w_vrescale_testcase/10w_vrescale_testcase/npt.gro` | 6.7 MiB |
| `references/MD_research/10w_vrescale_testcase/10w_vrescale_testcase/processed.top` | 6.3 MiB |
| `references/MD_research/12-6-4算法调研.pdf` | 692.8 KiB |
| `references/MD_research/2025-2027计划开发的任务简介.pdf` | 1.6 MiB |
| `references/MD_research/Berendsen各向异性控压算法研究.pdf` | 2.7 MiB |
| `references/MD_research/Buckingham potential.pdf` | 485.1 KiB |
| `references/MD_research/Buckingham势能研究文档.pdf` | 735.6 KiB |
| `references/MD_research/CementFF开发文档.pdf` | 1.3 MiB |
| `references/MD_research/CuTa.eam.alloy` | 347.8 KiB |
| `references/MD_research/CuTa.lmp` | 316.8 KiB |
| `references/MD_research/EAM力场算法研究设计文档.pdf` | 3.4 MiB |
| `references/MD_research/GROMOS力场调研.pdf` | 151.5 KiB |
| `references/MD_research/Kremer-Grest模型体系搭建教程.pdf` | 221.0 KiB |
| `references/MD_research/LINCS算法md过程中与gromacs对比数据 - Sheet1.csv` | 1.1 KiB |
| `references/MD_research/LJ-12-6-4非键模型调研.pdf` | 3.8 MiB |
| `references/MD_research/Martini_polymer力场算法研究文档.pdf` | 1.0 MiB |
| `references/MD_research/Muller Plathe热导率计算算法研究.pdf` | 603.7 KiB |
| `references/MD_research/PCFF力场&CVFF力场研究文档.pdf` | 2.3 MiB |
| `references/MD_research/PCFF定标.xlsx` | 56.2 KiB |
| `references/MD_research/Pr各向异性控压算法研究.pdf` | 15.5 MiB |
| `references/MD_research/QEq极化力场算法研究设计文档.pdf` | 2.3 MiB |
| `references/MD_research/ReaxFF_QEq_parallel_aktulga2012.pdf` | 1.0 MiB |
| `references/MD_research/ReaxFF反应力场算法研究设计文档.pdf` | 3.6 MiB |
| `references/MD_research/SETTLE算法研究报告.pdf` | 708.6 KiB |
| `references/MD_research/TaCu.eam.alloy` | 345.0 KiB |
| `references/MD_research/_12-6-4算法设计.pdf` | 360.1 KiB |
| `references/MD_research/clayFF力场.pdf` | 3.2 MiB |
| `references/MD_research/cuta_alloy.data` | 12.4 MiB |
| `references/MD_research/exp-6 potential for fluid.pdf` | 454.0 KiB |
| `references/MD_research/in.force` | 0.9 KiB |
| `references/MD_research/md1.lmp` | 508.0 KiB |
| `references/MD_research/pairs读取方案.pdf` | 261.0 KiB |
| `references/MD_research/v-rescale算法研究报告.pdf` | 727.7 KiB |
| `references/MD_research/vdw计算详解.pdf` | 151.8 KiB |
| `references/MD_research/基于PLUMED中CUSTOM函数的运行逻辑提出的自动微分方案.pdf` | 2.7 MiB |
| `references/MD_research/布朗运动—Langevin&Brownian动力学开发文档 .pdf` | 2.2 MiB |
| `references/MD_research/正交晶系的轴向拉伸_压缩研究.pdf` | 3.5 MiB |
| `references/MD_research/玻璃体系Buckingham力场中ρ的取值调研 .pdf` | 1.2 MiB |
| `references/MD_research/短程相互作用截断修正方式调研.pdf` | 2.1 MiB |
| `references/MD_research/算法研究设计文档-FENE potential.pdf` | 899.6 KiB |
| `references/MD_research/约束算法LINCS的开发.pdf` | 579.7 KiB |
| `references/MD_research/范德华计算相关整理.pdf` | 903.9 KiB |
| `references/MD_research/质心牵引算法开发报告.pdf` | 2.0 MiB |
| `references/MD_research/静电计算方法调研.pdf` | 575.9 KiB |
| `references/common/算法研发流程各部门职责与输入输出梳理.pdf` | 521.9 KiB |
| `references/ref/Making PLUMED fly--a tutorial on optimizing performance.pdf` | 5.7 MiB |
| `references/ref/PCG_shewchuk1994.pdf` | 503.5 KiB |
| `references/ref/QEq_shielded_louwen1998.pdf` | 154.6 KiB |
| `references/ref/Qeq_MatrixInversionMethod_nakano1997.pdf` | 729.7 KiB |
| `references/ref/Qeq_rappe1991.pdf` | 1.5 MiB |
| `references/ref/ReaxFF_QEq_parallel_aktulga2012.pdf` | 1.0 MiB |
| `references/ref/ReaxFF_Qeq_aktulga2015.pdf` | 298.9 KiB |
| `references/ref/SCALE编程介绍.pdf` | 2.2 MiB |
| `references/ref/ch10.pdf` | 1.8 MiB |
| `references/ref/ch11.pdf` | 573.7 KiB |
| `references/ref/ch12.pdf` | 2.5 MiB |
| `references/ref/ch6.pdf` | 577.9 KiB |
| `references/ref/ch7.pdf` | 878.9 KiB |
| `references/ref/ch8.pdf` | 1.5 MiB |
| `references/ref/ch9.pdf` | 2.8 MiB |

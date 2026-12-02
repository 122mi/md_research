# 欠阻尼md-vv修订 Implementation Plan

> For agentic workers: 按superpowers:executing-plans在本会话顺序执行；用户已授权，不额外发起代理或审批。新目录是隔离单元；非Git仓库，不执行commit。

**Goal:** 在保留旧目录的前提下完成测度分离、成本公平比较、关键联合验证和局部性能优化，交付新报告/前处理/.m。

**Architecture:** 保留原物理传播；把COM/测度策略从开关中解耦，抽出共享VV/P核心，并提供输出边界明确的合并OU批量接口。当前源码及参考证据逐项绑定。

**Tech Stack:** MATLAB-compatible .m / GNU Octave；Python编排和独立MC；LAMMPS能量/原生轨迹；freesearch原始资料。

**Spec:** design.md、requirements.md；范围/来源scope.md。

## Global constraints

- 旧目录573文件不变；所有新结果在本目录。
- 欠阻尼物理q/v，md-vv传播；不以历史PASS验收。
- 分子测度和当前源码/参数明确；失败不得重采、裁剪或改容差。
- 新改动先RED再GREEN，统计计划先冻结。

## 执行任务

- [x] T0 完整重读四原文和实际源码；保存旧目录与输入hash，完成scope/需求/候选/设计。
- [x] T1 `tests/test_revision.m`先验证pressure_measure必填、full+com nu=G、显式quotient nu=G−1、recenter独立；跑旧代码观察失败。再改`bd_init.m`；迁移本目录模块测试明确旧目标；重跑。
- [x] T2 `test_revision`增加merged批量接口的确定性等价、物理输出/restart/力调用数与耦合高斯半群；跑RED。抽出`bd_propagate.m`，增加`bd_advance.m`，再跑GREEN。
- [x] T3 先测压力风险analytic边界概率、旧新共享约束传播和外部refresh视图一致；再实现`bd_pressure_risk.m`及稀疏求解、去重复wrap，跑全部模块测试。
- [x] T4 `tests/test_revision_statistics.m`实际执行集合自由/谐振及理想测度区分；`run_ensemble.m`按R06/R07保存轨迹/当前源码hash/checkpoint；先运行小规模诊断，再冻结当前源码并运行完整预算。
- [x] T5 新独立MC及LAMMPS组件/原生对照；分析三seed、多步长、40/20块SE及近似95%偏差上界；不足按预设统一延长。日志与失败保留。
- [x] T6 在精度条件匹配的fixture做boundary/twohalf/merged八组合5次轮换计时、记录OU/力次数和输出频率；不预设必须提速。
- [x] T7 写完整module-flow、preprocessing、solution-report、verification、revision-notes、自检与清单；审核来源/公式/代码/参数/输出时刻；重新核对旧目录全hash。

最终状态：冻结八组合/三原子精度和补充检查已完成；57个最终源端点重放逐状态一致；D11修正E40性能退化，D12披露h.008最大8.9%记录条件边界风险。最终源、性能、报告与旧573文件完整性审查见verification/self-check及evidence/delivery-audit.json；不声称生产或全局边界问题已解决。

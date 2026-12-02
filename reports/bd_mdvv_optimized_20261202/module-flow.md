# 当前模块依赖与完整事务

版本2.0，2026-12-02；物理模型/单位/输入合同见preprocessing.md；完整目录逐项筛选见module-selection.md。

## 初始化与选择

`bd_init(q,v,H,raw)`检查参数、显式测度、完整约束组及Gram→可选初始recenter→`bd_project`→两RNG→`bd_refresh`。默认所选单步为 `bd_step` 的 boundary；OU只控制速度，VV推进q/v。可选候选只由 `bd_advance` 的 scheme改变OU布局，不改变压力目标。

| 顺序 | 执行模块/源码 | 状态与具体改动 | 依赖/成本 |
|---|---|---|---|
|1|`bd_ou`→`bd_random`→`bd_project`|当前q固定，衰减v、加噪、立即质量切向及COM投影；替换原控温位|单标量γ；一条粒子流；一般约束1次Gram分解，独立二聚体闭式|
|2|`bd_propagate`前kick/drift|保留旧力半kick+整drift，得到trial|缓存Fn必须对应qn/Hn|
|3|`bd_shake`→`bd_geometry`/`bd_rcond`|旧法向Newton；修正q，并将位移修正/h反馈到半步速度|距离约束、质量、tol/maxiter；共享约束稀疏求解|
|4|`bd_refresh`→`bd_force`/`bd_wrap`|新的保守F/U/W/Wmol及wrapped/image一起生成|每普通步一次；LJ用O(N²)排除对，无邻居缓存|
|5|`bd_propagate`后kick→`bd_project`|新力半kick后RATTLE及COM，v成为完整物理速度|当前q法向，不能复用旧q法向|
|6|`bd_pressure`可选|由当前Wmol、ν计算sqrtV漂移和独立噪声；缩盒及完整组中心，不缩内部和v|压力职责移至完整VV之后；失败不返回state|
|7|`bd_refresh`压力后|刷新缩放后的F/U/W/Wmol和周期视图|压力步额外一次新力；不再kick|
|8|`bd_propagate`提交|step+1，有限性检查；调用者接收next|成功完整边界可checkpoint|
|9|`bd_stress`/风险诊断按需|同一完整q/F/v的全动能张量、物理约束Wc；`bd_pressure_risk`无抽样|不计OU/COM冲量为保守维里；诊断不改状态/RNG|

`bd_advance(...,'twohalf')`用首尾半OU围住完整2–8；merged在一批内部合并相邻半OU，返回前尾半OU完成，固定批量分割才逐位重启。上述顺序表只定义最终boundary主流程，不把内部半步误当可输出完整速度。

## 所有权、应力与缓存

- q为未回卷权威坐标；wrapped/image只是视图。相互作用位移做minimum image，约束键使用已解包的内部位移，不逐步切换拓扑image。
- `bd_refresh`唯一更新力缓存并同步周期视图；SHAKE与压力改变q/H后先refresh，再读取力/维里。没有邻居表、快慢力分层或真实嵌套r-RESPA；所有保守力每次一起算，respa名称不构成MTS证据。
- W=sum rij⊗Fij，Wmol是相同周期像上的分子中心体积功；Wc从连续加速度约束含速度曲率项求得；P=(K+W+Wc)/V。Pb=(νkT+trWmol/3)/V使用平均理想项，只供压力生成元。动能非对角项没有删掉。
- 两条正常随机流分别属于粒子OU和压力，状态随完整checkpoint保存；外部调用者rand/randn状态不被改变。condest随机探针也保护调用者流。
- 不支持MTK/NH叠加、温度ramp、Deform、各向异性盒、分组温度/压力、生产长程/并行或硬件缩放。生产adapter须提供完整保守F/U/W/Wmol、拓扑解包、邻居事务和分布式随机映射；当前无相应接入声明。

## 16个实现单元

bd_init、bd_geometry、bd_project、bd_shake、bd_random、bd_ou、bd_force、bd_wrap、bd_refresh、bd_stress、bd_pressure、bd_step，新增bd_propagate、bd_advance、bd_pressure_risk、bd_rcond。源码均在matlab/，测试均在tests/。逐模块证据和独立参考的匹配等级见verification.md。

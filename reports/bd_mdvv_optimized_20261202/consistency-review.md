# 三份交付物独立抽取与一致性审查

版本2.0，2026-12-02，integrator profile。审查先对照用户当前原文和scope来源，再审查三份内部一致；相同错误模型的三份文件不能因此通过。当前共同目标为欠阻尼physical q/v、md-vv保守推进、OU控温；明确约束/COM/PBC/压力重排，未恢复过阻尼EM。

## 从算法报告独立抽取

solution-report“算法原理”包括：欠阻尼SDE；质量投影及全局COM子空间；旧法向SHAKE与位移/h反馈；新法向RATTLE；分子sqrtV Itô SCR；独立ν目标；F/U/W/Wmol/物理约束Wc与全动能张量；free/harmonic/shifted LJ/二聚体orientation。单步表O→kick/drift→SHAKE→refresh→kick/RATTLE/COM→可选SCR→refresh→完整边界。批量只改变OU布局，完整输出v。报告没有将随机热浴写成额外势或保守维里。

报告数值清单：主八组合dt.004/kT1/gamma1/kappa10/P0.1/G8、LJ .3/.5/1；共享三原子m[1,.2,1]两键.4、LJ .1/.3/.6，h.008/.004/.002；pressure_measure明确full，recenter=COM。三seed、warm20、采样240/480和stride.04。

## 从前处理规格独立抽取

preprocessing“输入参数与组映射”包含q/v/H/m/bonds/mol、dt/kT/gamma、com/recenter/pressure/pressure_measure/P0/kappa、tol/maxiter、双seed、potential。参数转换为double、正交盒、拓扑连通分量、约束独立Gram、排除对由bd_init导出；没有多类型LJ混合表。完整分子预先解包，q权威，wrapped/image为视图。

规格区分单位换算L*/M*/E*/t*、gamma/damp控制对应、D/VACF物理定标、kappa=betaT/tauP响应映射、未知硬件缩放。保存state/cfg和两normal RNG；scheme及输出分割相同才逐位复现。初始化/异常/压力cutoff边界均明确，未声称二进制跨平台兼容。

## 从实际MATLAB独立抽取

bd_init实际读取m、bonds、mol、dt、kT、gamma、com、recenter、pressure、P0、kappa、tol、maxiter、particle_seed、pressure_seed、potential，pressure时明确校验measure。派生pressure_nu=nmol−quotient，与com独立。bd_ou用expm1计算噪声方差、bd_project投影。bd_propagate实际顺序是kick/drift→bd_shake→bd_refresh→kick/project→bd_pressure→step；bd_pressure分子中心缩放、不动v，再bd_refresh。bd_advance每次返回补齐half OU，不增加隐藏state phase。

bd_force实际势族free/harmonic/lj及orientation，F/W/Wmol定义与报告一致；直接键排除，1–3未排除。bd_stress K为无1/2完整张量，并加入由JMinvJt约束加速度/速度曲率求得Wc。bd_geometry约束含1/2，因此J对应rij；bd_shake残差约定与之匹配。全力同频，无MTS或生产邻居实现。bd_random和bd_rcond使用cleanup保护调用者流，bd_refresh同时重建周期视图。

## 交叉核对与限制

- 模型与传播子、势族、状态时间层、质量投影、COM自由度、压力测度和力/周期刷新在三份一致。温度T=trK/(f kB)，kT已含kB；不能重复乘kB。q(:)为MATLAB列主序，因此质量扩展repmat(1./m,3,1)与J列布局一致。
- 参数/组/单位/频率一致；数值只表示验证fixture。recenter只初始化，full保留体积权重；明确旧quotient复现需要com/recenter。不存在通过改COM开关无提示切换平衡目标。
- 普通/压力步1/2次新力；批量返回v完整，restart无隐藏OU相位。压力后无新kick；物理P与Pb不同，不能交叉代替。
- 不是通用生产力场、任意拓扑、异质摩擦或真实r-RESPA；GROMACS源码检查仅参照，没有GROMACS执行。MathWorks未运行；MAT7容器不代表跨RNG引擎重启。
- 科学/性能结果须由verification当前文件支撑；本审查不把内部一致性提升为普适正确性。final-source-replay记录最终源对每个联合fixture的直接执行与源分支证明；不改写历史采样源hash。

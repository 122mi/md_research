# 当前源码数值证据与验收台账

2026-12-02；版本2.0。已完成本轮冻结参考范围的实际验证；高风险粗步长和未证明的全局边界性质明确保留。 科学模型、输入和来源见scope/requirements/design；主文solution-report和preprocessing不替代本台账。所有本轮写入位于当前新目录，旧573文件最终SHA256复核在evidence/baseline-integrity.json。

## 环境、命令与可比性

从项目根目录运行：

```bash
source env.sh
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
octave-cli --quiet --eval "addpath('reports/bd_mdvv_optimized_20261202/matlab');addpath('reports/bd_mdvv_optimized_20261202/tests');test_revision();test_modules();test_numeric_boundary();"
```

核心结果：evidence/octave/modules-green.log，正常退出0，7个新增行为+21个继承迁移模块检查及numeric boundary通过。先RED日志在evidence/red，原代码确实不能满足显式测度/批量/风险新行为。Octave正常退出常打印 `ignoring const execution_exception`，保留原文；判断以退出码和断言为准。当前直接执行.m，不是Python模拟MATLAB；MathWorks未运行。版本/硬件见evidence/environment.txt。

原生LAMMPS使用安装29Aug2024。旧原生输出为只读独立参考，当前.m重新计算；其原始输入、日志、dump和restart在 `../bd_mdvv_underdamped_20261201/evidence/lammps/`，最终manifest逐文件绑定实际使用的参考。新独立MC使用env/lammps/bin/python，其独立能量例程经同安装LAMMPS100个随机平移/变盒状态核对；`--check`因MPI UCX/socket沙箱限制曾失败，按权限流程在沙箱外重新执行并成功，不通过修改压力器或删除失败取得通过。

## 逐模块证据矩阵

下表每行对应实际.m单元。LAMMPS列的“间接”明确指可比物理性质，不意味着原生同一实现；内部数值服务没有对应的原生API，不虚构逐函数轨迹一致性。

| 需求→模块/API | 直接Octave/独立不变量 | LAMMPS匹配证据和层级 |
|---|---|---|
|R01/R02→bd_init|输入拒绝、归一化类型、显式full/quotient、recenter独立；test_revision/tests_modules|只读相同结构/质量/单位fixture；无等价原生“初始化函数”逐状态要求|
|R03→bd_geometry|g/J及曲率，跨多盒路径，shared_atom_shake_rattle；大40约束独立Gram|原生RATTLE确定性坐标、NVT构型；几何组件，不认证构型测度|
|R03→bd_project|质量非均一协方差、切向、COM、共享约束及稠密独立解|原生输出v需声明切向层映射；COM原生零动量为性质参考，非相同噪声流|
|R03→bd_shake|旧法向Newton、位移/h速度反馈、共享约束、失败事务|确定性20步q最大差3.11e−15；原生raw v不同，不掩盖|
|R01/R03→bd_random|双normal流、调用者rand/randn保持、restart|原生langevin噪声分布/引擎不同，不做seed轨迹对齐；OU平衡/自由性质另比|
|R01/R05→bd_ou|固定q协方差、投影、跨坐标相关、半群；自由/谐振实际执行|current-linear-free/harmonic与native相同连续目标比较；非同离散核|
|R03/R08→bd_force|F=−∇U差分，原子/分子维里体积导数、相同周期像|native run0 F/U/W直接组件；新MC独立LJ另经LAMMPS100态比较|
|R03→bd_wrap|多盒正负image及精确重构，整数溢出/非有限拒绝|native跨界未回卷q/dump image，周期组件|
|R03→bd_refresh|非恒力全状态同步、力计数、外部周期视图|native run0和确定性新力点；cache内部实现用独立直接重算，不宣称原生缓存相同|
|R03→bd_stress|全6分量、约束速度曲率、力/维里符号|native F/W全张量；物理约束层需映射；Pb与物理P不硬作同一量|
|R02/R06/R07/R10→bd_pressure|相同随机增量区分测度，漂移/噪声矩、盒映射、精度/下限失败；实际理想V矩|NPT与独立条件域MC比较配置V/U，不等同原生SCR动力学；native MTK有限N目标未混用|
|R01/R06/R07→bd_step|当前源码完整八组合、三原子、多h、完整边界restart|NVT原生langevin连续系综，NPT独立MC配置平衡，确定性VV组件分开|
|R01/R04→bd_propagate|实际bd_step/advance共享调用，零gamma一步/多步，force计数|确定性RATTLE/VV q映射与非恒力组件；压力参考同上一行|
|R04→bd_advance|n=0/1/17，整步v、batch分割与checkpoint重放，半群|物理性质沿用三候选free/harmonic和候选完整组合比较；不存在原生等价批量API|
|R10→bd_pressure_risk|解析正态cdf及sigma0/cutoff下限，返回log尾，无随机副作用|该诊断不改变动力学；LAMMPS仅校验cutoff/盒物理定义，不提供同公式采样证明|
|R03→bd_rcond|N161/E160稀疏路径、独立稠密投影、RNG不变，100步g/Jv；N41/E40检查小矩阵路径|纯数值服务用独立线代核对；其物理消费路径另与原生约束性质比|

准确数值见evidence/octave/large-sparse.json、evidence/lammps/current-component-comparison.json及modules-green.log。原始40约束测试g=2.5591e−13，Jv=8.3267e−17，稀疏/稠密投影差1.1102e−16；最终E40小矩阵路径重测，真正大稀疏分支改用N161/E160，g=1.3101e−14、Jv≤1.67e−16、稠密投影差≤1.67e−16。旧新相同输入/噪声100步对照在engineering-old/new.mat，q/v最大差约1.78e−14/1.78e−12（共享约束分解舍入），独立二聚体及无约束逐位相同；full/quotient新语义不拿旧默认混比。

## 解析动力学与原生连续模型

`test_revision_statistics()`：3候选，γh=.0175/.1/.5/1/2，N10000×3独立坐标，h=.025，400步；从独立平稳速度集合开始，有限时离散MSD解析标准误检验<5SE。最大z=2.926。harmonic N20000，k2/m1.5/kT.8/γ.7，h=.1/.05/.025；从独立Lyapunov稳态集合执行100步，完整2×2协方差检验最大z=2.148。结果evidence/octave/revision-statistics.json。初始化平稳分布是为隔离转移矩核对，不冒充任意初值热化测试；完整长链另从零速度热化。

同脚本的压力vectorized段是独立SDE检查，不冒充交付bd_pressure执行。补充 `test_ideal_pressure_actual` 真正调用bd_pressure：G8，com/recenter开，两种测度，dt.01/kappa10/P0.1/kT1，3seed98001–98003，warm2000+sample40000，每10记录，40/20块。full/quotient均值89.125/79.165，目标90/80，近似95%均值偏差上界3.307/3.137，目标相对10%内；围绕解析均值的二阶矩836.17/741.93，目标900/800，上界177.58/158.65，目标25%内。该补充预算独立于R06/R07更严格的联合均值精度，不放宽后者。

`test_native_linear('free'/'harmonic')` 当前源码重新执行N256、dt.005、gamma1、kT1，seed62527。free warm20k/sample200k；实际MSD6305.617、连续目标5994、SE305.880，native6390.26，通过冻结5SE比较。harmonic warm20k/sample400k；当前U/K均值383.8301/384.1996（SE.5898/.4196），native384.6460/384.4161（SE.6037/.4550），各自目标384及均值对照、块长≥20tau全部通过；见linear-harmonic-comparison.json，不继承旧MAT文件。原生噪声为不同分布/离散，比较为连续惯性Langevin性质/平衡。

## 完整联合采样计划与判据

R06八组合：C0/1、COM0/1、NPT0/1，G8，N8原子或N16二聚体l.4；m1，H4.4³，shifted LJ ε.3/σ.5/rc1，约束直接键排除，kT1/gamma1/P0.1/kappa10，**所有NPT均显式full ν=G**，recenter=COM。h.004，warm20/sample240，stride.04，6000记录/seed，共3独立seed=82000+100C+10COM+NPT+1000rep，压力再+10000。实际run_matrix(rep,'combo')、matrix-r{1,2,3}.log；MAT保留samples/cfg/meta/final_state/pre/post source hashes及风险/残差诊断。

R07共享三原子：G4/N12，m[1,.2,1]、两条共享中心键.4，ε.1/σ.3/rc.6，包含非直接约束的1–3 LJ，COM+NPT+PBC，full。h.008/.004/.002，seed86000+1000rep+10level，压力+10000，warm20/sample240→精度不足按预定规则延至480。初始rc1先导失败及采样前改rc.6见pilot-review.md，原始失败保留。

独立MC：各NPT fixture 1seed，warm20000+1M proposals，每10记录100k；对称分子平移、均匀方向内构型、对称logV，接受log比=−ΔU−P0ΔV+(G+1)ΔlogV+Δlog刚性权重。三原子采用sqrt(36−25z²)，直接mass Gram对照误差2.66e−15；无势角z²/z⁴解析.289904/.162000，独立867123个接受样本在1.47SE内。相互作用角必须含exp(−U)，不能直接套无势目标。MC能量独立实现，LAMMPS只执行run0验证组件，不调用本OU/VV/SCR。

主统计：每链40/20块SE取大，3seed聚合SE=max(链内SE合成，跨seedSE)。与独立参考合成SE，R09近似95%偏差上界为|Δ|+2SE；V≤参考8%，U/G≤.02，K≤目标5%，三原子z²/z⁴≤.035。5SE+原离散预算是相容性筛查，不能写成“误差已证明≤1–2%”。同h的所有preset seed统一延长，不挑seed；不改预算。

相关性检查：chain_statistics保留tau_int=.5+Σρ、40/20块相邻相关和SE敏感性。后补audit_sampling的block20≥5tau、|lag1|≤.6、SE比例≤2仅标记强残余相关诊断，不冒充预注册阈值或严格CLT覆盖证明。原始/平方二阶矩另报告5SE+5%参考相容预算和各自相关信息，不将二阶相容称5%误差上界。步长两两差与合成SE报告，有限统计不能可靠拟合阶数时如实写“未分辨趋势”。

## 候选和工程性能

候选三方案同一fixture、h、输出/重启语义，每10步返回完整物理v；merged计数为每1000步1100次OU，对比boundary1000/twohalf2000；力调用全部相同。八组合各1000步、预热100、5次轮换方案及组合顺序，单线程，记录原始时间和范围。等精度条件由各方案当前分析确定，未达标时只报告成本，不宣称等精度胜出。相同方法的内部代数半群不免除完整组合执行。

工程对照独立Octave进程加载旧/新代码，只写新目录，5轮交替old/new；相同目标quotient/recenter+COM下N16二聚体、N41/E40共享链、N128free，每次100步预热+1000步计时。不同规模/热点可能收益不同；保持真实结果，不预设每个路径更快。共享机器调度和串行参考范围须保留。

## 最终验收记录

最终执行入口 `python3 reports/bd_mdvv_optimized_20261202/tests/run_final_checks.py`，在source env.sh、两线程变量=1后运行。evidence/final-execution-status.json记录三个实际子进程：modules-final退出0，final-reanalysis退出0，final-source-replay退出0；driver包含FINAL_NUMERICAL_CHECKS_COMPLETE。主/merged八组合各8/8，三原子3/3均满足冻结精度，二阶及动能分布补充相容检查通过。原始/平方相关与块敏感性在*-sampling-T240.json及*-square-mixing.json，不隐藏强相关；主/候选最小20块长度/tau约6.56/6.17，最大20/40块SE比1.52/1.27。该量级不等同严格独立块，不给严格频率覆盖保证。

三原子相邻h对比最大z=1.09，不能从当前统计拟合收敛阶。额外无势变Gram当前.m对原生RATTLE：z²/z⁴=.288112/.160992（SE.005272/.004542），与解析.289904/.162000及native.288218/.160380相容；近似95%解析偏差上界.01234/.01009，小于.035。实际输出evidence/lammps/current-triatomic-native.json，未继承旧MATLAB轨迹。

最终代码的小矩阵条件数阈值从32改为128，解决E40初版condest约3.8倍耗时退化；大于128仍稀疏。所有采样E≤8，严格原始前后hash一致、仅阈值字面差异、E≤32的分支证明在tests/verify_trajectory_source.m，不改原始hash；最终57个全联合端点各执行10步与旧helper完全相同，evidence/octave/final-source-replay.json计数57。E40/E160受影响路径另直接执行/对照和五轮性能。一次临时修改触发source guard的失败保留，并已用原固定seed重跑该完整链；见evidence/engineering-red/source-freeze-incident.md。

性能：同cadence10完整v、八组合、三方案各五轮原始时间见benchmark-revision.json。工程五轮交替独立进程见engineering-execution.json，N16二聚体/N41共享链/N128free新相对旧中位耗时降低9.48%/2.84%/16.08%；E40差别接近运行范围，只报观察差，不宣称显著生产加速。全部具体值见results-tables.md；同模型/同达标均值精度仍非任意精度的比较。

**压力边界反例必须随当前结果保留：** T480三原子h=.008/rep3最小记录V1.97506，当前状态条件非法概率.0889126（8.891%）；该粗步长不推荐正式采样。h=.004/.002最大记录概率8.28e−7/2.63e−14，主八组合4.27e−22、候选1.06e−17。均是记录状态上的条件量，未逐步覆盖所有状态，更不是未来累计上界或全局测度等价证明。R10要求的量化/显式失败/披露完成，global boundary修复没有完成且不作此声明。

最后执行自检、报告链接、当前源hash和原始参考manifest检查，旧目录573文件逐字节SHA256/大小复核见evidence/baseline-integrity.json。所有失败/不足样本/沙箱限制原始日志保留。结构自检只允许review；不代表专家逐项批准或生产验收。

最终审查输出：`evidence/self-check-validation.json`为0条record_errors/READY_FOR_REVIEW，scientific_acceptance字段明确NOT_EVALUATED；`evidence/delivery-audit.json`记录16个核心模块、无失效报告链接、旧573文件无增删改。`evidence/manifest.json`绑定当前新目录和19个实际只读独立参考文件。物理/统计结论来自前述直接数值证据，而非结构校验器。

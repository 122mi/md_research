# 欠阻尼 md-vv 前处理与接口规格

版本 2.0，2026-12-02，Codex；与 [算法报告](solution-report.md)、[设计](design.md)、[MATLAB 源码](matlab/) 配套。当前是串行双精度参考接口，运行验证使用 GNU Octave；没有运行 MathWorks MATLAB 或接入生产引擎。

## 范围、物理状态与责任

本任务采用欠阻尼 Langevin，物理位置 q 与速度 v 由完整 md-vv/RATTLE 推进；OU 更新速度。固定温度、单一标量碰撞率、三维正交周期盒。等温 NVT，或明确配置测度的各向同性分子 SCR NPT。约束目标为 rigid canonical；不自动等同于 stiff 势极限。

前处理把用户结构转换成已解包、每个约束组完整的 q，提供质量、独立固定键长约束、完整连通组和控制参数，再调用 `bd_init(q,v,H,raw)`。现有生产读取器可以复用，但本包不提供化学拓扑读取器或通用力场预处理。输入中的 wrapped 坐标/image 需要读取器先重建 q；`bd_init` 不猜测跨边界键。类型编号没有独立物理作用：当前质量逐原子给定，LJ 参数全局相同；多类型 mixing、化学键能及长程力没有实现。

## 输入参数与组映射

所有默认值是参考程序的控制默认，不是拟合的物性。`raw` 是 MATLAB 标量 struct，数值进入初始化后转 double；q、v 是 N×3，H 是 1×3。

| 字段 | 类型/默认值 | 单位与来源 | 校验与消费接口 |
|---|---|---|---|
| q、v、H | 显式位置/物理整步速度/正交盒长 | 长度、长度/时间、长度 | 有限实数，H>0；q 已解包；`bd_init`/`bd_wrap` |
| m | 必填 N 个正质量 | 质量，结构数据 | 有限正数；逐原子质量，不以类型编号代替 |
| bonds | E×3 `[i j length]`，默认空 | 索引从1开始，长度 | 无自环/重复边，初始相对 g/l²≤10tol，Gram 满秩；`bd_geometry`/`bd_shake` |
| mol | N 个正整数，默认每原子一组 | 无量纲标签 | 压缩为连续标签；每组必须恰为约束图连通分量，孤立原子单独一组；不能把未约束分子任意打包 |
| dt | 标量，默认 .001 | 时间，数值控制 | >0；本轮相互作用基准 .004，三原子 .008/.004/.002；不能外推普适稳定步长 |
| kT | 标量，默认1 | 能量 kBT | ≥0；不是开尔文数值；主验证1 |
| gamma | 标量，默认1 | 时间⁻¹ | ≥0，全系统相同；异质摩擦/温度组未实现 |
| com | logical，默认 false | 零总动量策略 | 初始化、OU 和 RATTLE 投影时去质量 COM；温度自由度再减3；不决定体积测度 |
| recenter | logical，默认 false | 初始坐标原点选择 | 仅初始化减质量中心；不逐步改写 q；com=false 时之后整体中心可运动 |
| pressure | logical，默认 false | 系综开关 | true 时必须明确 pressure_measure；无 Deform 或第二 barostat |
| pressure_measure | 字符向量；pressure=true 必填 | `full` 或 `translation_quotient` | full：ν=G；quotient：ν=G−1，要求 com=true/recenter=true，压力时G≥2；字符串拼写错误拒绝 |
| P0 | 标量，默认1，基准 .1 | 能量/长度³ | >0；当前有限体积等温平衡目标 |
| kappa | 标量，默认 .1，基准10 | 压力⁻¹时间⁻¹ | ≥0，对应 βT/τP；不是单独的 compressibility；0 不更新盒和压力随机流 |
| tol/maxiter | 1e−12 / 100 | 相对几何控制/迭代数 | tol>0，maxiter正整数；失败抛错，不能裁剪或重抽噪声 |
| particle_seed/pressure_seed | 31001/31002 | 两条独立正常随机流的初始化控制 | 不同的 [0,2³²−1] 整数；相同/别名流拒绝；正常 RNG 状态保存到 state |
| potential | 标量struct，默认 type='free' | 本节测试势 | 仅支持下列明确势，不是生产任意力场回调 |

`pressure_nu/nmol/molmass/disjoint_bonds/pair_i/pair_j` 等为初始化派生字段，调用方不得随后修改；需要变更拓扑或参数时重新初始化并记录变更。没有逐组 COM、压力组、冻结粒子、温度 ramp、真实 MTS、Deform 或单位解析；出现 `mts/deform/temperature_groups/pressure_groups/units` 字段会显式拒绝。未知字段不构成已支持功能。

势参数由 `potential` 给定：type 取 free/harmonic/lj，k默认1，epsilon默认1，sigma默认1，rc默认2.5，orientation默认0。k、epsilon≥0；sigma、rc>0。free 无保守势；harmonic 为 U=kΣq²/2，F=−kq，禁止与 COM 或压力联用。LJ 为截断平移能量（力不平移），r<rc 时 Uij=4ε[(σ/r)¹²−(σ/r)⁶]−U(rc)，Fij=24ε[2(σ/r)¹²−(σ/r)⁶]rij/r²；直接约束键对排除，其余对包含。rc≤min(H)/2，运行中违反即失败；恰等边界允许，风险诊断取保守闭界。orientation 为独立二聚体 U=−aΣ(rz/r)²，禁止共享约束；其力由解析负梯度给出，不是额外随机项。

八组合基准用 ε=.3、σ=.5、rc=1、G=8、H=[4.4 4.4 4.4]、m=1、二聚体键长.4。共享三原子用 G=4，m=[1,.2,1]、两键.4、ε=.1、σ=.3、rc=.6。全部为人为验证模型，参数不代表具体材料。[revision_fixture.m](tests/revision_fixture.m) 是可执行的唯一 fixture 生成器。

## 单位、控制映射、物理定标

设基本量 L*、M*、E*，t*=L*√(M*/E*)。输入为 q/L*、m/M*、v t*/L*、H/L*；dt/t*、γt*、kBT/E*、P L*³/E*、κ E*t*/L*³。输出 F*=E*/L*、W*=E*、P*=E*/L*³。`kT` 已包含 kB，不再重复乘 kB。

| 本包语义 | 参考字段/范围 | 映射与频率 | 物理定标/缺口 |
|---|---|---|---|
| gamma | LAMMPS29Aug2024 fix langevin 的 damp | γ=1/damp，在一致时间单位下；本包每步OU，原生为不同随机力离散 | 可由单粒子 D=kBT/(mγ) 或 VACF 衰减拟合；γ不是任意“控温强度” |
| kT | LAMMPS units lj 的温度数值 | reduced kB=1；两实现温度目标固定 | real/metal 单位需显式转换；相同seed不对齐轨迹 |
| kappa | SCR βT/τP | 每步 sqrtV Itô Euler；本包无 pressure stride 字段 | βT来自体系压缩率，τP是控制响应时间；验证10不是已拟合物性 |
| pressure_nu | 显式体积测度 | full G 或 quotient G−1；每个压力步 | 不可从原生MTK的 DOF 修正直接复制；原生 NPT 不匹配时不硬比 |
| H、image、完整 virial | 生产盒/解包/维里服务 | 每次q/H变化后 `bd_refresh` | 生产字段名、邻居表/域分解事务仍待 adapter 绑定 |
| double reference | 生产硬件格式 | 本包无硬件数值缩放 | 未指定格式/动态范围，不能编造芯片倍乘系数 |

## 初始化、输出与重启

初始化顺序：验证数值/控制 → 规范化质量和开关 → 明确测度 → 拓扑连通性/独立Gram检查 → 势参数和排除对 → 可选 recenter → 速度质量投影/COM → 构造独立RNG → `bd_refresh` 生成初始 F/U/W/Wmol/wrapped/image。初始化不修复不合格键长。

state 的权威状态为 q、v、H、step，以及两条粒子/压力 normal RNG 状态。缓存为 F、U、W、Wmol、wrapped、image，另有 force_evaluations 计数。q 不回卷，image=floor(q/H)，wrapped=q−image.*H；完整分子不以逐键 minimum image 重新拼接。`bd_stress` 返回完整张量 P、K=Σm vvᵀ、Wc；总动能=tr(K)/2，温度=tr(K)/[(3N−E−3com)kB]。同一v形成非对角项；Pb 是分子体积生成元压力，与 P 不混用。

每一步为 O(h)→VV/SHAKE/RATTLE→可选SCR。普通/压力步分别1/2次新保守力。SCR只缩盒与完整分子中心，内部形状和物理v不缩放；其后新力和周期视图必须刷新。压力后不再执行另一半kick。具体顺序见 [module-flow.md](module-flow.md)。

调用 `next=bd_step(state,cfg)` 或 `next=bd_advance(state,cfg,n,'boundary')`。批量候选 `twohalf` 和 `twohalf_merged` 每次返回都补齐末尾半OU，保存的是完整物理v，无隐藏相位；相同批量分割可逐位重放，改变分割会改变随机数消费和轨迹。n=1合并版仍两次OU，输出间隔不能在性能比较中省略。内部未输出的中间v不得当作完整步v写盘。

checkpoint 使用同一运行时 `save('-mat7-binary',file,'state','cfg')`，恢复两者并保持 scheme/批量分割。MAT7是工具自带容器，不定义自研bin布局或跨语言 RNG 格式。跨版本/MathWorks/并行逐位重启未验证。随机服务临时切换后恢复调用者流；一步异常时函数不返回新值，调用者保留旧state，整步失败，不能重试同一步并跳过坏随机增量。

## 可复现实例

从项目根目录运行；结构和参数直接来自函数，不依赖外部文件读取器：

```bash
source env.sh
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
octave-cli --quiet --eval "addpath('reports/bd_mdvv_optimized_20261202/matlab');addpath('reports/bd_mdvv_optimized_20261202/tests');[state,cfg]=revision_fixture('combo',1,1,1,.004,83011);state=bd_advance(state,cfg,10,'boundary');[P,K,Wc]=bd_stress(state,cfg);disp([prod(state.H),state.U,trace(K)/2]);"
```

独立模块和统计复现入口为 `test_revision`、`test_modules`、`test_sparse_large`、`test_revision_statistics`、`test_ideal_pressure_actual`、`run_matrix`、`run_candidate_matrix`；原始结果有防覆盖检查，重复大样本运行应新建输出目录或使用明确的新预算。检查结果、命令和实际样本量见 [verification.md](verification.md)，不是本规格的计划即PASS。

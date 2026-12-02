# 欠阻尼 Langevin 适配 md-vv：优化版本

版本 2.0，2026-12-02，Codex。已完成本轮明确参考范围的实现和数值验证；压力边界限制保留，验收范围见本文末表与 [verification.md](verification.md)。 新目录独立保存修订，旧版本目录只读。

# 需求背景

本任务优化保留物理位置和速度的欠阻尼 Langevin 流程：OU 在控温位更新速度，完整 md-vv/RATTLE 负责保守传播，再按需执行各向同性分子 stochastic cell rescaling（SCR）。当前交付为 [16 个 MATLAB 参考模块](matlab/)、[独立前处理规格](preprocessing.md) 和实际 Octave/独立参考证据；没有生产引擎接入或 MathWorks MATLAB 执行声明。

适用范围为固定温度、单一标量碰撞率、正交周期盒、完整独立固定距离约束组、可选全局零动量和各向同性压力。重点优化 COM 与 NPT 测度的独立定义、公平候选成本、共享原子约束的联合分布验证，以及保持物理更新的局部工程开销。真实化学力场、长程力、各向异性、流动、真实嵌套 MTS、并行与硬件定标不在本包实现范围。

已完整重读专家反馈和 v2/v3 原文；[scope.md](scope.md) 区分专家实际回复、提问和历史自述。继承的要求是欠阻尼 q/v、md-vv 所有权和正确前提下少改；专家没有认证某个完整 OU/约束/控压组合。允许新增、移位与拆分，不能为了节点更少保留错误算法。

## 候选方法空间与选型依据

定义 Q(h) 为完整受约束 VV 加可选 SCR，O 为固定 q 的质量切向 OU；下表按执行顺序书写。

| 类别/候选 | 更新及物理状态 | 实际改动与运行成本 | 科学条件和取舍 |
|---|---|---|---|
| 积分主基线 boundary | O(h)→Q(h)，物理q/v | 控温位一次OU；不拆整漂移；每步3N高斯、一次OU投影；普通/压力步1/2次新力 | 当前直接验证完整组合；不能仅凭非对称否定，也不声称有限步无偏 |
| 显式双半 twohalf | O(h/2)→Q(h)→O(h/2) | 新尾OU；每步6N高斯、两次OU投影；力调用相同 | 实际候选，端点v完整；含压力整体不因此时间对称 |
| 合并双半 twohalf_merged | 一批n步首尾半OU、内部整OU | 新批量API、n+1次OU代替2n；无持久隐藏相位；同输出间隔比较 | 固定q/T/γ/投影的相邻半步可合并；n=1无节省；改变批量分割改变RNG消费 |
| BAOAB | B/2→A/2→O→A/2→B/2 | 拆漂移、中点状态与约束重新闭合 | 有构型采样优势的文献依据；本轮未发现必须扩到该重构的精度收益，不因拆A本身拒绝 |
| GJF | 同一随机冲量耦合两个传播节点 | 修改控温和前后传播，跨节点随机状态与restart | 自由/谐振子有解析优势，复杂约束组合仍须验证；保留后备，不能用自由结果认证联合流程 |
| 压力：分子sqrtV SCR | 分子中心/盒缩放，物理v不缩放 | 压力移至完整VV后；独立标量RNG；额外刷新一次新力 | 沿用当前明确设计，补充测度/步长/风险证据；全局边界等价未证明 |
| Berendsen / MTK、PR | 确定性弱耦合 / 扩展盒动力学 | 前者少噪声但涨落错误；后者多盒状态和耦合 | 不以Berendsen替代生产平衡NPT；原生有限N MTK目标需核对，不能充当通用真值 |

完整节点筛选、接口、求解/RNG/restart成本见 [module-selection.md](module-selection.md)。当前推荐 boundary O(h)→VV→可选SCR：主方案和merged都达到相同冻结统计预算，merged成本已接近boundary，且没有自动的配置精度优势，boundary维持每步单OU及直接restart语义。保留merged为实际可用候选；不继承旧版单一谐振子23.74%的性能结论。

# 算法原理

## 连续目标与切向 OU

记 M 为3N维对角质量矩阵，J(q)为约束Jacobian，F=−∇U，kT=kBT。本任务的动力学为

\[
 dq=v\,dt,\qquad M\,dv=F(q)\,dt-\gamma Mv\,dt+
 \sqrt{2\gamma k_BT M}\,dW+J(q)^T d\lambda,
\]

\[
 g_e(q)=\tfrac12(|q_i-q_j|^2-\ell_e^2)=0,\qquad J(q)v=0.
\]

约束目标是刚性余切空间 canonical，而不是任意有限刚度势的极限。定义速度投影

\[
 \Pi(q)=I-M^{-1}J^T(JM^{-1}J^T)^{-1}J.
\]

固定q的OU为

\[
 v' =\Pi(q)\left[c v+\sqrt{(1-c^2)k_BT}\,M^{-1/2}R\right],
 \quad c=e^{-\gamma h},\quad R\sim N(0,I).
\]

可选的质量 COM 投影去掉共同平移速度；它保持所有相对速度约束。噪声协方差为 `(1−c²)kT ΠM⁻¹Πᵀ` 再包含所声明的全局零动量投影。标量γ使其与约束投影可交换；一般异质摩擦不能套用该简式。投影在OU内完成，不能等漂移后才补一次RATTLE。依据为 Lelièvre/Rousset/Stoltz §3.2、式3.14–3.20；原文与本轮推导的边界见 [literature-review.md](literature-review.md)。

com只决定动量/噪声子空间；recenter只选择初始原点；两者均不自动决定配置体积权重。温度自由度 f=3N−E−3com，K张量=Σmvvᵀ，总动能=tr(K)/2。全局COM模式的扩散被主动删除，因此本模式不适合研究全局输运或受驱流动。

## 受约束 VV 与力/应力

OU后以 ṽ 为输入，执行

\[
 v^*=\widetilde v+\tfrac h2 M^{-1}F_n,\quad
 q^*=q_n+h v^*,\quad
 q_{n+1}=q^*+M^{-1}J(q_n)^T\lambda,\quad g(q_{n+1})=0,
\]

\[
 v^{1/2}=v^*+(q_{n+1}-q^*)/h,\qquad
 v_{n+1}=\Pi(q_{n+1})[v^{1/2}+\tfrac h2M^{-1}F(q_{n+1})].
\]

位置Newton用旧法向，速度用当前法向；**SHAKE位移修正/h必须反馈到速度**。共享原子约束不能以独立键径向归一化代替整体方程。约束残差仅证明几何闭合；本轮另检验变Gram三原子的内部角分布。

W=Σrij⊗Fij，P=(K+W+Wc)/V。连续物理约束力由

\[
 (JM^{-1}J^T)\lambda_c=-JM^{-1}F-b,\qquad
 b_e=|v_i-v_j|^2
\]

给出，Wc=Σqi⊗Fci，含速度曲率项；OU/COM随机冲量不计入保守维里。分子体积功Wmol使用**同一周期像**上的分子中心间距，区别于原子物理W。新q/H变化后刷新F/U/W/Wmol与wrapped/image，再供下一使用点读取。

保守接口由 `bd_force(q,H,cfg)` 返回 F、U、W、Wmol。本包明确实现free、U=kΣq²/2的harmonic、截断平移LJ和可选二聚体取向势；LJ为

\[
 U_{ij}=4\epsilon[(\sigma/r)^{12}-(\sigma/r)^6]-U_{LJ}(r_c),\quad r<r_c,
\]

\[
 F_{ij}=24\epsilon[2(\sigma/r)^{12}-(\sigma/r)^6]\frac{r_{ij}}{r^2},
\]

截断外为零，直接约束键对排除，其余对保留；没有tail correction或长程项。精确参数及可选取向势见preprocessing.md。生产adapter必须补齐真实保守项、完整维里、邻居/盒事务，不得把本测试势当作完整生产力场。

## 显式 NPT 测度与 SCR

G为完整分子组数，固定分数分子中心和内部刚性坐标下，声明目标

\[
 \rho(V,s,\text{internal})\,dV\propto V^\nu
 e^{-\beta[U(V,s,\text{internal})+P_0V]}\,dV\,ds\,d\mu_{rigid}.
\]

full选择ν=G；translation_quotient选择ν=G−1。若full同时去COM并固定整体位置gauge，体积边缘仍明确保留被积分掉的整体平移V权重；不能因为改了原点就默默删除它。quotient是显式删除此权重的另一目标，要求com/recenter，二者不能混比。理想情况下 V~Gamma(ν+1, kT/P0)，G8时两个均值分别90和80（kT1、P0.1）。

令κ=βT/τP，Pb=(νkT+trWmol/3)/V，x=√V，沿用不缩放物理动量的Itô离散：

\[
 x'=x+\frac{\kappa xh}{2}\left[P_b-P_0+\frac{k_BT}{2V}\right]
 +\sqrt{\frac{\kappa k_BT h}{2}}R_V.
\]

\[
 a=(x'/x)^{2/3},\qquad H'=aH,\qquad
 q_i'=q_i+(a-1)R_{g(i)},\qquad v_i'=v_i.
\]

内部坐标与Gram不变；压力之后再次refresh。Pb来自体积生成元，不等同于物理应力迹，特别是full加零动量的小体系有有限尺寸差异；不要求两者的每一步或均值无条件相等。Bernetti/Bussi式5/7支持不缩动量与sqrtV Itô修正，本包分子/测度组合是显式推导并独立检验。

显式Euler没有保证x'>0或LJ盒长≥2rc；非法提议直接失败，不裁剪、不重采、不悄悄反射。本轮新增 `bd_pressure_risk`：给定当前状态x'~N(μ,σ²)，等比例盒的cutoff下限为

\[
 x_{min}=x(2r_c/\min H)^{3/2},\qquad
 p_{invalid}=\Phi((x_{min}-\mu)/\sigma).
\]

free取xmin=0；用稳定log尾概率避免数值下溢。它只给当前单步风险，不含未来路径、SHAKE失败、精度丢失或全局存活概率。独立MC在cutoff条件域硬拒绝；该平衡目标与fatal SCR的全局边界行为并未证明等价，有限采样结果不能消除这一限制。

## 时间步及 OU 合并的边界

固定q与投影的两个半OU满足半群，a=e⁻ᵞʰ/²时合成噪声 `(aR1+R2)/√(1+a²)` 仍是标准高斯。因此一批n步双半可用n+1次OU；前后物理v补齐，内部不输出完整v。若q/T/γ/投影在待合并子步之间变化，不能合并；本实现压力属于Q内部，不插在相邻两个O之间。

在相同Q且不变分布存在的固定参数条件下，若μ(OQ)=μ，则μOhalf是Ohalf Q Ohalf的不变分布。Ohalf只改速度，因此两者配置q/H边缘相同；q/v联合及动量边缘不必相同。该直接Markov核推导解释了为何双半布局没有自动的构型精度收益；fatal边界退出下不能据此声称全局稳态存在。

三种候选的自由离散扩散相同：

\[
 D_h=\frac{k_BT}{m}\frac h2\coth(\gamma h/2),\qquad
 \frac{D_h}{D}=\frac{\gamma h}{2}\coth(\gamma h/2),\quad D=\frac{k_BT}{m\gamma}.
\]

γh=.0175/.1/.5/1/2时偏差分别约.00255%/.0833%/2.0747%/8.1977%/31.3035%。精确OU并不保证整步动力学精确。谐振子三方案的构型方差为 `(kT/k)/(1−kh²/(4m))`，本轮步长细化验证该离散目标；不能用自由粒子或谐振子结果代替一般约束NPT证明。

# 算法实现

## 模块、接口与持久状态

[matlab/](matlab/) 共16个实际模块。`bd_step`定义主流程，`bd_propagate`抽出无OU的完整VV/压力，`bd_advance`提供批量候选；`bd_pressure_risk`与`bd_rcond`为新增服务。其余模块及逐项证据见 [module-flow.md](module-flow.md)、[verification.md](verification.md)。

state持有未回卷q、物理v、H、step、两独立normal RNG、F/U/W/Wmol、wrapped/image及力计数；cfg持有归一化质量、独立约束、完整分子组、势及控制。`bd_refresh`是唯一缓存生产者。q/H改变后不读旧力；物理q不为控制数值漂移而静默改写。初始化检查不能自动修复不合格键长。

工程优化包括删除重复wrap、只在需要时构造Jacobian、共享约束大矩阵保持稀疏，小矩阵≤128用LAPACK、一次Cholesky因子直接复用、大矩阵condest保护调用者RNG，以及全单原子组Wmol复用W。没有加入新邻居表、压力stride、任意柔性分子或隐藏跨步相位。

## 单步执行顺序

先按 [preprocessing.md](preprocessing.md) 初始化到同步完整边界，再执行下表。

| 顺序 | 执行模块 | 内容、状态和具体改动 | 实际源码 |
|---|---|---|---|
|1|质量切向OU|替换控温位；固定qn更新v与粒子RNG；立即约束/COM投影|[bd_ou](matlab/bd_ou.m)、[bd_project](matlab/bd_project.m)|
|2|md-vv前传播|保留旧力半kick与整drift；qtrial/vhalf|[bd_propagate](matlab/bd_propagate.m)|
|3|旧法向SHAKE|位置投影并把位移/h反馈给vhalf；共享约束Newton与大小矩阵混合条件数检查|[bd_shake](matlab/bd_shake.m)、[bd_geometry](matlab/bd_geometry.m)|
|4|新力/周期刷新|新q上F/U/W/Wmol、wrapped/image同时刷新|[bd_refresh](matlab/bd_refresh.m)、[bd_force](matlab/bd_force.m)|
|5|md-vv后传播/RATTLE|新力后kick；当前q切向及COM投影，获得完整v|[bd_propagate](matlab/bd_propagate.m)、[bd_project](matlab/bd_project.m)|
|6|可选分子SCR|重排到完整VV后；独立压力RNG，更新盒/分子中心，v不缩放|[bd_pressure](matlab/bd_pressure.m)|
|7|压力后刷新|新增力点；缓存及image完整同步，之后不再kick|[bd_refresh](matlab/bd_refresh.m)|
|8|完整边界提交/诊断|step+1；同q/F/v计算全动能和物理应力；成功后允许checkpoint|[bd_step](matlab/bd_step.m)、[bd_stress](matlab/bd_stress.m)|

完整目录去留见module-selection.md。温度ramp、simulated tempering、第二恒温器、Deform被明确排除，没有no-op凑节点；两个压力职责保持可区分但在同一函数中闭合。所有保守项同频计算，没有证据支持真实嵌套r-RESPA，因此不使用MTS声明。普通/压力步每步1/2次新力；全动能张量包含XY/XZ/YZ。

周期视图wrapped=q−image.*H，不改变已解包q；相互作用位移用最近镜像，约束使用完整内部位移。异常不返回新state，调用者保留旧完整状态；不得自动重试抽取新噪声。两条RNG和cfg/state一起保存；同运行时、同scheme和批量分割可逐位重启。跨MATLAB/Octave版本、MPI/GPU/硬件逐位复现未实现。

GROMACS2024.4原始update.cpp:1116–1123/1278起的SD分两阶段约束，coupling.cpp:1089起的C-rescale用指数盒因子；只作为实现边界参照，不能宣称执行了GROMACS或与本sqrtV分子方法逐步等价。真实生产adapter仍需绑定完整保守力/应力、拓扑解包、邻居/盒事务和分布式随机服务。

# 算法验证

## 当前执行与统计口径

直接运行实际.m；Python仅用于独立MC、参考能量核对及清单。新行为保留先RED后GREEN日志；复制模块测试在明确旧quotient语义后重新执行。每条长链记录当前16模块前后hash、输入、完整终态和两RNG，不将旧源码统计当作新源码结果。旧原生参考文件只读，当前模块重新计算并比较。

主均值预算在执行前冻结：八组合h=.004、G8、非零LJ、3独立seed、warm物理时间20/sample240，每.04记录；共享三原子三个h、同样3seed，精度不足按240→480→960→1920统一延长。40/20块SE取大，再与跨seedSE取大。5SE+离散预算只作相容筛查；另报告 `|差|+2合成SE` 的近似95%偏差上界，V相对8%、U/G绝对.02、K相对5%、内部角z²/z⁴绝对.035。不把这些预算写成专家/用户给定物性精度，亦不把近似区间当严格覆盖保证。

## 模块与独立参考

| 检查 | 当前直接执行/独立依据 | 实际结果及边界 |
|---|---|---|
| 新接口/耦合与原模块 | test_revision 7项、test_modules 21项、numeric boundary | 全部通过；日志[modules-green.log](evidence/octave/modules-green.log)|
| 大共享约束稀疏路径 | 最终N161/E160，独立稠密质量投影，100步 | 投影差≤1.67e−16，g约1.31e−14，Jv≤1.67e−16，调用者RNG保持；E40路径另有旧新对照|
| 自由/谐振子三候选 | 实际.m集合+独立有限时MSD/Lyapunov | 最大标准化差分别2.93/2.15；扫描明确高γh扩散偏差|
| 实际压力理想体积 | 3seed直接bd_pressure，两种显式测度 | full/quotient均值89.125/79.165，对应90/80；均值及二阶矩在预定附加检查预算内|
| LAMMPS原生力组件 | 当前bd_force与只读native29Aug2024输出 | F/U/W最大误差1.09e−13/2.55e−15/5.55e−14|
| 确定性受约束VV | 当前20步与原生nve/rattle | q差3.11e−15；raw v差1.9992e−4，显式切向输出层映射后3.14e−13，不能称raw逐状态相同|
| 独立刚性MC | 自建Metropolis，独立LJ经LAMMPS100态核对；不是SCR桥接 | 能量误差约1e−14；三原子显式Gram权重误差2.66e−15；无势角解析矩独立验证|

逐模块与八组合参考匹配等级、命令、参数、种子和采样相关诊断完整列于 [verification.md](verification.md)。MC是条件域配置平衡参考，原生langevin是不同随机离散；这些比较不认证同一SCR动力学或全局边界采样。

## 完整组合、性能及验收状态

主方案与merged分别完成8组合×3seed，共48条sample240的非零LJ链；主方案8/8、merged8/8均达到冻结的V/U/K均值精度预算。主方案NPT体积偏差近似95%上界3.943–5.813，小于8%参考限额7.235–7.256；U绝对上界≤.0381，小于.16。原始/平方二阶矩的相容性补充检查通过；这不表示所有分布误差已限定为2%。

共享三原子全3seed、全3步长统一采样至物理时间480，每链12000条记录。T240体积精度不足的结果保留，没有调宽预算。原始相关时间与20/40块SE敏感性也一并报告，近似置信口径的局限没有以块数掩盖。最终代表值：

|h|V均值±SE|内部z²均值±SE|V偏差上界/限额|
|---|---|---|---|
|0.008|49.9207±1.0676|0.243571±0.001624|2.8111/4.0444|
|0.004|49.5283±1.0429|0.242961±0.001539|3.1551/4.0444|
|0.002|49.5831±0.7149|0.244733±0.001770|2.4631/4.0444|

z²/z⁴偏差近似95%上界最大.005615，小于.035；动能偏差上界≤.3425，小于.625。相邻步长比较最大标准化差1.09，当前统计未分辨稳定趋势，**不能据此报告观测到某个收敛阶数**。独立MC角目标含非零1–3相互作用和Gram权重，不是无势均匀角。

风险诊断揭示粗步长边界问题：三原子h=.008最低记录V=1.9751，cutoff下限V=1.728，最大记录条件非法提议概率**8.891%**，因此h=.008仅作粗步长压力测试，不推荐正式采样。h=.004/.002对应最大记录概率约8.28e−7/2.63e−14；主八组合约4.27e−22。它们只覆盖已记录状态，不能当成未来累计风险上界。当前small-G联合案例优先采用h=.002并继续监控；若必须保证边界安全，仍需专门研究压力离散/边界过程。

性能完整数据在 [results-tables.md](results-tables.md)，5轮、每10步完整v输出，不宣称显著的普遍最优。工程对照旧/新相同物理目标后，N16二聚体、N41/E40共享链、N128free的中位耗时分别降低约9.48%、2.84%、16.08%。这些是局部串行reference成本；E40差别接近计时范围时只报告观测差，不作显著加速结论。保留了初始condest小矩阵约3.8倍退化的反例，最终≤128用LAPACK，较大才用稀疏condest；128不是已认证的通用最优阈值。

最终源码和采样源码仅bd_rcond阈值这一字面差异；所有长链E≤8，执行分支完全相同。原始采样hash未改写，[分支证明](tests/verify_trajectory_source.m)逐文件检查唯一差异和约束数；最终.m对全部57个完整联合样本端点各执行10步，与旧helper逐状态完全一致。受影响E40/E160路径另外重验，不能把此窄证明外推到任意源码改动。

|验收门槛|当前范围内结果|状态|
|---|---|---|
|需求与物理职责|欠阻尼q/v、VV推进、OU控温、显式COM/测度/压力|通过来源/方程审查|
|实际模块|16个.m；7新行为+21模块+numeric boundary，E160共享约束|最终直接Octave退出0|
|完整组合/独立比较|两候选各8组合×3seed；三原子3h×3seed；解析、原生组件/NVT和独立MC分级|冻结精度与适用性质检查通过|
|候选与工程成本|同目标、同达标均值精度/输出边界；五轮轮换计时|当前reference实测；不声明生产吞吐|
|三份交付一致性/旧目录|报告、preprocessing、实际代码独立抽取，573文件内容hash复核|见self-check与delivery-audit|
|全球边界、生产与MathWorks|fatal SCR与条件域MC全局等价未证明；生产/并行/MathWorks未执行|当前交付明确限制，未声称解决|

本次通过的是这些固定fixture和声明比较层级的数值验收；粗步长风险、生产接口及全局边界性质仍需各自后续工作。结构清单只给出review readiness，不代表专家逐项批准。

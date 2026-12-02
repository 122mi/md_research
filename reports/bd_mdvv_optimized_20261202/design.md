# 修订设计

2026-12-02。用户已批准优化路线；以下普通设计自主推进，物理模型不变。

1. 保留O(h)→受约束VV→可选分子SCR主路径。SHAKE旧法向、位置修正/h反馈、当前法向RATTLE与完整新力刷新不变。约束目标为刚性cotangent canonical，而非任意stiff极限。
2. 新`pressure_measure`在pressure=true时为必填字符串：full或translation_quotient，分别nu=G或G−1；`com`只影响速度噪声/总动量与温度自由度。新`recenter`默认false只选择初始原点。quotient显式要求com=true和recenter=true，避免状态离开所声明gauge。full允许com开/关、recenter开/关：若固定整体位置gauge，full模式仍在体积分布保留被积分掉的整体平移体积权重，不把坐标原点选择冒充删除V因子。主完整比较选full；旧quotient显式可复现。
3. 体积密度按声明测度为V^nu exp[-beta(U+P0 V)]，分子缩放不改内部约束Gram或物理动量；Pb=(nu*kT+trWmol/3)/V。sqrtV显式Itô步沿用旧版，有限步偏差必须细化。压力后刷新，速度不缩放。
4. 新`bd_propagate(state,cfg)`拥有完整VV/P/步数提交；`bd_step`只先做一次整步OU再调用它。新`bd_advance(state,cfg,n,scheme)`支持boundary、twohalf、twohalf_merged。后两者都定义O(h/2)→[VV P]→O(h/2)；压力不在拟合并的相邻O之间。merged在内部完整步不输出速度，可合并相邻O，每批n+1次OU；返回时补齐尾半步，保证v是同一物理完整边界、restart无需隐藏相位。scheme不改变state格式。压力存在时不声称完整流程时间对称。
5. 半群只说明固定q普通线性幂等质量投影条件下转移分布相等；R=(aR1+R2)/sqrt(1+a²)。同seed的merged/unmerged不应逐轨迹相同。输出间隔决定能合并多少；n=1仍两次OU。boundary与twohalf的物理边界速度联合分布可不同，不把重新命名速度当成等价。
6. 工程优化在物理更新不变处：去掉step/pressure/init重复wrap（refresh已同步）；只有请求J时bd_geometry才构造稀疏Jacobian；共享约束块保持稀疏，不把全局G/A转稠密；投影复用一次Cholesky因子，条件评估保护调用者RNG；全原子单粒子组时Wmol直接复用W。每项有独立行为/不变量检查。暂不引入新邻居表、控压stride或任意柔性拓扑，避免把无证据的大改称优化。
7. 新`bd_pressure_risk`返回mu/sigma/xmin、负根及cutoff高斯条件尾概率/log概率。它是按需诊断，不能在失败后筛掉噪声，也不产生全局边界采样证明。超大q精度失败仍显式报错。

候选成本、目录映射先记录于module-selection.md。默认选择仍需当前数据支持；若twohalf_merged获得实质精度收益再重新选型，不以旧23.74%作判据。

工程测量修正：E40 condest出现实测退化后，最终改为≤128行使用rcond(full(A))，更大矩阵保留稀疏condest；详见decisions D11和失败原始记录。不是所有矩阵都一律保持稀疏：避免小矩阵探针固定开销本身是测量支持的选择。E≤8正式联合采样的执行分支不变，最终source分支证明和57个端点直接重放保留原始hash；受影响较大路径单独重验。

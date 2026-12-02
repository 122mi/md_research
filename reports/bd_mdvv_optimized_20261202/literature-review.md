# 本轮文献与推导依据

2026-12-02。先库存knowledge/references/common和MD_research，再读相关原文。当前freesearch调用原始响应保存在evidence/sources/research-0.json、research-1.json；后者长结果保留了截断标记，不把未显示内容当已核验。

| 来源/定位 | 已核查事实与本轮影响 |
|---|---|
| 专家原文suggestion.md:7,21–25,49–50 | 认可方向和少改原则，不批准完整OU/COM/SCR；四份learning全文已直接读，详见scope |
| 本地《算法研发流程各部门职责与输入输出梳理.pdf》pp.2–3，freesearch doc.read | 输出研究文档、前处理规格和MATLAB浮点功能实现；不虚构硬件二进制或生产引擎 |
| Lelièvre/Rousset/Stoltz, arXiv:1006.4914 §3.2，式3.14–3.20 | 原始HTML/MathML核对质量投影、固定q OU及RATTLE。标量碰撞率使普通OU+质量投影精确；目标rigid/stiff有别。子流精确不是完整有限步无偏 |
| Bernetti/Bussi, arXiv:2006.09250 §II.2–II.4，式5/7 | 原始MathML核对不缩物理动量时使用平均理想压力、sqrtV的Itô修正；原文讨论COM贡献可选，提示必须显式绑定目标测度，不能照抄一句N−1便认证本分子实现 |
| Leimkuhler/Matthews, arXiv:1203.5428v2 §2及附录 | A/B/O和对称分裂定义；不支持“非对称自然错误”或“保留BAB即万能”。本轮OU半群是固定q线性投影的直接推导，而非假称论文已给本批量API |
| 原任务保存的GROMACS2024.4 update.cpp与coupling.cpp | 只读原始源：SD双阶段与C-rescale速度反缩放不同于本reference；没有GROMACS执行声明。源文件/hash与具体行将在最终清单绑定 |
| 安装LAMMPS29Aug2024 | 原生langevin是不同随机离散，nve/rattle可比确定性组件；NPT对照采用独立MC和LAMMPS能量，不能冒充原生SCR动力学 |

新推导：固定分数分子中心、内部坐标、物理切向速度，目标V因子显式指定nu=G或G−1。分子缩放不改约束Gram，Pb=[nu*kT+trWmol/3]/V。nu不是温度DOF/3。full模式即使动量总和为零仍保留选择的配置整体平移积分权重；quotient模式是显式删除该权重的另一目标。

OU合并推导：同q的P²=P，且c为标量，P M^-1 P^T是固定协方差。两次时长h/2更新的噪声为sqrt(1−a²)P M^-1/2(aR1+R2)，合成标准高斯后为sqrt(1−a^4)P M^-1/2 R。只在相邻半步间q/T/gamma/投影不变时成立；输出物理速度、初末半步与restart相位必须闭合。

风险推导：xnew给定当前state为N(mu,sigma²)，xmin=sqrt(Vmin)，LJ等比例盒下Vmin=V*(2rc/minH)^3。P(xnew<=xmin)=Phi((xmin−mu)/sigma)，用erfc/erfcx稳定求log尾。只量化负根/cutoff单步条件风险，不含随机未来路径、精度丢失或SHAKE分支失败。

访问原文：https://arxiv.org/html/1006.4914 、https://arxiv.org/html/2006.09250 、https://arxiv.org/html/1203.5428v2 。数学依据来自原始MathML及独立推导；不依赖自动reader中丢失的公式。

补充直接推导（当前固定参数Markov核，不冒充文献原话）：记分布右作用的A=OQ、B=Ohalf Q Ohalf。若μA=μ，则(μOhalf)B=μOQOhalf=μOhalf，所以μOhalf是B的不变分布。Ohalf只改v，因此两者配置q/H边缘相同；动量及q/v联合边缘不必相同。该关系需要相同Q、OU半群、固定参数、已存在相关不变分布；fatal退出有生存条件化时不能直接声称全局稳态存在。它解释了为什么本任务内单双半布局没有自动带来构型精度收益，不免除实际组合、动能和有限采样检查，也不等于BAOAB与本方案相同。

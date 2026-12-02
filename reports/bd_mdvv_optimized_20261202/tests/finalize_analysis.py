"""Render factual tables from already inspected numerical result files."""
from pathlib import Path
import json,math
r=Path(__file__).resolve().parents[1];out=r/'evidence/octave'
load=lambda name:json.loads((out/name).read_text())
a=load('revision-analysis-T240.json');b=load('candidate-analysis-T240.json');bench=load('benchmark-revision.json');summary=load('final-summary.json')
assert a['all_pass'] and b['all_pass']
lines=['# 最终数值表','', '本表由当前JSON结果生成；均值±SE，偏差上界为近似|差|+2SE，完整条件见verification.md。','','## 八组合主方案','', '|组合|V均值±SE|U均值±SE|K均值±SE|主比较偏差上界/限额|通过|','|---|---|---|---|---|---|']
for e in a['cases']:
    m,s=e['md']['mean'],e['md']['se'];bounds=e['approx95_bias_bounds'];limits=e['precision_limits']
    if isinstance(bounds,(float,int)):bounds=[bounds];limits=[limits]
    lines.append(f"|{e['name']}|{m[0]:.4f}±{s[0]:.4f}|{m[1]:.6f}±{s[1]:.6f}|{m[2]:.4f}±{s[2]:.4f}|"+', '.join(f'{x:.5g}/{y:.5g}' for x,y in zip(bounds,limits))+f"|{e['pass']}|")
lines+=['','## 三原子共享约束+COM+NPT','',f"每步长3seed，sample物理时间{a['triatomic_duration']}，h按表。",'', '|h|V±SE|z²±SE|z⁴±SE|V偏差上界/限额|角矩偏差上界|K偏差上界/限额|通过|','|---|---|---|---|---|---|---|---|']
for e in a['triatomic']:
    m,s=e['md']['mean'],e['md']['se'];bounds=e['approx95_bias_bounds'];limits=e['precision_limits']
    lines.append(f"|{e['h']}|{m[0]:.4f}±{s[0]:.4f}|{m[3]:.6f}±{s[3]:.6f}|{m[4]:.6f}±{s[4]:.6f}|{bounds[0]:.5g}/{limits[0]:.5g}|{bounds[2]:.5g}, {bounds[3]:.5g}|{e['kinetic_bound']:.5g}/{e['kinetic_limit']:.5g}|{e['pass']}|")
ref=a['triatomic'][0]['reference'];lines+=['',f"独立MC参考：V={ref['mean'][0]:.5f}±{ref['se'][0]:.5f}，z²={ref['mean'][2]:.6f}±{ref['se'][2]:.6f}，z⁴={ref['mean'][3]:.6f}±{ref['se'][3]:.6f}。",'', '## 公平候选成本','', '1000步，每10步返回完整物理v，5次轮换；单线程串行参考，seconds中位数[min,max]。显式twohalf与merged通过固定q半群保持同一核，端点输出相同；主方案和merged均完整八组合达到同一冻结均值精度预算。','','|组合|boundary|twohalf|merged|merged相对boundary时间变化|','|---|---|---|---|---|']
raw=bench['raw_seconds']
for i,label in enumerate(bench['labels']):
    med=bench['median_seconds'][i];cells=[]
    for j in range(3):
        vals=[raw[k][i][j] for k in range(5)];cells.append(f'{med[j]:.4f} [{min(vals):.4f},{max(vals):.4f}]')
    lines.append('|'+label+'|'+'|'.join(cells)+f'|{100*(med[2]/med[0]-1):+.2f}%|')
lines+=['','成本估计：boundary/twohalf/merged每1000步分别1000/2000/1100次OU，力调用普通1000、NPT2000。差别接近timing范围时不宣称显著速度排名。','','## 工程对照','', '|fixture|旧中位数[s]|新中位数[s]|中位数耗时降低|','|---|---|---|---|']
for label,x,y,z in zip(['N16独立二聚体','N41/E40共享链','N128自由粒子'],summary['old']['median'],summary['new']['median'],summary['relative_reduction']):lines.append(f'|{label}|{x:.5f}|{y:.5f}|{100*z:.2f}%|')
lines+=['','同输入/零总动量quotient目标，100步预热和1000步实际传播，5轮独立Octave进程交替。优化前condest40行小矩阵退化的原始时间另存在engineering-before-fix.json，不掩盖该反例。最终阈值<=128使用LAPACK，较大保留稀疏；不是生产吞吐结论。']
(r/'results-tables.md').write_text('\n'.join(lines)+'\n')
# Risk scope aggregates observed conditional hazards only.
diags=summary['trajectory_diagnostics'];maxrisk=max((x['diagnostics']['largest_sampled_log_proposal_risk'] for x in diags if x['diagnostics']['largest_sampled_log_proposal_risk'] is not None),default=-math.inf)
metrics={'primary_all8_pass':a['all_pass'],'candidate_all8_pass':b['all_pass'],'triatomic_duration':a['triatomic_duration'],'max_triatomic_volume_bound':max(e['approx95_bias_bounds'][0] for e in a['triatomic']),'max_triatomic_angle_bound':max(max(e['approx95_bias_bounds'][2:]) for e in a['triatomic']),'largest_recorded_log_conditional_risk':maxrisk,'largest_recorded_conditional_risk':math.exp(maxrisk),'risk_scope':'recorded states only, no future cumulative or invariant proof','engineering_relative_time_reductions':summary['relative_reduction'],'result_table':'results-tables.md'}
groups={}
for e in diags:
    name=e['file'];v=e['diagnostics']['largest_sampled_log_proposal_risk']
    if v is None:continue
    key='triatomic-h'+name.split('-h')[1].split('-r')[0] if name.startswith('triatomic') else ('candidate8' if name.startswith('merged') else 'primary8')
    groups[key]=max(groups.get(key,-math.inf),v)
metrics['largest_recorded_risk_by_fixture']={k:{'log_probability':v,'probability':math.exp(v)} for k,v in groups.items()}
(out/'delivery-metrics.json').write_text(json.dumps(metrics,indent=2)+'\n')
print(json.dumps(metrics,indent=2))

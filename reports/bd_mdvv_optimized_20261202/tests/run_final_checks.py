"""Final direct-code and result checks, exact commands/exit codes persisted."""
from pathlib import Path
import subprocess,json,time,os
root=Path(__file__).resolve().parents[1]
out=root/'evidence/octave'
base=f"addpath('{root}/matlab');addpath('{root}/tests');"
jobs=[
('modules-final',base+'test_revision();test_modules();test_numeric_boundary();test_sparse_large();'),
('final-reanalysis',base+"analyze_revision(240,'boundary',480);analyze_revision(240,'merged');audit_sampling(240,'boundary');audit_sampling(240,'merged');supplement_statistics(240,480,'boundary');supplement_statistics(240,480,'merged');check_secondary_mixing(240,'boundary');check_secondary_mixing(240,'merged');"),
('final-source-replay',base+'test_final_replay();final_summary();compare_current_native();')]
ledger=[]
for name,code in jobs:
    cmd=['octave-cli','--quiet','--eval',code];start=time.time()
    with (out/(name+'.log')).open('w') as f:r=subprocess.run(cmd,stdout=f,stderr=subprocess.STDOUT)
    row={'job':name,'command':cmd,'exit_code':r.returncode,'seconds':time.time()-start,'log':str((out/(name+'.log')).relative_to(root))};ledger.append(row)
    (root/'evidence/final-execution-status.json').write_text(json.dumps(ledger,indent=2)+'\n')
    print(row,flush=True)
    assert r.returncode==0,row
for fn in ['revision-analysis-T240.json','candidate-analysis-T240.json','revision-supplement.json','candidate-supplement.json']:
    assert json.loads((out/fn).read_text())['all_pass'],fn
print('FINAL_NUMERICAL_CHECKS_COMPLETE',flush=True)

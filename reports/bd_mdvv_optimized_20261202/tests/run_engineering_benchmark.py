"""Alternating old/new isolated Octave processes; all writes in revision."""
from pathlib import Path
import subprocess, json, time, hashlib
root=Path(__file__).resolve().parents[1]
out=root/'evidence/octave'
archive=out/'pre-hybrid-timing';archive.mkdir(exist_ok=True)
for p in out.glob('engineering-*-repeat*'):
    if p.name.startswith(('engineering-old-repeat','engineering-new-repeat')):p.rename(archive/p.name)
if (out/'engineering-execution.json').exists():(out/'engineering-execution.json').rename(archive/'engineering-execution.json')
rows=[]
for rep in range(1,6):
    for version in (['old','new'] if rep%2 else ['new','old']):
        cmd=['octave-cli','--quiet','--eval',f"addpath('{root}/tests');engineering_version('{version}',true,{rep});"]
        start=time.time()
        with (out/f'engineering-{version}-repeat{rep}.log').open('w') as f:
            r=subprocess.run(cmd,stdout=f,stderr=subprocess.STDOUT)
        rows.append({'repeat':rep,'version':version,'command':cmd,'exit':r.returncode,'wall_seconds':time.time()-start})
        print(rows[-1],flush=True)
        assert r.returncode==0
(out/'engineering-execution.json').write_text(json.dumps(rows,indent=2)+'\n')

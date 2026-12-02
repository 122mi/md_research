"""Read-only evidence and report audit. Does not decide scientific truth."""
from pathlib import Path
import hashlib,json,re
ROOT=Path(__file__).resolve().parents[1]

def digest(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda:f.read(1<<20),b''):h.update(b)
    return {'sha256':h.hexdigest(),'bytes':p.stat().st_size}

def main():
    old=json.loads((ROOT/'evidence/baseline-freeze.json').read_text())
    base=Path(old['root'])
    now={str(p.relative_to(base)):digest(p) for p in sorted(base.rglob('*')) if p.is_file()}
    changes=[k for k in sorted(set(old['files'])|set(now)) if old['files'].get(k)!=now.get(k)]
    integrity={'root':str(base),'initial_files':len(old['files']),'final_files':len(now),'changed_added_removed':changes,'all_bytes_unchanged':not changes}
    (ROOT/'evidence/baseline-integrity.json').write_text(json.dumps(integrity,indent=2)+'\n')
    assert not changes,changes
    broken=[]
    for p in ROOT.glob('*.md'):
        for target in re.findall(r'\]\(([^)]+)\)',p.read_text()):
            if '://' in target or target.startswith('#'):continue
            target=target.strip('<>').split('#')[0]
            if target and not (p.parent/target).exists():broken.append([p.name,target])
    assert not broken,broken
    expected=['solution-report.md','preprocessing.md','verification.md','scope.md','requirements.md','design.md','module-selection.md','module-flow.md','decisions.md','literature-review.md','revision-notes.md','self-check.json']
    assert all((ROOT/p).is_file() for p in expected)
    core={p.name:digest(p) for p in sorted((ROOT/'matlab').glob('*.m'))}
    assert len(core)==16
    for item in ['revision-analysis-T240.json','candidate-analysis-T240.json']:
        a=json.loads((ROOT/'evidence/octave'/item).read_text());assert a['all_pass'],item
        assert len(a['cases'])==8
        if item.startswith('revision'):assert len(a['triatomic'])==3
    for item in ['revision-supplement.json','candidate-supplement.json']:
        assert json.loads((ROOT/'evidence/octave'/item).read_text())['all_pass'],item
    replay=json.loads((ROOT/'evidence/octave/final-source-replay.json').read_text());assert replay['count']>=57
    audit={'old_tree_integrity':integrity,'broken_report_links':broken,'core_modules':core,'required_artifacts':expected,'ensemble_analyses_pass':True,'source_replay_cases':replay['count'],'interpretation':'file/hash/result structure audit, not independent scientific peer approval'}
    (ROOT/'evidence/delivery-audit.json').write_text(json.dumps(audit,indent=2)+'\n')
    files={str(p.relative_to(ROOT)):digest(p) for p in sorted(ROOT.rglob('*')) if p.is_file() and p.name not in {'manifest.json'} and '__pycache__' not in p.parts}
    refs=base/'evidence/lammps';selected=['component.final','component.log','deterministic.final','deterministic.continued','deterministic.restarted','fixtures.json','free-msd.stats','harmonic.stats','triatomic-comparison.json','triatomic.lmp','triatomic.data','triatomic.log','triatomic.dump']
    selected+=[f'combo_C{C}_COM{COM}_NPT0.stats' for C in (0,1) for COM in (0,1)]
    external={str((refs/name).relative_to(ROOT.parents[1])):digest(refs/name) for name in selected}
    for name in ['gromacs-v2024.4-coupling.cpp','gromacs-v2024.4-update.cpp']:
        p=base/'evidence/sources'/name;external[str(p.relative_to(ROOT.parents[1]))]=digest(p)
    manifest={'root':str(ROOT),'files':files,'readonly_references_project_relative':external,'core_modules':len(core),'old_tree_files':len(now),'excluded_self':'manifest.json','note':'hashes bind provenance; read verification for scientific limits'}
    (ROOT/'evidence/manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    print(json.dumps({'old_files_unchanged':len(now),'manifest_files':len(files),'reference_files':len(external),'broken_links':broken,'core_modules':len(core)},indent=2))
if __name__=='__main__':main()

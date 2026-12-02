"""Independent rigid equilibrium MC; separate energy implementation checked by LAMMPS.

No delivered integrator/force routine is imported. Triatomic proposals use
two uniform bond directions and the exact sqrt(det mass-Gram) density.
"""
from pathlib import Path
import argparse
import hashlib
import json
import math
import time
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'evidence' / 'lammps'


def fixture(kind, constrained):
    centers = np.array([[1.1+2.2*i, 1.1+2.2*j, 1.1+2.2*k]
                        for i in range(2) for j in range(2) for k in range(2)])
    if kind == 'triatomic':
        centers = centers[[0, 3, 4, 7]]
        q = (centers[:, None, :] + [[-.4, 0, 0], [0, 0, 0], [0, .4, 0]]).reshape(-1, 3)
        mass = np.tile([1., .2, 1.], 4)
        mol = np.repeat(np.arange(4), 3)
        bonds = [(3*g, 3*g+1) for g in range(4)] + [(3*g+1, 3*g+2) for g in range(4)]
        return q, mass, mol, bonds, .1, .3, .6
    if constrained:
        q = (centers[:, None, :] + [[-.2, 0, 0], [.2, 0, 0]]).reshape(-1, 3)
        return q, np.ones(16), np.repeat(np.arange(8), 2), [(2*g, 2*g+1) for g in range(8)], .3, .5, 1.
    return centers, np.ones(8), np.arange(8), [], .3, .5, 1.


class Model:
    def __init__(self, kind, constrained):
        self.kind = kind
        self.q, self.mass, self.mol, self.bonds, self.eps, self.sigma, self.rc = fixture(kind, constrained)
        self.G = int(self.mol.max()+1)
        self.groups = [np.flatnonzero(self.mol == g) for g in range(self.G)]
        ii, jj = np.triu_indices(len(self.q), 1)
        exclude = {tuple(sorted(b)) for b in self.bonds}
        keep = np.array([(int(i), int(j)) not in exclude for i, j in zip(ii, jj)])
        self.i, self.j = ii[keep], jj[keep]
        self.cut_shift = 4*self.eps*((self.sigma/self.rc)**12-(self.sigma/self.rc)**6)

    def centers(self, q):
        return np.array([np.average(q[ix], axis=0, weights=self.mass[ix]) for ix in self.groups])

    def energy(self, q, H):
        r = q[self.i]-q[self.j]
        r -= np.rint(r/H)*H
        r2 = np.einsum('ij,ij->i', r, r)
        if np.any(r2 == 0):
            return math.inf
        s6 = (self.sigma**2/r2[r2 < self.rc**2])**3
        return float(np.sum(4*self.eps*(s6*s6-s6)-self.cut_shift))

    def moments(self, q):
        if self.kind != 'triatomic':
            return 0., 0.
        a, b = q[::3]-q[1::3], q[2::3]-q[1::3]
        z = np.einsum('ij,ij->i', a, b)/.16
        return float(np.mean(z*z)), float(np.mean(z**4))

    def log_measure(self, q):
        if self.kind != 'triatomic':
            return 0.
        a, b = q[::3]-q[1::3], q[2::3]-q[1::3]
        z = np.einsum('ij,ij->i', a, b)/.16
        return float(.5*np.log(36-25*z*z).sum())


def lammps_component_check(model, output):
    from lammps import lammps
    import ctypes
    q = model.q.copy()
    data = output.with_suffix('.data')
    atoms = '\n'.join(f'{i+1} {model.mol[i]+1} {i+1} '+ ' '.join(f'{v:.17g}' for v in q[i]) for i in range(len(q)))
    masses = '\n'.join(f'{i+1} {m:.17g}' for i, m in enumerate(model.mass))
    bonds = '\n'.join(f'{k+1} 1 {i+1} {j+1}' for k, (i, j) in enumerate(model.bonds))
    text = f'Independent energy check\n\n{len(q)} atoms\n{len(model.bonds)} bonds\n\n{len(q)} atom types\n1 bond types\n\n0 4.4 xlo xhi\n0 4.4 ylo yhi\n0 4.4 zlo zhi\n\nMasses\n\n{masses}\n\nAtoms # molecular\n\n{atoms}\n'
    if model.bonds:
        text += '\nBonds\n\n'+bonds+'\n'
    data.write_text(text)
    L = lammps(cmdargs=['-screen', 'none', '-log', str(output.with_suffix('.log'))])
    L.commands_string(f'''units lj
atom_style molecular
boundary p p p
read_data {data}
bond_style harmonic
bond_coeff 1 0 .4
special_bonds lj 0 1 1
pair_style lj/cut {model.rc}
pair_coeff * * {model.eps} {model.sigma} {model.rc}
pair_modify shift yes
neighbor .2 nsq
neigh_modify every 1 delay 0 check yes
thermo_style custom step pe
thermo_modify norm no
''')
    rng = np.random.default_rng(79001)
    error = 0.
    for k in range(100):
        # Translations and a changing box test images and exclusions independently.
        H = np.full(3, 3.5 + k*.02)
        trial = q.copy()
        for ix in model.groups:
            trial[ix] += rng.uniform(-1, 1, 3)
        L.command(f'change_box all x final 0 {H[0]:.17g} y final 0 {H[1]:.17g} z final 0 {H[2]:.17g} units box')
        xyz = np.ascontiguousarray(trial - np.floor(trial/H)*H, dtype=np.float64)
        L.scatter_atoms('x', 1, 3, xyz.ctypes.data_as(ctypes.POINTER(ctypes.c_double)))
        L.command('run 0 pre yes post no')
        a, b = model.energy(trial, H), L.get_thermo('pe')
        error = max(error, abs(a-b)/max(1., abs(a), abs(b)))
    version = L.version()
    L.close()
    assert error < 1e-10, error
    return {'samples': 100, 'max_scaled_energy_error': error, 'version': version,
            'role': 'Independent MC energy component check; no dynamics copied'}


def run(args):
    model = Model(args.kind, args.C)
    label = f'mc-{args.kind}-C{args.C}-COM{args.COM}-r{args.rep}-n{args.steps}'
    prefix = OUT / label
    assert not prefix.with_suffix('.stats').exists(), label
    source = hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
    component = lammps_component_check(model, OUT / f'component-{args.kind}-C{args.C}') if args.check else None
    seed = 91000 + 100*args.C + 10*args.COM + args.rep*1000 + (5000 if args.kind == 'triatomic' else 0)
    rng = np.random.default_rng(seed)
    q, H = model.q.copy(), np.full(3, 4.4)
    if args.COM:
        q -= np.average(q, axis=0, weights=model.mass)
    U, logw = model.energy(q, H), model.log_measure(q)
    samples, accepted, attempts = [], np.zeros(3, int), np.zeros(3, int)
    domain_reject = 0
    warm = 20000
    start = time.time()
    for step in range(warm + args.steps):
        typ = int(rng.integers(3 if len(model.bonds) else 2))
        trial, Ht, dlog = q.copy(), H.copy(), 0.
        if typ == 0:
            ix = model.groups[int(rng.integers(model.G))]
            trial[ix] += rng.uniform(-.75, .75, 3)
            if args.COM:
                trial -= np.average(trial, axis=0, weights=model.mass)
        elif typ == 1:
            dlog = float(rng.uniform(-.3, .3))
            scale = math.exp(dlog/3)
            Ht *= scale
            trial += (scale-1)*model.centers(q)[model.mol]
        else:
            ix = model.groups[int(rng.integers(model.G))]
            center = np.average(q[ix], axis=0, weights=model.mass[ix])
            directions = rng.normal(size=(2 if model.kind == 'triatomic' else 1, 3))
            directions /= np.linalg.norm(directions, axis=1)[:, None]
            if model.kind == 'triatomic':
                internal = np.vstack([.4*directions[0], np.zeros(3), .4*directions[1]])
            else:
                internal = np.vstack([-.2*directions[0], .2*directions[0]])
            internal -= np.average(internal, axis=0, weights=model.mass[ix])
            trial[ix] = center + internal
        attempts[typ] += 1
        if Ht.min() <= 2*model.rc:
            domain_reject += 1
        else:
            Ut, wt = model.energy(trial, Ht), model.log_measure(trial)
            # Both configuration targets here explicitly retain full translation weight.
            loga = -(Ut-U)-.1*(np.prod(Ht)-np.prod(H))+(model.G+1)*dlog+wt-logw
            if math.log(rng.random()) < loga:
                q, H, U, logw = trial, Ht, Ut, wt
                accepted[typ] += 1
        if step >= warm and (step-warm) % 10 == 0:
            samples.append([np.prod(H), U, *model.moments(q)])
        if step % 100000 == 0:
            print(label, step, 'elapsed', time.time()-start, flush=True)
    np.savetxt(prefix.with_suffix('.stats'), samples, header='V U z2 z4')
    result = {'kind': args.kind, 'C': args.C, 'COM': args.COM, 'rep': args.rep,
              'seed': seed, 'steps': args.steps, 'warm': warm, 'rows': len(samples),
              'domain_rejections': domain_reject, 'min_volume': float(np.min(np.array(samples)[:, 0])),
              'accepted': accepted.tolist(), 'attempts': attempts.tolist(),
              'elapsed': time.time()-start, 'source_hash': source, 'component': component,
              'measure': 'full V^G, physical momentum integrated independently',
              'domain': f'min(H)>2rc={2*model.rc}',
              'reference_role': 'independent Metropolis; LJ independently implemented and checked by native LAMMPS'}
    assert source == hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
    prefix.with_suffix('.json').write_text(json.dumps(result, indent=2)+'\n')
    print('COMPLETE', label, result, flush=True)


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('--kind', choices=['combo', 'triatomic'], default='combo')
    p.add_argument('--C', type=int, default=0)
    p.add_argument('--COM', type=int, default=0)
    p.add_argument('--rep', type=int, default=1)
    p.add_argument('--steps', type=int, default=1000000)
    p.add_argument('--check', action='store_true')
    run(p.parse_args())

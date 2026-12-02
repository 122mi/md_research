"""Independent verification of triatomic MC rigid metric against direct Gram."""
from pathlib import Path
import json
import numpy as np
from independent_mc import Model
m=Model('triatomic',1)
rng=np.random.default_rng(97421)
max_error=0.
for k in range(1000):
    q=m.q.copy()
    for ix in m.groups:
        a=rng.normal(size=(2,3));a/=np.linalg.norm(a,axis=1)[:,None]
        q[ix]=np.vstack([.4*a[0],np.zeros(3),.4*a[1]])
    J=np.zeros((8,36))
    for row,(i,j) in enumerate(m.bonds):
        J[row,3*i:3*i+3]=q[i]-q[j];J[row,3*j:3*j+3]=q[j]-q[i]
    sign,ld=np.linalg.slogdet((J/np.repeat(m.mass,3))@J.T)
    expected=.5*ld-8*np.log(.16)/2
    max_error=max(max_error,abs(expected-m.log_measure(q)))
assert max_error<1e-12,max_error
# Uniform directions give uniform cosine. Independent rejection produces sqrt Gram.
z=rng.uniform(-1,1,1000000);w=np.sqrt(36-25*z*z);z=z[rng.random(len(z))<w/6]
x,weights=np.polynomial.legendre.leggauss(200);rho=np.sqrt(36-25*x*x)
ref=np.array([np.sum(weights*rho*x**j)/np.sum(weights*rho) for j in (2,4)])
meas=np.array([np.mean(z**j) for j in (2,4)]);se=np.array([np.std(z**j,ddof=1)/np.sqrt(len(z)) for j in (2,4)])
score=abs(meas-ref)/se;assert np.max(score)<5
result={'direct_mass_gram_log_error':max_error,'independent_angle_draws':len(z),'analytic_moments':ref.tolist(),'measured_moments':meas.tolist(),'SE':se.tolist(),'z_scores':score.tolist(),'scope':'independent rigid metric; interacting angle target additionally includes exp(-U)'}
Path(__file__).resolve().parents[1].joinpath('evidence/lammps/mc-measure-check.json').write_text(json.dumps(result,indent=2)+'\n')
print(result)

---
name: bd-implementation
description: Implement an approved Brownian Dynamics design in the existing MD code while preserving state ordering, interfaces, and traceability to requirements.
---

# BD Implementation

Implement against reviewed requirements, candidate deltas, design, module-flow and preprocessing specification. The [workflow](../../../agent_harness/WORKFLOW.md) defines the delivery and acceptance contract.

- Read target code/build/tests and preserve unrelated changes. Reuse valid routines and interfaces; scope modifications to required behavior. Necessary splitting/reordering is allowed when documented; do not replace the physical model for implementation convenience.
- Default delivery is reusable MATLAB-compatible `.m` module code, with an Octave driver directly calling those files. Python may orchestrate/reference but cannot substitute for delivered code or certify a port. Report MathWorks execution separately.
- Give each selected module a reusable implementation unit, or document why tightly coupled modules share one. Maintain requirement→catalog row→API→source→test→full-flow evidence. Excluded modules are not silently implemented as stubs or implied present.
- Keep state, units, force/stress callbacks, stochastic increments and cross-substep correlations explicit. Correctly schedule recomputation after coordinate/box changes; test with a position-dependent force, not only free particles or precomputed constant forces.
- Implement input validation and representative runnable cases from `preprocessing.md`; verify parameter/type/group mapping and the distinct unit/control/physical/hardware scaling obligations. An unspecified hardware format remains an adapter gap, not an invented constant.
- Add focused behavior/invariant checks while implementing, then use actual build/lint/regression tools when present. Missing production source means standalone reference modules plus a contract; do not claim engine integration or production performance.
- Synchronize algorithm report, preprocessing and code inventories (updates/terms, parameters, units, states, RNG and cadence). A source/equation/order/parameter/tolerance change makes affected evidence stale. Execute changed modules, dependencies and complete combinations with final hashes before reporting a current verified result.
- A successful custom reference or patched LAMMPS run does not repair the delivered algorithm. Keep tool construction independent from scientific conclusions; finish with `md-validation` and the delivery self-check.

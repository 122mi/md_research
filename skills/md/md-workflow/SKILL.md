---
name: md-workflow
description: Integrate or review MD algorithm modules and time-step ordering, especially Brownian Dynamics in the existing md-vv flow.
---

# MD Workflow Integration

Use the [workflow](../../../agent_harness/WORKFLOW.md) to compose a justified, complete loop.

For the current repeated BD/md-vv task, directly read all four originals in full before module/candidate mapping: [learning/v2+v3/v2+v3suggestion.md](../../../learning/v2+v3/v2+v3suggestion.md), [learning/v2+v3/v2report.md](../../../learning/v2+v3/v2report.md), [learning/v2+v3/v3report.md](../../../learning/v2+v3/v3report.md), and [learning/error.md](../../../learning/error.md). Re-read after a new session or context recovery before renewed design decisions. Use file/line/section citations for requirement provenance; no separate experience summary is required and memory/context summaries cannot replace the originals. Distinguish actual expert replies from questions and report claims; historical recommendations/PASS do not certify a current loop.

- Check propagation ownership against confirmed user sources before mapping modules. For the current repeated task see [task context](../../../agent_harness/BD_MD_VV_CONTEXT.md): q/v remain physical states and md-vv owns their propagation. A position-only EM loop with diagnostic velocities does not meet that requirement; module selection cannot erase it. Necessary node changes remain allowed with scientific and engineering justification.

- Treat `md算法计算流程.md` as an existing architecture baseline **and** selectable module catalog. Preserve row IDs, record every inclusion/exclusion in `module-selection.md`, and compute dependency closure. Rows 0/18 are boundaries. A task may use fewer nodes, or require inserted/split/reordered nodes; do not preserve all nodes as no-ops to imply compatibility.
- Reuse valid production interfaces where possible. Do not refactor unrelated flow, and do not keep a scientifically wrong update just to preserve order. Compare concrete change inventories before selecting a candidate, not after implementing a favorite method.
- Write `module-flow.md`: initialization and loop boundaries; each selected module/API with requirement, inputs/outputs, units/time level, state mutations, preconditions, failure behavior, producers/consumers, code path and test ID. Give a final ordered sequence with only actual selected work and required support.
- Define named candidate variants as actual modules/substeps. For mathematical operator splitting define operators and durations separately. Record changed/inserted/deleted/split/reordered nodes, call counts for force/stress/neighbor/constraints, RNG consumption, state/interface and implementation/runtime/verification complexity. Labels or symmetry alone do not decide correctness.
- At every state mutation identify invalidated force, virial, kinetic tensor, box inverse/volume, images, neighbor/decomposition data and constraint state. Give the responsible refresh before next use. A caller supplying a new-force array must establish it was evaluated at the updated coordinates/box.
- Resolve constraints, pressure, COM and stochastic update jointly. Include full virial/off-diagonal kinetic dependencies, supported pressure/Deform combinations, PBC-aware topology, stochastic covariance and physical targets. Explicitly map MTS fast/slow forces and update frequencies; names respa1/2 alone establish only the documented two-stage skeleton.
- Synchronize the flow with preprocessing fields, actual source and tests; preserve MATLAB/direct-Octave/LAMMPS evidence requirements. If no production API exists, distinguish algorithm reference execution from an unverified production adapter.
- When equations, order, constraints, COM, pressure or ownership change, mark affected evidence stale and rerun modules, downstream dependencies and supported combinations. Report actual results through `md-validation` and `bd-report`.

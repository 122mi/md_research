# Evidence-led MD Algorithm Workflow

## Scope and learning entry point

For new MD/BD features, read `AGENTS.md`, the request, relevant memory and actual code/tests. Use these four originals directly as the expert-feedback and historical-report entry point:

- [learning/v2+v3/v2+v3suggestion.md](../learning/v2+v3/v2+v3suggestion.md)
- [learning/v2+v3/v2report.md](../learning/v2+v3/v2report.md)
- [learning/v2+v3/v3report.md](../learning/v2+v3/v3report.md)
- [learning/error.md](../learning/error.md)

**Mandatory original-source read for the current repeated BD/md-vv task:** directly read all four files in full before framing research, drafting requirements, interpreting the model or comparing candidates. No separate experience summary is required; memory, conversation summaries and the task-context sheet cannot replace the originals. Distinguish actual expert replies, questions/interpretations and historical report claims. Historical reports, embedded code and PASS claims are research inputs, not current evidence. In `scope.md` / `requirements.md`, record a source-to-requirement table: original file/passage and line/section, confirmed / inferred / open, applicable boundary, and effect on candidate eligibility. If a source is missing or unreadable, record the gap and do not freeze affected decisions.

For narrow documentation/tool changes, apply only relevant phases and say why numerical research/simulation is unnecessary. A full scientific feature needs research, requirements, candidate selection, design, implementation, verification and reporting.

## Physical goal and minimal change

Before model selection, audit **requirement fidelity** against explicit user decisions and their source passages. For the current repeated BD/md-vv task, use [confirmed task context](BD_MD_VV_CONTEXT.md): physical q/v and underdamped Langevin are already confirmed. Historical PASS/code must be revalidated; confirmed requirements must be inherited. Deleting an implementation does not reset requirements. Never promote an agent inference or a generic term definition into an explicit user instruction. This fidelity check precedes candidate review and must be repeated before implementation and completion; mutually consistent documents/tests for the wrong model still fail.

The mandatory four-source read above precedes this audit: check model, q/v propagation, thermostat, constraint/COM and pressure ownership against applicable original passages, including `learning/error.md`. A conflicting candidate is ineligible unless a later explicit user decision supersedes the requirement. Reading feedback or inheriting an engineering direction does not approve a concrete numerical scheme.

1. Record the user's physical objective separately from the integration API. Define BD/LD by equations, physical state and observables. An `md-vv` API does not authorize substituting inertial Langevin for overdamped BD; the word Brownian alone does not authorize discarding an agreed velocity-based physical model. Resolve from explicit instructions and context first; ask only if a remaining ambiguity changes the physical goal.
2. `md算法计算流程.md` is the **existing architecture baseline and a candidate module catalog**. Rows 0/18 are loop boundaries, 1–17 candidate operations. Review every row, preserve IDs, and compose the justified subset plus supporting dependencies. Do not copy all nodes or add no-ops merely to preserve a count.
3. Minimal change means the least costly **scientifically valid** realization of the actual requirement. Prefer reuse of valid modules and interfaces. Permit insertion, removal, splitting, replacement and reordering when necessary; justify each. Never preserve a wrong stochastic algorithm to fit the loop. Unrelated baseline redesign belongs in a separate work item.
4. Before freezing a recommendation, give each feasible candidate a concrete loop mapping and change inventory: coordinate/velocity ownership; changed/added/removed/split/reordered nodes; API/state; force/stress/neighbor/constraint calls; RNG draws; restart/parallel synchronization; implementation, runtime and validation costs. Compare complete compatible schemes, separating model, integrator and barostat candidates.
5. Define mathematical operators and substep durations before using splitting arguments. ABAB/OBAB labels without definitions are unresolved labels, not modules or algorithms. Non-symmetry, an extra projection, or splitting a drift is not an automatic rejection. Tie adoption/rejection to a required observable, a source/derivation or a reproducible counterexample. Exact OU is a subproblem property, not proof of an exact full flow; free-particle properties do not certify constrained NPT sampling.
6. Among feasible candidates, compare trade-offs at the same physical goal and accuracy. Avoid an invented universal score/weighting. Justify added complexity by an acceptance-relevant benefit. Distinguish estimated call costs from measured performance; do not claim production speed from standalone timings.

## Delivery contract

Project BD/md-vv reference work defaults to reusable **MATLAB `.m` modules**, executed directly in **Octave**, with matched **LAMMPS** comparisons for each selected module and the full supported combinations. A later explicit instruction overrides defaults. Python may orchestrate or provide supporting analysis; its execution does not validate an unexecuted MATLAB port. Report separately whether MathWorks MATLAB ran.

Deliver three coordinated views:

- `solution-report.md`: algorithm research and current design/implementation report, using four main parts: 需求背景、算法原理、算法实现、算法验证.
- `preprocessing.md`: standalone preprocessing **specification**, including parameters, assignment of types/groups, control/input/output formats, source provenance, units/scaling, validation and a runnable example. This does not automatically require a new general-purpose preprocessing program; existing readers may be reused through explicit contracts.
- Actual MATLAB source and tests, linked from both documents. With no production source, deliver reference modules and an adapter contract; do not claim production integration.

Detailed requirements, literature, module maps, decisions and evidence stay under `reports/<task>/`. Templates live under `reports/templates/`. Keep one consistent algorithm baseline across the three views. The force-field profile requires complete energy/force terms and parameter coverage; an integrator profile requires SDE/discrete update, external conservative-force/virial contracts, and explicit test potentials. Do not invent an energy term for a thermostat or omit the force interface because the integrator adds no potential.

## Phases and gates

| Phase | Work / skills | Exit artifact and condition |
|---|---|---|
| 0. Intake and discovery | Read instructions, the four originals above in full, relevant memory, catalog, source/build/API/test conventions. Use [task input sheet](../reports/templates/task-input.md) to separate supplied facts, discoverable inputs, user objectives and agent-derived design. Record prior human decisions with source passages and actual scope; use current task context when applicable. | `scope.md`: verbatim goal, algorithm type, physical objective, q/v ownership, integration target, language/tools, hard limits vs preferences, missing inputs, confirmed/inferred/open provenance. Requirement fidelity must pass before selecting a model. |
| 1. Research | `bd-research`, `knowledge-research`, `web-research`: primary papers/manuals, local theory, competing definitions and counterevidence. | `literature-review.md`: source/page/equation, conditions, statement vs interpretation; no inherited PASS. |
| 2. Requirements | `bd-requirements`: observable acceptance, physical and software scope, supported combinations, uncertainty and performance targets. | `requirements.md`: agreed/inferred/open, requirement→module→acceptance trace; physical ambiguity resolved before affected design freezes. |
| 3. Candidate and module selection | `bd-algorithm`, `md-workflow`: feasible model/integrator/barostat combinations and explicit engineering deltas. | `module-selection.md`: every catalog row required/supporting dependency/optional/modified/replaced/excluded, reason for exclusion, dependency closure. Candidate comparison contains concrete mappings, costs and decision evidence. |
| 4. Algorithm and interface design | Define equations, units, time levels, ownership, stochastic state, constraint measure, box/PBC/COM interactions and recomputation. | `design.md`, `module-flow.md`, `preprocessing.md`: initialization, complete ordered loop, contracts, failure paths, parameter/scaling mappings. No core physical or interface fiction. |
| 5. Design review | Check scientific validity, requirement coverage, state freshness, dependency closure, source/API feasibility, validation independence, cost. | Recorded decision in `decisions.md`; recommend one suitable scheme when justified. Ordinary choices proceed autonomously. Ask only about unresolved user objectives or unavailable critical interfaces; do not turn a proposed expert gate into mandatory approval without user instruction. |
| 6. Implementation | `bd-implementation`: actual selected module code, focused tests, integration adapters. | Reusable sources, executable inputs; requirement→module→interface→code→test mapping. Research spikes stay labeled prototypes. |
| 7. Verification | `md-validation`: direct execution, independent analytic/statistical/convergence checks, matched references, interactions, equal-accuracy performance. | `verification.md` plus raw logs/manifests tied to current source/input hashes. All applicable required checks passed for final acceptance. |
| 8. Self-check and report | `bd-report`: apply [delivery checklist](DELIVERY_CHECKLIST.md), including all applicable items from original `learning/checklist.md`. | Three views consistent, `self-check.json`, concise four-part `solution-report.md`; exact code/evidence links and honest limits. Structural review readiness is separate from scientific/final acceptance. |

A design review checks a concrete, reviewable proposal. A request for expert selection in `learning/` is not evidence of expert approval. If a user explicitly requires a human selection gate, prepare the full candidate package first and wait at that gate; otherwise proceed within authorization.

When the user places selection before detailed design, end phase 3 with `selection_status: pending_human_selection` in task decisions and wait before freezing the phase-4 recommendation. Later development-entry gates, if explicitly requested, are separate and require actual interface evidence.

## State and preprocessing requirements

- Each module states inputs/outputs, units, mutability, time level, prerequisites, errors and producer/consumer dependencies. Position, velocity, box, force, virial, neighbor, image and RNG states must be consistent at each use and checkpoint boundary.
- Constraints require defined geometry/topology, target distribution, noise covariance and applicable metric/curvature treatment; distinguish rigid vs stiff-limit targets. Residuals alone establish geometry, not the ensemble. The designer derives ordinary measure choices; only conflicting user physical objectives need clarification.
- Pressure/box maps must define coordinate and momentum changes, measure/Jacobian and complete pressure/constraint virial conventions. COM changes global modes and covariance; PBC wrapping must preserve unwrapped paths and topology. Analyze overlaps, not isolated modules alone.
- Declare force ownership and refresh points for both halves, plus MTS fast/slow classification and frequency. Names `respa1/2` alone do not prove a nested r-RESPA implementation. Record actual source evidence or an explicit assumption.
- Preprocessing must separate (a) dimensional unit conversion, (b) algorithm control mapping, (c) physical calibration of friction/mobility/response and (d) hardware numerical scaling if requested. Every numerical value needs a source or derivation and scope. Do not infer an unknown platform scale, and do not exempt BD because it is not a force field.

## Tool routing and evidence

| Tool / skill | When to call tools | Required evidence / boundary |
|---|---|---|
| `knowledge-research` | Project theory, prior designs or numerical guidance is needed, normally phases 0–4. | Inventory `knowledge/references/common/` and targeted `MD_research/` or `ref/`; search narrow terms, then read matching original pages. Filename/snippet is discovery, not proof. |
| `web-research` + `freesearch` MCP | Uncertain/current methods, primary derivations, upstream interfaces or source gaps. | Fetch original source and record dated page/equation/commit. Use `websearch` fallback if needed. Never replace derivation or testing with snippets. |
| PDF tools | A relevant local PDF supplies evidence. | `freesearch.exec` → `doc.read` through configured `SEARCH_MCP_DOCUMENT_ROOT`, or `pdftotext -layout`. For scans use a configured OCR route; otherwise record unreadable pages. Verify mathematical symbols against the page image when extraction is uncertain. |
| Shell / actual code | Discover target, edit selected modules, build and run checks. | Source/build/test paths and logs; preserve unrelated changes. |
| Octave | Execute delivered `.m` and perform independent analysis. | Current sources, exact command, setup, seed/sample/estimator/tolerance/uncertainty and raw result. Python-output analysis does not certify MATLAB. |
| LAMMPS | Identified comparable component, discrete algorithm, ensemble or continuous-limit reference. | Match equations, units, timestep, constraints, boundary, ensemble and parameters; state comparison level. Same seed alone does not align RNG streams. |

`tools/search_knowledge.sh` is a retrieval helper; inspect its actual capabilities before claiming vector search, OCR or reranking. Environment smoke scripts are not included in this release; establish tool availability separately and do not treat it as algorithm validation.

## Validation, reference changes and acceptance

- Freeze applicable module/combination tests and performance goals before execution. Verify deterministic limits, noise covariance, equilibrium/dynamics, constraints, COM, PBC/image, pressure/volume distribution and state synchronization as implied by the model. Report inapplicable items with physical reasons.
- Reference missing capability is not a reference bug. A custom bridge copying the delivered update is not an independent integrator reference, even if LAMMPS supplies forces. Label which operations each program performs and what each result can establish. Native, custom and patched references keep distinct provenance. Never patch a reference or soften acceptance solely to obtain PASS.
- Establish a claimed reference defect independently; retain the failing case, version, patch/build/source hashes and independent checks of the correction. A successful reference repair does not close an unrelated design defect. Missing required LAMMPS equivalence remains an incomplete acceptance row until a scientifically justified comparison closes it.
- Failures are classified as model/design, implementation, input/units, reference or environment; diagnosis precedes remedy. A code/equation/order/parameter/criterion change marks affected evidence stale. Rerun affected modules, dependencies and complete combinations. No cherry-picked seeds or tolerances fitted to observed errors.
- Final acceptance requires the scientific design, requested implementation, all applicable required current-source checks, and required performance evidence. Failed, blocked, missing or stale required rows keep the task incomplete. Explained failures still fail. Scope or criterion changes need recorded scientific grounds and authorization when they change agreed acceptance.
- A checklist/JSON validator can establish structure and consistency, not algorithm correctness. Zero structural Blockers permits review, not a claim that the design is scientifically accepted. Current failures stay visible; superseded experiments belong in supporting evidence.

## Memory and recovery

Use `memory-management`. Read `memory/project.md`, `decisions.md`, `open-questions.md` and current task artifacts at intake. Store only durable decisions, verified facts and unresolved questions in memory; link to full evidence under `reports/<task>/`.

After compaction/handoff, reload instructions, requirements, design, module maps, relevant sources and current test status. Conversation summaries are navigation aids, not evidence. Keep phase, changed paths, commands/results and next action in the task record. Never restore the user's discarded BD implementation or its PASS claims as a baseline.

For the current repeated BD/md-vv task, directly re-read all four originals listed at the entry point in full before renewed model/candidate decisions; this also applies in a new session. Reconcile task requirements with the original passages before continuing the affected phase.

## Completion test

First compare the implemented model/state/propagation ownership against the user's confirmed requirement and its source. If they disagree, withdraw task acceptance even when numerical checks for that implementation pass. Preserve the evidence under its actual model; mark task-specific tests/claims inapplicable to the required model, rather than relabeling them as successful delivery.

For each requirement follow: requirement → selected module → interface → code → module test → complete combination evidence → report. Also compare the algorithm inventory, parameter/units map and code inventory across **algorithm report / preprocessing / MATLAB**. Any missing required link remains incomplete.

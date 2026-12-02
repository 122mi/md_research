# Brownian Dynamics Validation Plan

This plan defines evidence to add as the BD algorithm is specified and implemented. It is not a claim that these tests already exist. Select only checks implied by the accepted physical model and document units, seed policy, sample count, uncertainty, and tolerances for each stochastic test.

| Area | Test / observable | Reference or invariant | Failure indicates |
|---|---|---|---|
| Noise | Sample mean, variance, covariance, and reproducibility for fixed seed | Stated noise covariance and RNG contract | RNG scaling, correlation, or seeding defect |
| Free diffusion | Mean-square displacement versus time; ensemble mean displacement | Analytic free-particle diffusion law under stated mobility and temperature | Drift, noise amplitude, or timestep scaling defect |
| Conservative force | Harmonic potential stationary distribution and relaxation | Analytic distribution/solution for the selected BD equation | Force/noise integration or units defect |
| Timestep | Observable/error versus decreasing timestep | Convergence order claimed by the chosen scheme | Wrong update order or unstable discretization |
| Flow-variant comparison | For named variants such as ABAB/OBAB, compare the actual module/substep sequences; count changed nodes, force/stress/neighbor/constraint refreshes and RNG draws, then test convergence, reproducibility, and box/PBC consistency | Same equation, ensemble, units, boundary model, and acceptance criteria for every candidate | Unjustified equivalence, stale state, excessive implementation cost, or stochastic/constraint coupling defect |
| Constraints | Constraint residual distribution and constrained equilibrium observable | Defined geometric constraints and method-specific reference | Incomplete or stochastic-inconsistent projection |
| COM | Center-of-mass displacement and momentum behavior | Explicitly chosen physical COM policy | Drift-removal/noise/constraint interaction defect |
| PBC | Wrapped and unwrapped trajectories across boundaries; image flags | Equivalent wrapped/unwrapped physical path | Discontinuity or image bookkeeping defect |
| Pressure coupling | Volume/box statistics and coordinate continuity | Target ensemble/reference method, once specified | Barostat coupling or stress/order defect |
| Integration | Combined path for selected modules and their dependencies (for example, constraint + PBC + pressure only when all are in scope) | Small reproducible end-to-end case and selected module invariants | Ordering or stale-state defect |
| Reference | Matched observable/distribution against an independent implementation | Same equation, ensemble, parameters, units, and statistical analysis | Disagreement requiring diagnosis; reference is not assumed infallible |

## Evidence levels

- Syntax/build checks show that code can be loaded or compiled.
- Unit checks establish local deterministic behavior.
- Statistical tests assess stochastic properties within sampling uncertainty.
- Integration tests exercise module interactions and state ordering.
- Matched reference comparisons provide independent evidence only when model conventions agree.
- Environment smoke scripts are not included in this release; tool availability must be checked separately and does not test the BD implementation.

Use Octave for independent analytic calculations and statistical analysis. Use LAMMPS only for comparisons supported by an identified matching style/fix and documented convention match. If the installed build or sandbox prevents a run, record the failed command and environment limitation and continue with checks that remain valid.

## Claims, independent checks and equal-accuracy performance

Before simulation, bind scientific requirements to each selected module and supported complete combination. A local OU exact solution or free-particle GJF property is not proof of a constrained pressure-coupled scheme. Geometric residuals require separate sampling checks of the chosen constrained measure. Include a nonconstant-force case to expose stale force callbacks hidden by free/constant-force tests.

For each result record delivered `.m`/input hashes, direct Octave command/log, reference version/input/command and match level, physical parameters, seed policy, estimator, effective sample size or uncertainty estimate, tolerance basis and limits. Distinguish trajectory, discrete-statistical, continuum/ensemble and component evidence. Identical seeds do not imply identical streams. MATLAB-runtime execution is separate from Octave execution.

Native-missing reference capability is a gap, not a bug. If a custom bridge supplies the same update under test and LAMMPS supplies only forces, classify the evidence accordingly; it cannot independently certify the copied integrator. A claimed upstream bug requires an independently established counterexample and reproducible repair. Never change a reference merely to turn required results green. All required missing/failed/blocked/stale checks remain incomplete.

When performance is required, compare frozen sources at the same physical target and achieved accuracy. Record hardware/threads, scale, warmup, repeat count/order, timing uncertainty and expensive-call counts. Cost estimates and standalone module speed cannot certify production throughput.

After all three deliverables exist, use `agent_harness/DELIVERY_CHECKLIST.md`: algorithm report, standalone preprocessing specification, MATLAB modules. Check math/energy or update inventory, parameters/units/types/groups, RNG/state/cadence and loop compatibility across them. Structural review readiness is not scientific acceptance. This plan is not evidence that any listed check has run.

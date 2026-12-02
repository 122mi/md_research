---
name: bd-report
description: Use when producing or revising the final design and implementation report for a Brownian Dynamics or md-vv feature in this project.
---

# BD Design and Completion Report

Use [solution-report template](../../../reports/templates/solution-report.md) for `reports/<task>/solution-report.md`. Apply later user format instructions. Keep the four main parts substantive and concise:

1. **需求背景**: user goal, precise BD/LD physical model, algorithm type, actual target, deliverable language/runtime and acceptance. Include **候选方法空间与选型依据**: concrete compatible integrator/pressure schemes, actual module changes and costs, evidence-based adoption/exclusion. Give one justified recommendation when possible; do not confuse an unknown label with a candidate module or merely reproduce an old report's verdict.
2. **算法原理**: render continuous/discrete equations in LaTeX, variables/units/time levels, force source and applicable energy/test potentials, noise correlations, ensemble and scientific conditions. Explain selected constraint, COM, PBC, pressure, force/stress interactions. Separate residuals from constrained sampling, exact subflows from finite-step full-flow accuracy, source statements from new deductions.
3. **算法实现**: initialization, **单步执行顺序** table with execution module, specific retained/changed/added/deleted/split/reordered behavior, state updates, real interface/source path. Include ownership, refresh, restart/error behavior and adapter scope. Do not copy the original 18-row catalog or force a node count; full mapping stays in `module-selection.md`.
4. **算法验证**: module-level and complete-flow actual results for delivered sources, commands/parameters/seeds/samples/tolerance/uncertainty, reference match level and limitations. Keep representative numbers in the text, full evidence in `verification.md`. Report correctness, compatibility and performance separately.

Alongside this report, deliver **standalone `preprocessing.md`** using [its template](../../../reports/templates/preprocessing.md), and actual MATLAB code/tests. The specification may reuse existing readers; do not unnecessarily develop a general preprocessor. Link the three views and verify matching updates/terms, parameters, types/groups, units, state, RNG and cadence. Apply [delivery checklist](../../../agent_harness/DELIVERY_CHECKLIST.md) and supply `self-check.json` before delivery. PCFF-specific examples apply only to relevant force-field tasks; integrators still need external force/virial contracts and explicit validation potentials.

Before claiming completion, inspect real paths, source/input hashes and current logs. MATLAB delivery requires direct execution of `.m` by Octave; Python results or LAMMPS-only results do not certify it. State whether MathWorks MATLAB ran. If production source is absent, say reference modules; report adapter assumptions and avoid production-performance claims.

Before testing consistency between report/preprocessing/code, compare each against the confirmed user model, physical states and propagation ownership, with source passages. A01/X01/V01 cannot pass for mutually consistent wrong-model deliverables. For the current task read [confirmed context](../../../agent_harness/BD_MD_VV_CONTEXT.md). Numerical results for a rejected model remain historical results, not acceptance of the required model.

A final accepted design needs all applicable required scientific, implementation, Octave/LAMMPS and performance gates. Failed, blocked, missing or stale required checks remain incomplete even if explained; interim reports must say so. Structural self-check only permits review. Do not hide current gaps, patched/custom dependencies or weak evidence behind total PASS counts. Keep prior experiments outside the concise current-design narrative while preserving provenance in evidence.

After scientific/code changes synchronize requirements, design, flow, preprocessing, code and fresh affected-module/full-combination results. For editorial changes audit links and consistency without implying a scientific rerun. Historical reports can inspire organization, not certify equations or PASS.

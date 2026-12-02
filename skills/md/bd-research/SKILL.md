---
name: bd-research
description: Research Brownian Dynamics and related stochastic MD methods using primary literature, manuals, and the project's local PDF knowledge base.
---

# BD Literature Research

Use the [workflow](../../../agent_harness/WORKFLOW.md). Build evidence for this requirement, not a catalog of everything found.

For the current repeated BD/md-vv task, directly read all four originals in full before framing the literature question: [learning/v2+v3/v2+v3suggestion.md](../../../learning/v2+v3/v2+v3suggestion.md), [learning/v2+v3/v2report.md](../../../learning/v2+v3/v2report.md), [learning/v2+v3/v3report.md](../../../learning/v2+v3/v3report.md), and [learning/error.md](../../../learning/error.md). Carry applicable engineering requirements with file/line/section citations into scope/candidate screening. Re-read after a new session or context recovery before renewed design decisions. No separate experience summary is required; summaries and memory cannot substitute for the originals. Distinguish actual expert replies from questions and historical report claims. Do not generalize task-specific direction to unrelated BD requests or treat it as mathematical validation.

1. Separate the user's physical objective, model terminology and API constraints. Research strict overdamped BD and inertial LD only as needed to settle that distinction; do not relabel LD as BD to fit md-vv. Record why each model is relevant or outside scope.
2. Use `knowledge-research` to inventory relevant common/MD PDFs, then read matching original pages. Use `web-research` with `freesearch` for primary papers and maintained manuals; use its fallback if unavailable. Record actual failed attempts and source gaps.
3. For each material claim record source/title/authors/date/DOI or URL, page/section/equation or source commit/file/line, applicable assumptions, short original statement, interpretation and decision implication. Abstracts and search snippets are discovery only. Verify ambiguous extracted equations against the page image; record OCR/extraction limits.
4. Historical reports and expert replies have different roles. Expert direction applies to its stated task; a direction approval is not proof of all constraints/pressure details. Historical code/PASS and an empty or missing report cannot certify a current result. Do not treat questions proposing a human gate as approval of that gate.
5. Cover plausible **complete** model/integrator/constraint/barostat combinations, then deepen candidates that can meet requirements. Define A/B/O and substep durations before using splitting names. Search for counterexamples and conditions, including weaker-cost candidates previously dismissed.
6. Keep local and global claims separate: exact OU subflow vs complete finite-step statistics; unconstrained vs constrained; rigid vs stiff limits; native reference implementation vs a custom driver. A local theoretical advantage is not a whole-design verdict.
7. Save `reports/<task>/literature-review.md` with evidence table, conflicting conventions, unresolved gaps and a concise synthesis tied to acceptance items. Cite verified primary material for new scientific claims; expert experience guides the process, not the mathematical proof.

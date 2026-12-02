---
name: memory-management
description: Use when starting or handing off a multi-session MD task, recording durable design decisions, resolving memory conflicts, or recovering after context compaction.
---

# MD Project Memory Management

Keep durable context small without discarding the evidence needed to reconstruct a decision.

## Sources of truth

- `AGENTS.md` contains project rules, not project memory.
- `memory/project.md` contains stable architecture, environment, and scope facts.
- `memory/decisions.md` contains dated decisions with status, rationale, and evidence.
- `memory/open-questions.md` contains unresolved model/interface choices.
- `reports/<task>/` contains complete task requirements, sources, module choices, design, code mapping, verification evidence, and report. These artifacts are authoritative for that task.
- Conversation summaries and compressed context help navigation but are not evidence and must not replace source artifacts.

## When to update

- At task intake, read the memory index and relevant task report before making a design choice.
- When a choice is accepted or evidence changes, record it with date, scope, status (`proposed`, `accepted`, `verified`, or `superseded`), rationale, source/test path, and affected module IDs. Do not turn an inference into an accepted fact.
- At handoff/compaction, record current phase, completed work, exact changed files, last commands/results, next action, and open decisions in the task report. Keep this checkpoint brief and factual.
- At task completion, promote only reusable facts and accepted decisions to project memory; link to detailed reports instead of copying long derivations or logs.
- When facts conflict, prefer the newest verified evidence, retain the superseded decision with a status and reason, and update the project index/open questions accordingly.

## Context recovery

After compaction or in a new session, reload instructions, the current task's requirements/design/module-selection/module-flow/verification artifacts, relevant source files, and current test results. Re-run a check when its result is absent or stale. Do not infer that work is complete from a summary alone.

For the current repeated BD/md-vv task, directly re-read all four originals in full before resuming model or candidate decisions: [learning/v2+v3/v2+v3suggestion.md](../../../learning/v2+v3/v2+v3suggestion.md), [learning/v2+v3/v2report.md](../../../learning/v2+v3/v2report.md), [learning/v2+v3/v3report.md](../../../learning/v2+v3/v3report.md), and [learning/error.md](../../../learning/error.md). Reconcile requirements using file/line/section citations against current task artifacts. No separate experience summary is required; a compacted summary, memory entry or context sheet cannot satisfy this source check. Keep actual expert replies, questions/interpretations and historical report/PASS claims distinct.

Never store credentials, private chain-of-thought, or unverified claims as durable memory. Preserve enough citations and paths that another session can reconstruct why a decision was made.

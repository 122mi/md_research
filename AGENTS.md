# MD Research Agent

This project develops and verifies molecular-dynamics algorithms, with Brownian Dynamics (BD) integrated into the existing `md-vv` flow as the current focus.

## Task routing
- For a new scientific feature, follow `agent_harness/WORKFLOW.md` and load the phase skills it names.
- For BD literature search, use `skills/md/bd-research/SKILL.md`.
- For local knowledge-base retrieval, use `skills/tools/knowledge-research/SKILL.md`.
- For PDF extraction through MinerU, use `skills/tools/pdf-converter/SKILL.md`; this route uploads documents to its online API. Load `env.sh` for `mineru-open-api`; precision extraction requires authentication. Check critical equations against the original rather than treating successful extraction as verification.
- For durable decisions, multi-session handoffs, or context-compaction recovery, use `skills/tools/memory-management/SKILL.md`.
- For current web/literature sources, use `skills/tools/web-research/SKILL.md` and the `freesearch` MCP.
- For turning a request into acceptance criteria, use `skills/md/bd-requirements/SKILL.md`.
- For equations, numerical method, and design alternatives, use `skills/md/bd-algorithm/SKILL.md`.
- For per-step module ordering and dependencies, use `skills/md/md-workflow/SKILL.md`.
- For coding work, use `skills/md/bd-implementation/SKILL.md`.
- For tests and numerical evidence, use `skills/md/md-validation/SKILL.md`.
- For a user-facing completion document, use `skills/md/bd-report/SKILL.md`.
- For a narrow task, skip phases that do not apply and say why; for a cross-cutting feature, do not skip research, requirements, design, verification, or reporting.

## Required project context
- **Mandatory original-source read for the current repeated BD/md-vv task:** before research framing, requirements, model interpretation or candidate comparison, directly read all four originals in full: `learning/v2+v3/v2+v3suggestion.md`, `learning/v2+v3/v2report.md`, `learning/v2+v3/v3report.md`, and `learning/error.md`. These four files are the expert-feedback and historical-report entry point; no separate experience summary is required. Summaries, memory and the task-context sheet do not replace them. Record applicable source passages with file/line/section, confirmed / inferred / open status and requirement/candidate implications in task artifacts. Repeat the original reads after a new session or context recovery before renewed design decisions. If a source is unavailable, record the gap and do not freeze affected choices.
- For the current repeated BD/md-vv task, inherit [the confirmed task context](agent_harness/BD_MD_VV_CONTEXT.md): underdamped Langevin with physical q/v, md-vv propagation and the thermostat-site OU engineering direction. This is user-confirmed task scope, not a universal definition of BD or proof of any historical implementation. Deleting old artifacts did not revoke that requirement.
- Before a new algorithm design, use the four original sources above directly. Distinguish actual expert replies from questions and report claims. Historical reports and expert direction do not certify a current algorithm; do not inherit their model choices or PASS claims as current evidence.
- Read `md算法计算流程.md` before changing the time-step sequence. It describes the existing baseline and does not prove every listed module applies unchanged to BD.
- Search `knowledge/references/common/` for relevant engineering guidance and `knowledge/references/MD_research/` for MD-specific theory. Inventory filenames first; search large PDFs by relevant page or keyword context. Cite file names and page numbers where available.
- Read relevant `memory/` entries before design decisions. Update memory only for durable decisions, verified facts, and unresolved questions; do not store transient reasoning or secrets.
- Treat task artifacts under `reports/<task>/` as the detailed source of truth. Conversation compaction summaries are not evidence; reload task artifacts and source/test state after a handoff.
- Use `env.sh` and the validation plan/self-check tools under `verification/` for local checks. Structural or smoke checks alone do not establish correctness.
- Use `verification/BD_VALIDATION_PLAN.md` to plan evidence; it is a validation plan, not proof that BD tests or implementation already exist.
- Treat `md算法计算流程.md` as a candidate module catalog. Select a justified subset per requirement, document excluded modules, close dependencies, and deliver an ordered complete flow with code and module-level plus integration evidence.
- Store durable task artifacts (requirements, design decisions, test evidence, and final report) under `reports/<task-name>/`; distinguish plans from implemented and verified results.

## Engineering constraints
- Preserve the physical objective independently of API convenience. Optimize minimal change among scientifically valid schemes; necessary additions, deletions, splitting and reordering are allowed with explicit module/interface and runtime costs. Do not relabel LD as BD or keep an invalid method to fit the baseline.
- Full algorithm delivery includes the algorithm report, standalone `preprocessing.md` specification, and actual MATLAB modules/tests by the project default. Apply `agent_harness/DELIVERY_CHECKLIST.md` for three-way consistency and loop compatibility. Structural review readiness is distinct from scientific/final acceptance; later explicit user requirements take precedence.
- Keep equations, state variables, units, assumptions, and operator ordering explicit. Distinguish established facts, proposals, and unresolved choices.
- Preserve unrelated user changes and keep implementation scoped.
- For implementation work, test the scientific invariant or behavior changed, run relevant checks, and report exact outcomes.
- When requirements select constraints, pressure coupling, COM drift removal, periodic boundaries, or overlapping combinations, explain their interaction with the BD stochastic update; do not assume MD-VV ordering transfers verbatim.
- LAMMPS is a comparison/reference tool, not an oracle. Match equations, ensemble, timestep, boundary conditions, units, and parameters before comparing results.

## Harness locations
- Skills source: `skills/md/` (MD workflow) and `skills/tools/` (tool skills); see `skills/README.md`
- Codex discovery view: `.agents/skills/` (flat symlinks; required by Codex, not a second copy)
- Codex config copy: `agent_harness/codex-config.toml`; install/check with `tools/apply_codex_config.sh`
- Codex launcher: `tools/codex.sh` (remote proxy, default `http://127.0.0.1:7890`; override with `MD_CODEX_PROXY`)
- Codex plugin: Superpowers (`superpowers@openai-api-curated`), skills appear as `superpowers:<name>`; check with `codex plugin list`
- Memory: `memory/`
- Validation entry point: `verification/BD_VALIDATION_PLAN.md` and `verification/harness/`
- Toolchain setup: `env.sh`

The harness supplies project context; it does not change Codex permissions or guarantee scientific correctness.

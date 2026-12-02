# Codex Harness for MD Research

This harness organizes the local project context for BD work in `md-vv`. `AGENTS.md` is the automatically discovered project instruction file. Skills have one canonical source split by purpose: `skills/md/` holds the seven MD research workflow skills, and `skills/tools/` holds `knowledge-research`, `web-research`, `pdf-converter`, and `memory-management`. Codex discovers them through flat symlinks in `.agents/skills/` or direct `AGENTS.md` routing; `.agents/skills/` is only the discovery view, not a second copy. `codex-config.toml` is a complete project copy of the Codex configuration; install it with `bash tools/apply_codex_config.sh`, which backs up the active `~/.codex/config.toml` and restarts the app-server. Authentication remains in `~/.codex/auth.json` and is not copied. Follow `WORKFLOW.md` for cross-cutting work. `tools/search_knowledge.sh` searches text sources and extracts text-based PDFs when Poppler is available; it reports when PDFs cannot be searched. Install Poppler into the isolated optional environment with `bash tools/install_pdf_tools.sh`, then run `source env.sh`. This needs access to the configured Conda channel. Scanned/image-only PDFs require OCR, which Poppler text extraction does not provide.

## Model configuration

`codex-config.toml` selects `gpt-6.1-sol` with high reasoning effort, defines the `deeplearn` provider, registers the `freesearch` and `websearch` MCP servers plus seven AtomisticSkills MCP servers (`base`, `atomate2`, `drugdisc`, `smol`, `mace`, `matgl`, `fairchem`), enables the `superpowers@openai-api-curated` plugin, and trusts the project path. Applying it updates the user's active configuration; a project file cannot override an already-running Codex session, so restart the TUI/extension after applying. The apply script preserves any other `[plugins.*]` tables found in the previous config, so plugins installed later with `codex plugin add` are not lost.

## Components

- `../AGENTS.md`: project instructions and task routing.
- `codex-config.toml`: project copy of the model/provider/MCP configuration.
- `../skills/md/`: the seven MD research workflow skills (canonical source).
- `../skills/tools/`: four tool skills: `knowledge-research`, `web-research`, `pdf-converter`, and `memory-management`.
- `../skills/README.md`: skill categories and the symlink rule for `.agents/skills/`.
- `../.agents/skills/`: flat Codex discovery view (symlinks only).
- `../tools/apply_codex_config.sh`: install and check the project Codex configuration; restarts the app-server through `MD_CODEX_PROXY` (default `http://127.0.0.1:7890`) when that proxy is healthy.
- `../tools/codex.sh`: launch Codex through the SSH remote proxy (default 7890, health-checked; override with `MD_CODEX_PROXY`).
- `../tools/websearch_mcp.py`: zero-dependency fallback search MCP.
- `../tools/AtomisticSkills/`: upstream AtomisticSkills checkout and its MCP servers.
- `../tools/atomistic.sh`: wrapper that uses project-local caches for setup/doctor/commands.
- Superpowers plugin: installed from `openai-api-curated` (`codex plugin list`); its 15 skills appear as `superpowers:<name>` and are independent of `skills/`.
- `WORKFLOW.md`: staged research-to-report lifecycle and artifacts.
- `USAGE.md`: concise command and task-prompt guide.
- `../skills/md/bd-research/SKILL.md`: public and local literature review.
- `../skills/md/bd-requirements/SKILL.md`: requirements and acceptance criteria.
- `../skills/md/bd-algorithm/SKILL.md`: model and numerical-method design.
- `../skills/md/md-workflow/SKILL.md`: cross-module ordering and integration.
- `../skills/md/bd-implementation/SKILL.md`: scoped implementation and traceability.
- `../skills/md/md-validation/SKILL.md`: numerical, statistical, and reference validation.
- `../skills/md/bd-report/SKILL.md`: evidence-backed completion report.
- `../memory/`: durable project facts, decisions, and open questions.
- `../skills/tools/memory-management/SKILL.md`: durable memory and compaction-recovery procedure.
- `../verification/`: validation plan and delivery self-check harness tests.
- `../tools/search_knowledge.sh`: local corpus keyword search.
- `USAGE.md`: commands and a reusable prompt for starting a research task.
- `../tools/install_pdf_tools.sh`: install Poppler into a separate optional prefix.
- `../verification/BD_VALIDATION_PLAN.md`: planned evidence matrix for the BD implementation (not yet implemented tests).
- `../reports/templates/solution-report.md`: final report structure.
- `../reports/templates/module-selection.md`: candidate decision matrix.
- `../reports/templates/module-flow.md`: ordered flow and module API table.

For each task, read only the relevant skills. Mixed algorithm/integration changes should load both design skills and validation guidance.

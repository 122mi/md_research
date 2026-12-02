# Project Skills

Canonical skill sources live here, split by purpose. `.agents/skills/` is only
a **flat discovery view** of symlinks required by Codex — it is not a second
copy of the content.

```
skills/
├── md/       # MD algorithm research workflow skills
└── tools/    # Tool-usage and external-toolkit skills
```

## MD algorithm research workflow (`skills/md/`)

| Skill | Use for |
|---|---|
| `bd-research` | BD literature review and source reconciliation |
| `bd-requirements` | Acceptance criteria and requirements traceability |
| `bd-algorithm` | BD equations, stochastic integrators, numerical design |
| `md-workflow` | Module ordering and integration across `md-vv` |
| `bd-implementation` | Scoped coding with requirement-to-code links |
| `md-validation` | Numerical, statistical, and reference validation |
| `bd-report` | Evidence-backed completion report |

These are the skills invoked by `agent_harness/WORKFLOW.md`. The catalog is selected per request; the workflow does not require every candidate module to be included in a generated algorithm.

Start scientific design by directly reading all four originals in full: [learning/v2+v3/v2+v3suggestion.md](../learning/v2+v3/v2+v3suggestion.md), [learning/v2+v3/v2report.md](../learning/v2+v3/v2report.md), [learning/v2+v3/v3report.md](../learning/v2+v3/v3report.md), and [learning/error.md](../learning/error.md). These are the expert-feedback and historical-report entry point; no separate experience summary is required. Re-read them after a new session or context recovery before renewed design decisions. Historical recommendations/PASS are not current evidence. Minimal change is optimized among scientifically valid schemes, allowing necessary splitting and reordering. Full delivery includes the algorithm report, standalone preprocessing specification and MATLAB modules. Use [delivery checklist](../agent_harness/DELIVERY_CHECKLIST.md); structural review readiness is distinct from scientific acceptance.

## Tool skills (`skills/tools/`)

| Skill | Use for |
|---|---|
| `knowledge-research` | Local knowledge base: common refs, MD refs, PDF keyword search |
| `pdf-converter` | MinerU online PDF/document extraction; quick text reads or authenticated precision output. Installed upstream skill from `tanis90/pdf-converter-mineru`; load `env.sh` for CLI. |
| `web-research` | `freesearch` / `websearch` MCP search, fetching, citation |
| `memory-management` | Durable MD decisions, cross-session handoff, compaction recovery |

The project has 11 skills: seven MD workflow skills and four tool skills.

## Codex discovery

Codex discovers project skills as `.agents/skills/<name>/SKILL.md`. Each entry
there is a relative symlink into this directory:

```bash
# MD workflow skill
ln -s ../../skills/md/<name> .agents/skills/<name>
# tool skill
ln -s ../../skills/tools/<name> .agents/skills/<name>
```

After adding or renaming a skill, verify discovery:

```bash
codex debug prompt-input "skill discovery check" | grep -o '<skill-name>'
```

The `memory-management` source skill is routed directly by `AGENTS.md`. If the
workspace permission profile allows updating `.agents/skills/`, add its
discovery symlink with:

```bash
ln -s ../../skills/tools/memory-management .agents/skills/memory-management
```

Claude Code's project skill lives separately in `.claude/skills/`.

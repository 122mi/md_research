#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
workflow="$root/agent_harness/WORKFLOW.md"
requirements="$root/skills/md/bd-requirements/SKILL.md"
design="$root/skills/md/md-workflow/SKILL.md"
implementation="$root/skills/md/bd-implementation/SKILL.md"
validation="$root/skills/md/md-validation/SKILL.md"
report="$root/reports/templates/solution-report.md"
selection_template="$root/reports/templates/module-selection.md"
flow_template="$root/reports/templates/module-flow.md"
memory_skill="$root/skills/tools/memory-management/SKILL.md"
knowledge_skill="$root/skills/tools/knowledge-research/SKILL.md"
usage="$root/agent_harness/USAGE.md"

check() {
  local file=$1 pattern=$2 message=$3
  if ! rg -qi -- "$pattern" "$file"; then
    printf 'FAIL: %s (%s)\n' "$message" "$file" >&2
    exit 1
  fi
}

check "$workflow" 'module (catalog|library|pool)' 'workflow must treat md-vv stages as a selectable module catalog'
check "$workflow" 'subset|select(ed|ion)? modules' 'workflow must select a demand-driven subset'
check "$workflow" 'dependency closure|dependencies' 'workflow must close selected-module dependencies'
check "$requirements" 'reason for exclusion|excluded.*reason' 'requirements must record why candidate modules are excluded'
check "$design" 'ordered.*flow|sequence' 'design must define the ordered selected-module flow'
check "$root/skills/md/bd-algorithm/SKILL.md" 'operator splitting|ABAB|BAOAB' 'algorithm skill must define operator-splitting review'
check "$workflow" 'complexity|force/RNG' 'workflow must require splitting complexity review when applicable'
check "$implementation" 'module code|code.*module' 'implementation must deliver one code module per selection'
check "$validation" 'each module|module-level' 'validation must verify each selected module'
check "$report" 'selected modules' 'report must list the selected modules'
check "$report" 'module code|source code path' 'report must link delivered module code'
check "$report" 'module-level' 'report must summarize module-level validation'
check "$selection_template" 'reason for exclusion' 'selection template must capture exclusion rationale'
check "$flow_template" 'inputs.*outputs|inputs / outputs' 'flow template must capture module interfaces'
check "$flow_template" 'Operator splitting|operator' 'flow template must capture operator sequences when applicable'
check "$root/verification/BD_VALIDATION_PLAN.md" 'Operator splitting|convergence' 'validation plan must cover splitting evidence'
check "$workflow" 'Tool routing|When to call tools' 'workflow must say when each tool is invoked'
check "$workflow" 'memory-management' 'workflow must preserve durable context across sessions'
check "$memory_skill" 'compaction|context.*loss' 'memory skill must define compaction recovery'
check "$knowledge_skill" 'read_doc|SEARCH_MCP_DOCUMENT_ROOT' 'knowledge workflow must explain local PDF access'
check "$root/agent_harness/codex-config.toml" 'SEARCH_MCP_DOCUMENT_ROOT' 'freesearch must be scoped to the local knowledge corpus'
check "$usage" 'apply_codex_config.sh --check' 'usage guide must include configuration check command'
check "$usage" 'BD_VALIDATION_PLAN' 'usage guide must include validation entry point'

check "$workflow" 'scientifically valid' 'workflow must preserve science before minimal-change optimization'
check "$workflow" 'splitting|split/reordered' 'workflow must permit justified restructuring'
learning_sources=(
  'learning/v2+v3/v2+v3suggestion.md'
  'learning/v2+v3/v2report.md'
  'learning/v2+v3/v3report.md'
  'learning/error.md'
)
learning_entries=(
  "$root/AGENTS.md" "$root/description.md" "$workflow" "$requirements"
  "$root/skills/md/bd-algorithm/SKILL.md" "$root/skills/md/bd-research/SKILL.md"
  "$design" "$memory_skill" "$root/skills/README.md" "$usage"
  "$root/agent_harness/BD_MD_VV_TASK_PROMPT.md"
  "$root/agent_harness/DELIVERY_CHECKLIST.md"
  "$root/reports/templates/task-input.md" "$root/memory/project.md"
  "$root/reports/agent_workflow_architecture/工作流简版.md"
)
for source in "${learning_sources[@]}"; do
  if [[ ! -s "$root/$source" ]]; then
    printf 'FAIL: required original learning source missing or empty (%s)\n' "$source" >&2
    exit 1
  fi
  for entry in "${learning_entries[@]}"; do
    if ! rg -qF -- "$source" "$entry"; then
      printf 'FAIL: entry must route all four original learning sources (%s: %s)\n' "$entry" "$source" >&2
      exit 1
    fi
  done
done
for entry in "${learning_entries[@]}"; do
  if rg -qi -- 'expert-lessons(\.md)?|learning/v1(/|\b)|v1(suggestion|report)\.md' "$entry"; then
    printf 'FAIL: obsolete expert summary or v1 route (%s)\n' "$entry" >&2
    exit 1
  fi
done
check "$workflow" 'preprocessing.md' 'workflow must deliver standalone preprocessing specification'
check "$requirements" 'before candidate selection freezes|before.*freez' 'requirements must demand candidate mapping before selection freezes'
check "$validation" 'copying.*integrator|copying.*update' 'validation must label same-origin bridge evidence'
check "$root/skills/md/bd-report/SKILL.md" 'self-check.json' 'report skill must require delivery review'
check "$root/agent_harness/DELIVERY_CHECKLIST.md" 'L03' 'checklist must include MTS cadence and loop compatibility'
check "$root/reports/templates/preprocessing.md" '物理定标|物理参数' 'preprocessing must distinguish physical calibration'
check "$root/tools/check_delivery_self_check.py" 'scientific_acceptance.*NOT_EVALUATED' 'record validator must not claim science acceptance'

printf 'WORKFLOW_CONTRACT_OK (text coverage only; scientific correctness not evaluated)\n' 

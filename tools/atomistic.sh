#!/usr/bin/env bash
# 运行 AtomisticSkills，使用项目内缓存，默认直连（不继承失效代理）。
#
#   tools/atomistic.sh --doctor
#   tools/atomistic.sh --setup            # cpu + mlip + fairchem
#   tools/atomistic.sh --setup adit       # 额外生成式 stack
#   tools/atomistic.sh cpu python -c '...'
#
# 如需保留当前代理，设置 ATOMISTIC_KEEP_PROXY=1。
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LAUNCHER="$ROOT/tools/AtomisticSkills/venv/run"

if [[ ! -x "$LAUNCHER" ]]; then
  echo "缺少 AtomisticSkills: $LAUNCHER" >&2
  exit 1
fi

export UV_CACHE_DIR="${UV_CACHE_DIR:-$ROOT/env/uv-cache}"
export ATOMISTIC_MODEL_CACHE="${ATOMISTIC_MODEL_CACHE:-$ROOT/env/atomistic-cache}"
export HF_HOME="${HF_HOME:-$ROOT/env/hf-cache}"

if [[ -z "${ATOMISTIC_KEEP_PROXY:-}" ]]; then
  unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY all_proxy
fi

exec "$LAUNCHER" "$@"

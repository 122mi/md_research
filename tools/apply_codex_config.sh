#!/usr/bin/env bash
# 把 md_research 的项目级 Codex 配置安装到 ~/.codex/config.toml。
#
#   bash tools/apply_codex_config.sh --dry-run   # 只显示差异
#   bash tools/apply_codex_config.sh             # 备份、安装、重启 app-server
#   bash tools/apply_codex_config.sh --check     # 检查项目技能与 MCP 列表
#
# 只处理 config.toml；不复制 auth.json / API key。
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/agent_harness/codex-config.toml"
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"
DEST="$CODEX_DIR/config.toml"
MODE="apply"
CODEX_PROXY="${MD_CODEX_PROXY:-http://127.0.0.1:7890}"

usage() {
  sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) MODE="dry-run" ;;
    --check)   MODE="check" ;;
    -h|--help) usage; exit 0 ;;
    *) echo "未知参数: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ ! -f "$SRC" ]]; then
  echo "缺少配置模板: $SRC" >&2
  exit 1
fi

# Codex 子进程不应继承失效的代理变量。
codex_clean() {
  env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY -u all_proxy -u ALL_PROXY "$@"
}

# app-server 及其 MCP 子进程走远程代理。
codex_proxied() {
  env http_proxy="$CODEX_PROXY" https_proxy="$CODEX_PROXY" \
      HTTP_PROXY="$CODEX_PROXY" HTTPS_PROXY="$CODEX_PROXY" \
      no_proxy="localhost,127.0.0.1,::1" NO_PROXY="localhost,127.0.0.1,::1" "$@"
}

# 代理真正可用才使用；端口监听不代表隧道另一端可用。
proxy_ok() {
  local code
  code="$(curl -sS -m 6 --noproxy '' -x "$CODEX_PROXY" -o /dev/null \
    -w '%{http_code}' https://www.gstatic.com/generate_204 2>/dev/null || true)"
  [[ "$code" == "204" || "$code" == "200" ]]
}

# 保留旧配置中由 codex plugin add 写入、但项目模板没有的 [plugins.*] 表，
# 避免 apply 覆盖掉已安装的插件（如 Superpowers）。
merge_plugins() {
  local old="$1" new="$2" block header
  [[ -f "$old" ]] || return 0
  while IFS= read -r -d $'\x1e' block; do
    [[ -n "$block" ]] || continue
    header="${block%%$'\n'*}"
    if ! grep -qxF "$header" "$new"; then
      printf '\n%s' "$block" >> "$new"
      echo "保留插件配置: $header"
    fi
  done < <(awk '
    /^\[/ {
      if (inp) printf "%s%c", buf, 30
      buf = ""
      inp = ($0 ~ /^\[plugins\./)
      if (inp) buf = $0 "\n"
      next
    }
    { if (inp) buf = buf $0 "\n" }
    END { if (inp) printf "%s%c", buf, 30 }
  ' "$old")
}

check_skills() {
  local missing=0
  local name source link
  declare -A discovered=()
  echo "项目技能来源 ($ROOT/skills):"
  echo "  md/     MD 算法研究流程技能"
  echo "  tools/  工具技能"
  echo
  echo "Codex 发现视图 ($ROOT/.agents/skills):"
  for dir in "$ROOT"/.agents/skills/*; do
    [[ -d "$dir" ]] || continue
    name="$(basename "$dir")"
    discovered["$name"]=1
    target="$(readlink -f "$dir")"
    if [[ ! -f "$dir/SKILL.md" ]]; then
      printf '  MISSING  %s/SKILL.md\n' "$name"
      missing=1
    elif [[ "$target" != "$ROOT"/skills/* ]]; then
      printf '  WARN     %s -> %s（不在 skills/ 下）\n' "$name" "$target"
    else
      printf '  ok       %s\n' "$name"
    fi
  done
  for source in "$ROOT"/skills/md/* "$ROOT"/skills/tools/*; do
    [[ -f "$source/SKILL.md" ]] || continue
    name="$(basename "$source")"
    [[ -n "${discovered[$name]:-}" ]] && continue
    if grep -qF "skills/$(basename "$(dirname "$source")")/$name/SKILL.md" "$ROOT/AGENTS.md"; then
      printf '  ROUTED   %s (AGENTS.md path; no discovery symlink)\n' "$name"
    else
      printf '  MISSING  %s (no Codex symlink or AGENTS.md route)\n' "$name"
      missing=1
    fi
  done
  return "$missing"
}

if [[ "$MODE" == "check" ]]; then
  echo "项目:        $ROOT"
  echo "配置模板:    $SRC"
  echo "生效配置:    $DEST"
  echo "认证文件:    $CODEX_DIR/auth.json（不会复制）"
  expected_doc_root="$ROOT/knowledge/references"
  active_doc_root=""
  if [[ -f "$DEST" ]]; then
    active_doc_root="$(sed -n 's/^[[:space:]]*SEARCH_MCP_DOCUMENT_ROOT[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' "$DEST" | tail -n 1)"
  fi
  if [[ "$active_doc_root" == "$expected_doc_root" ]]; then
    echo "本地 PDF MCP: 已启用（$active_doc_root）"
  else
    echo "本地 PDF MCP: 尚未在生效配置启用"
    echo "  模板目录: $expected_doc_root"
    echo "  生效目录: ${active_doc_root:-未配置}"
    echo "  应用模板: bash tools/apply_codex_config.sh"
  fi
  if command -v pdftotext >/dev/null 2>&1; then
    echo "本地 PDF shell fallback: $(command -v pdftotext)"
  else
    echo "本地 PDF shell fallback: 未安装 pdftotext（可由 freesearch MCP read_doc 读取配置根目录内的文档）"
  fi
  echo
  check_skills || true
  echo
  if command -v codex >/dev/null 2>&1; then
    echo "已配置的 MCP:"
    codex_clean codex mcp list || true
    echo
    echo "已安装的插件:"
    codex_clean codex plugin list || true
  else
    echo "PATH 中未找到 codex"
  fi
  echo
  if [[ -x "$ROOT/tools/AtomisticSkills/venv/run" ]]; then
    echo "AtomisticSkills: 已安装（$ROOT/tools/AtomisticSkills）"
    echo "  环境检查: tools/AtomisticSkills/venv/run --doctor"
  else
    echo "AtomisticSkills: 未找到 tools/AtomisticSkills/venv/run"
  fi
  echo
  echo "远程代理:"
  for port in 7890 8888; do
    printf '  %s: ' "$port"
    if ! ss -ltn 2>/dev/null | grep -qE "127\.0\.0\.1:$port"; then
      echo "无监听"
      continue
    fi
    code="$(curl -sS -m 6 --noproxy '' -x "http://127.0.0.1:$port" \
      -o /dev/null -w '%{http_code}' https://www.gstatic.com/generate_204 2>/dev/null || true)"
    case "$code" in
      200|204) echo "HTTP $code（可用）" ;;
      *)       echo "HTTP ${code:-000}（监听存在但 CONNECT 失败）" ;;
    esac
  done
  echo "  7890 应来自客户端 Clash 的 SSH RemoteForward；8888 是 wangxinyi 的服务，仅临时兜底。"
  echo "  Codex 默认: $CODEX_PROXY（tools/codex.sh，可用 MD_CODEX_PROXY 覆盖）"
  exit 0
fi

if [[ "$MODE" == "dry-run" ]]; then
  echo "将安装: $SRC"
  echo "    到: $DEST"
  echo
  if [[ -f "$DEST" ]]; then
    diff -u "$DEST" "$SRC" || true
  else
    echo "(目标不存在；正式执行会直接写入)"
  fi
  exit 0
fi

mkdir -p "$CODEX_DIR"
backup=""
if [[ -f "$DEST" ]]; then
  backup="$DEST.bak.$(date +%Y%m%d-%H%M%S)"
  cp -p "$DEST" "$backup"
  echo "已备份: $backup"
fi

# 若 DEST 是软链接，先移除，避免写穿到链接目标。
[[ -L "$DEST" ]] && rm -f "$DEST"
cp "$SRC" "$DEST"
[[ -n "$backup" ]] && merge_plugins "$backup" "$DEST"
chmod 600 "$DEST"
echo "已安装: $DEST"

if [[ ! -f "$CODEX_DIR/auth.json" ]]; then
  echo "警告: 未找到 $CODEX_DIR/auth.json，Codex 可能无法认证。" >&2
  echo "      请在新终端执行 codex login，或沿用原有 auth.json。" >&2
fi

if command -v codex >/dev/null 2>&1; then
  if proxy_ok; then
    echo "重启 codex app-server（远程代理 $CODEX_PROXY）..."
    if codex_proxied codex app-server daemon restart >/dev/null 2>&1; then
      echo "已重启。"
    else
      echo "自动重启失败；请手动执行:" >&2
      echo "  http_proxy=$CODEX_PROXY https_proxy=$CODEX_PROXY codex app-server daemon restart" >&2
    fi
  else
    echo "远程代理 $CODEX_PROXY 当前不可用，app-server 先以直连重启。" >&2
    echo "恢复客户端 Clash / RemoteForward 后重新运行本脚本即可启用远程代理。" >&2
    codex_clean codex app-server daemon restart >/dev/null 2>&1 \
      && echo "已重启（直连）。" \
      || echo "自动重启失败；请手动执行: codex app-server daemon restart" >&2
  fi
  echo
  echo "MCP 列表:"
  codex_clean codex mcp list || true
fi

echo
check_skills || true
echo
echo "完成。请退出并重新打开 Codex TUI / VS Code 扩展，以加载新配置与项目技能。"

#!/usr/bin/env bash
# 通过 SSH 远程代理启动 Codex。
#
#   tools/codex.sh
#   MD_CODEX_PROXY=http://127.0.0.1:7890 tools/codex.sh
#   MD_CODEX_SKIP_PROXY_CHECK=1 tools/codex.sh
#
# 代理端点应是客户端 Clash 经 SSH RemoteForward 映射到服务器的端口
# （默认 7890：服务器 7890 -> 客户端 127.0.0.1:7890）。
# 启动前先探测代理；不可用时直接报错，避免 Codex 静默重连。
set -euo pipefail

PROXY="${MD_CODEX_PROXY:-http://127.0.0.1:7890}"

proxy_code() {
  curl -sS -m 6 --noproxy '' -x "$PROXY" -o /dev/null \
    -w '%{http_code}' https://www.gstatic.com/generate_204 2>/dev/null || true
}

if [[ -z "${MD_CODEX_SKIP_PROXY_CHECK:-}" ]]; then
  code="$(proxy_code)"
  if [[ "$code" != "204" && "$code" != "200" ]]; then
    echo "远程代理不可用: $PROXY（HTTP ${code:-000}）" >&2
    echo "请确认客户端 Clash 正在监听 127.0.0.1:7890 且有网，" >&2
    echo "并且 SSH 连接带 RemoteForward 7890 127.0.0.1:7890。" >&2
    echo "确认代理可用后可重试；跳过探测：" >&2
    echo "  MD_CODEX_SKIP_PROXY_CHECK=1 tools/codex.sh" >&2
    exit 1
  fi
fi

export http_proxy="$PROXY"
export https_proxy="$PROXY"
export HTTP_PROXY="$PROXY"
export HTTPS_PROXY="$PROXY"
export no_proxy="localhost,127.0.0.1,::1"
export NO_PROXY="$no_proxy"

echo "Codex 远程代理: $PROXY" >&2
exec codex "$@"

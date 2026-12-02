#!/usr/bin/env python3
"""Minimal MCP web-search server for Codex.

Exposes two tools over the MCP stdio transport:
  - web_search: Bing RSS search (no API key required)
  - fetch_page: fetch a public page and return readable text

Network is done from this process (not the Codex shell sandbox).  Direct
connections are tried first; if that fails, the local HTTP proxy 8888 is used.
Environment proxies are deliberately ignored because Codex may inherit stale
proxy variables (e.g. a dead 127.0.0.1:7890).
"""

import html
import ipaddress
import json
import re
import socket
import sys
import urllib.error
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET

VERSION = "1.0.0"
PROXY_FALLBACK = "http://127.0.0.1:8888"
UA = (
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
    "(KHTML, like Gecko) Chrome/120.0 Safari/537.36"
)
MAX_PAGE_BYTES = 2_000_000
MAX_PAGE_CHARS = 12_000


def log(msg):
    print(f"[websearch-mcp] {msg}", file=sys.stderr, flush=True)


def _openers():
    yield urllib.request.build_opener(urllib.request.ProxyHandler({}))
    yield urllib.request.build_opener(
        urllib.request.ProxyHandler({"http": PROXY_FALLBACK, "https": PROXY_FALLBACK})
    )


def http_get(url, timeout=25):
    last = None
    for opener in _openers():
        try:
            req = urllib.request.Request(
                url,
                headers={
                    "User-Agent": UA,
                    "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
                    "Accept-Language": "en-US,en;q=0.9,zh-CN;q=0.8",
                },
            )
            with opener.open(req, timeout=timeout) as resp:
                raw = resp.read(MAX_PAGE_BYTES + 1)
                return resp.headers, raw
        except Exception as exc:  # try next transport
            last = exc
    raise last


def _clean(text):
    text = re.sub(r"<script\b.*?</script>", " ", text, flags=re.I | re.S)
    text = re.sub(r"<style\b.*?</style>", " ", text, flags=re.I | re.S)
    text = re.sub(r"<[^>]+>", " ", text)
    text = html.unescape(text)
    return re.sub(r"[ \t\r\f\v]+", " ", text)


def web_search(query, count=8):
    count = max(1, min(int(count or 8), 10))
    q = urllib.parse.quote_plus(query)
    urls = [
        f"https://www.bing.com/search?q={q}&format=rss&count={count}"
        "&setlang=en-US&mkt=en-US",
        f"https://cn.bing.com/search?q={q}&format=rss&count={count}"
        "&setlang=en-US&mkt=en-US",
    ]
    last = None
    for url in urls:
        try:
            _headers, raw = http_get(url)
            root = ET.fromstring(raw)
            channel = root.find("channel")
            items = channel.findall("item") if channel is not None else []
            if not items:
                continue
            out = []
            for i, item in enumerate(items[:count], 1):
                title = _clean(item.findtext("title") or "").strip()
                link = (item.findtext("link") or "").strip()
                desc = _clean(item.findtext("description") or "").strip()
                out.append(f"{i}. {title}\n   URL: {link}\n   {desc[:400]}")
            return "\n\n".join(out)
        except Exception as exc:
            last = exc
    return f"Search failed: {last}" if last else "Search returned no results."


def _is_public_host(host):
    try:
        infos = socket.getaddrinfo(host, None)
    except OSError:
        return False
    for info in infos:
        try:
            ip = ipaddress.ip_address(info[4][0])
        except ValueError:
            return False
        if not ip.is_global:
            return False
    return True


def fetch_page(url):
    parts = urllib.parse.urlparse(url)
    if parts.scheme not in ("http", "https") or not parts.hostname:
        return "Only public http(s) URLs are supported."
    if not _is_public_host(parts.hostname):
        return "Refusing to fetch a private/local address."
    headers, raw = http_get(url)
    charset = headers.get_content_charset() or "utf-8"
    text = raw.decode(charset, errors="replace")
    ctype = (headers.get_content_type() or "").lower()
    title = ""
    m = re.search(r"<title[^>]*>(.*?)</title>", text, flags=re.I | re.S)
    if m:
        title = _clean(m.group(1)).strip()
    if "html" in ctype:
        text = re.sub(r"<(script|style|noscript|svg)\b.*?</\1>", " ", text, flags=re.I | re.S)
        text = re.sub(r"<[^>]+>", " ", text)
        text = html.unescape(text)
        text = re.sub(r"[ \t\r\f\v]+", " ", text)
        text = re.sub(r"\n\s*\n+", "\n", text)
    text = text.strip()[:MAX_PAGE_CHARS]
    head = f"Title: {title}\nURL: {url}\n\n" if title else f"URL: {url}\n\n"
    return head + text


TOOLS = [
    {
        "name": "web_search",
        "description": (
            "Search the public web (Bing) and return ranked results with title, "
            "URL and snippet. Use for current events, documentation, papers, or "
            "anything that needs up-to-date information. Always cite the URLs."
        ),
        "inputSchema": {
            "type": "object",
            "properties": {
                "query": {"type": "string", "description": "Search query"},
                "count": {
                    "type": "integer",
                    "minimum": 1,
                    "maximum": 10,
                    "description": "Number of results (default 8)",
                },
            },
            "required": ["query"],
            "additionalProperties": False,
        },
    },
    {
        "name": "fetch_page",
        "description": (
            "Fetch a public web page and return its readable text. Use after "
            "web_search when a snippet is not enough."
        ),
        "inputSchema": {
            "type": "object",
            "properties": {"url": {"type": "string", "description": "Public http(s) URL"}},
            "required": ["url"],
            "additionalProperties": False,
        },
    },
]


def tool_result(text, is_error=False):
    return {"content": [{"type": "text", "text": text}], "isError": is_error}


def handle(msg):
    method = msg.get("method")
    msg_id = msg.get("id")
    params = msg.get("params") or {}

    if method == "initialize":
        return {
            "jsonrpc": "2.0",
            "id": msg_id,
            "result": {
                "protocolVersion": params.get("protocolVersion") or "2024-11-05",
                "capabilities": {"tools": {"listChanged": False}},
                "serverInfo": {"name": "websearch", "version": VERSION},
            },
        }
    if method and method.startswith("notifications/"):
        return None
    if method == "ping":
        return {"jsonrpc": "2.0", "id": msg_id, "result": {}}
    if method == "tools/list":
        return {"jsonrpc": "2.0", "id": msg_id, "result": {"tools": TOOLS}}
    if method == "tools/call":
        name = params.get("name")
        args = params.get("arguments") or {}
        try:
            if name == "web_search":
                text = web_search(args.get("query", ""), args.get("count", 8))
            elif name == "fetch_page":
                text = fetch_page(args.get("url", ""))
            else:
                return {
                    "jsonrpc": "2.0",
                    "id": msg_id,
                    "result": tool_result(f"Unknown tool: {name}", True),
                }
            return {"jsonrpc": "2.0", "id": msg_id, "result": tool_result(text)}
        except Exception as exc:
            log(f"{name} failed: {exc}")
            return {
                "jsonrpc": "2.0",
                "id": msg_id,
                "result": tool_result(f"{name} failed: {exc}", True),
            }
    if method in ("resources/list",):
        return {"jsonrpc": "2.0", "id": msg_id, "result": {"resources": []}}
    if method in ("prompts/list",):
        return {"jsonrpc": "2.0", "id": msg_id, "result": {"prompts": []}}
    if method in ("logging/setLevel",):
        return {"jsonrpc": "2.0", "id": msg_id, "result": {}}
    if msg_id is None:
        return None
    return {
        "jsonrpc": "2.0",
        "id": msg_id,
        "error": {"code": -32601, "message": f"Method not found: {method}"},
    }


def main():
    if "--selftest" in sys.argv:
        print(web_search("OpenAI Codex", 3))
        return
    for line in sys.stdin.buffer:
        line = line.strip()
        if not line:
            continue
        try:
            msg = json.loads(line)
        except Exception as exc:
            log(f"bad json: {exc}")
            continue
        if isinstance(msg, list):
            replies = [r for m in msg if (r := handle(m)) is not None]
            if replies:
                sys.stdout.write(json.dumps(replies, ensure_ascii=False) + "\n")
                sys.stdout.flush()
            continue
        reply = handle(msg)
        if reply is not None:
            sys.stdout.write(json.dumps(reply, ensure_ascii=False) + "\n")
            sys.stdout.flush()


if __name__ == "__main__":
    main()

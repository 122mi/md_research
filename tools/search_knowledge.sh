#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  printf 'Usage: %s PATTERN [DIRECTORY]\n' "$0" >&2
  exit 2
fi

pattern=$1
root=${2:-"$(cd "$(dirname "${BASH_SOURCE[0]}")/../knowledge/references" && pwd)"}
if [[ ! -d "$root" ]]; then
  printf 'Not a directory: %s\n' "$root" >&2
  exit 2
fi

found=0
if rg -n -i -C 2 -g '*.md' -g '*.txt' -g '*.rst' -g '*.csv' -- "$pattern" "$root"; then
  found=1
fi

if find "$root" -type f -iname '*.pdf' -print -quit | rg -q .; then
  if command -v pdftotext >/dev/null 2>&1; then
    while IFS= read -r -d '' pdf; do
      matches=$(pdftotext -layout "$pdf" - 2>/dev/null | rg -n -i -C 2 -- "$pattern" || true)
      if [[ -n "$matches" ]]; then
        printf '\n== %s (extracted text line numbers; not page numbers) ==\n%s\n' "$pdf" "$matches"
        found=1
      fi
    done < <(find "$root" -type f -iname '*.pdf' -print0)
  else
    printf 'PDF files exist under %s, but pdftotext is unavailable; PDF contents were not searched.\n' "$root" >&2
  fi
fi

if [[ $found -eq 0 ]]; then
  printf 'No matches found for: %s\n' "$pattern"
  exit 1
fi

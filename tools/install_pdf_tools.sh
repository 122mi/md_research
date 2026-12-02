#!/usr/bin/env bash
set -euo pipefail

project_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source "$project_root/env.sh"

if [[ -x "$MD_ENV_PDF/bin/pdftotext" ]]; then
  printf 'Poppler is already available at %s\n' "$MD_ENV_PDF/bin/pdftotext"
  exit 0
fi

conda create -y -p "$MD_ENV_PDF" --override-channels -c conda-forge poppler
if [[ ! -x "$MD_ENV_PDF/bin/pdftotext" ]]; then
  printf 'Conda completed without installing pdftotext at %s\n' "$MD_ENV_PDF/bin/pdftotext" >&2
  exit 1
fi
printf 'Installed Poppler. Run: source env.sh\n'

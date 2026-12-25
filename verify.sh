#!/usr/bin/env bash
# Run from any directory; no external dependencies except MoonBit and Bash.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
command -v moon >/dev/null || { echo "MoonBit CLI is required: https://www.moonbitlang.com/download/" >&2; exit 1; }
moon version --all
moon check --deny-warn
moon test --target all
moon build
actual="$(moon run --quiet cmd/main)"
if [[ "$actual" != "7" ]]; then
  printf 'Unexpected example output: %s\n' "$actual" >&2
  exit 1
fi
printf 'CLI output verified: %s\n' "$actual"

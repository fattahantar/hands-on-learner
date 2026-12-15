#!/usr/bin/env bash
# Runs every lab's verify.sh (if present) and reports pass/fail.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failed=0
ran=0

for verify in "$ROOT"/examples/*/verify.sh; do
  [ -e "$verify" ] || continue
  ran=$((ran + 1))
  name="$(basename "$(dirname "$verify")")"
  if bash "$verify" >/dev/null 2>&1; then
    echo "PASS  $name"
  else
    echo "FAIL  $name"
    failed=$((failed + 1))
  fi
done

if [ "$ran" -eq 0 ]; then
  echo "No verify.sh files found under examples/."
  exit 1
fi

[ "$failed" -eq 0 ] || exit 1
echo "All $ran lab checks passed."

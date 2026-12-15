#!/usr/bin/env bash
# Lab {{LAB_NUMBER}}: {{LAB_TITLE}}
# Runs the lab and prints visible results.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Python labs: run inside the project virtualenv created by infra/setup.sh.
# Delete these three lines for labs that do not use Python.
VENV="$HERE/../../.venv"
[ -x "$VENV/bin/python" ] || { echo "Missing virtualenv. Run ./infra/setup.sh first." >&2; exit 1; }
# shellcheck disable=SC2034  # PY is used by the lab commands you add below
PY="$VENV/bin/python"   # use "$PY" for every Python command, for example: "$PY" "$HERE/main.py"

# Check prerequisites first so failures are clear.
command -v {{REQUIRED_TOOL}} >/dev/null 2>&1 || { echo "Missing: {{REQUIRED_TOOL}}" >&2; exit 1; }

echo "== {{LAB_TITLE}} =="
# {{WHY_THIS_STEP}}
{{COMMAND}}

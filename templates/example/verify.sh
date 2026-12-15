#!/usr/bin/env bash
# Exit 0 only if the lab produced the expected result.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Python labs: run inside the project virtualenv created by infra/setup.sh.
# Delete these three lines for labs that do not use Python.
VENV="$HERE/../../.venv"
[ -x "$VENV/bin/python" ] || { echo "Missing virtualenv. Run ./infra/setup.sh first." >&2; exit 1; }
# shellcheck disable=SC2034  # PY is used by the lab commands you add below
PY="$VENV/bin/python"   # use "$PY" for every Python command, for example: "$PY" "$HERE/main.py"

# Replace with a real check, for example:
#   curl -fsS --max-time 10 http://127.0.0.1:{{HOST_PORT}}/health >/dev/null
{{VERIFY_COMMAND}}

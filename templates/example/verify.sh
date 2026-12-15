#!/usr/bin/env bash
# Exit 0 only if the lab produced the expected result.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Replace with a real check, for example:
#   curl -fsS --max-time 10 http://127.0.0.1:{{HOST_PORT}}/health >/dev/null
{{VERIFY_COMMAND}}

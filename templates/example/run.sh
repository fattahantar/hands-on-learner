#!/usr/bin/env bash
# Lab {{LAB_NUMBER}}: {{LAB_TITLE}}
# Runs the lab and prints visible results.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check prerequisites first so failures are clear.
command -v {{REQUIRED_TOOL}} >/dev/null 2>&1 || { echo "Missing: {{REQUIRED_TOOL}}" >&2; exit 1; }

echo "== {{LAB_TITLE}} =="
# {{WHY_THIS_STEP}}
{{COMMAND}}

#!/usr/bin/env bash
# Remove everything setup.sh created. Safe to run more than once.
set -euo pipefail

MODE="{{RUNTIME_MODE}}"
CLUSTER_NAME="{{CLUSTER_NAME}}"

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
cd "$HERE"

case "$MODE" in
  compose)
    if command -v podman >/dev/null 2>&1; then COMPOSE="podman compose"; else COMPOSE="docker compose"; fi
    if [ -f .env ]; then
      $COMPOSE --env-file .env -f compose.yaml down --volumes
    else
      $COMPOSE -f compose.yaml down --volumes
    fi
    ;;
  kind)
    if command -v podman >/dev/null 2>&1; then export KIND_EXPERIMENTAL_PROVIDER=podman; fi
    kind delete cluster --name "$CLUSTER_NAME"
    ;;
  none)
    echo "Nothing to tear down."
    ;;
  *)
    echo "Unknown MODE: $MODE" >&2
    exit 1
    ;;
esac

rm -f .env
rm -rf "$ROOT/.venv"
echo "Teardown complete."

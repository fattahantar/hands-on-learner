#!/usr/bin/env bash
# Start the lab environment and wait until it is ready.
# MODE is one of: compose | kind | none  (set when the skill generates this file)
set -euo pipefail

MODE="{{RUNTIME_MODE}}"
CLUSTER_NAME="{{CLUSTER_NAME}}"
TIMEOUT_SECONDS=300

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
cd "$HERE"

need() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing prerequisite: $1. $2" >&2
    missing=1
  fi
}

missing=0
need curl "Install curl from your package manager."
# Python labs: a requirements.txt at the repo root means the labs need a virtualenv.
if [ -f "$ROOT/requirements.txt" ]; then
  need python3 "Install Python 3.9 or newer, including the venv module."
fi

COMPOSE=""
CONTAINER_CLI=""
if [ "$MODE" = "compose" ] || [ "$MODE" = "kind" ]; then
  if command -v podman >/dev/null 2>&1; then
    CONTAINER_CLI="podman"
    if [ "$MODE" = "compose" ]; then COMPOSE="podman compose"; fi
    if ! podman info >/dev/null 2>&1; then
      echo "Podman is installed but not running. On macOS run: podman machine start" >&2
      missing=1
    fi
  elif command -v docker >/dev/null 2>&1; then
    CONTAINER_CLI="docker"
    if [ "$MODE" = "compose" ]; then COMPOSE="docker compose"; fi
    docker info >/dev/null 2>&1 || { echo "Docker is installed but not running." >&2; missing=1; }
  else
    echo "Missing prerequisite: podman or docker." >&2
    missing=1
  fi
fi
if [ "$MODE" = "kind" ]; then
  need kind "See https://kind.sigs.k8s.io/docs/user/quick-start/"
  need kubectl "See https://kubernetes.io/docs/tasks/tools/"
fi
[ "$missing" -eq 0 ] || exit 1

# Create .env with random secrets on first run.
if [ -f .env.example ] && [ ! -f .env ]; then
  secret="$(openssl rand -hex 24)"
  sed "s/__GENERATED_BY_SETUP__/${secret}/g" .env.example > .env
  chmod 600 .env
  echo "Created infra/.env with generated secrets (git-ignored)."
fi

case "$MODE" in
  compose)
    $COMPOSE --env-file .env -f compose.yaml up -d
    echo "Waiting for {{HEALTH_URL}} (timeout ${TIMEOUT_SECONDS}s)..."
    end=$((SECONDS + TIMEOUT_SECONDS))
    until curl -fsS --max-time 3 "{{HEALTH_URL}}" >/dev/null 2>&1; do
      if [ "$SECONDS" -ge "$end" ]; then echo "Timed out waiting for health." >&2; exit 1; fi
      sleep 3
    done
    ;;
  kind)
    if [ "$CONTAINER_CLI" = "podman" ]; then export KIND_EXPERIMENTAL_PROVIDER=podman; fi
    if kind get clusters 2>/dev/null | grep -qx "$CLUSTER_NAME"; then
      echo "Cluster $CLUSTER_NAME already exists."
    else
      kind create cluster --config kind-cluster.yaml --wait "${TIMEOUT_SECONDS}s"
    fi
    kubectl --context "kind-${CLUSTER_NAME}" wait --for=condition=Ready nodes --all --timeout="${TIMEOUT_SECONDS}s"
    echo "kubectl context: kind-${CLUSTER_NAME} (your default context was not changed by this script's commands)"
    ;;
  none)
    echo "No infrastructure to start for this lab."
    ;;
  *)
    echo "Unknown MODE: $MODE" >&2
    exit 1
    ;;
esac

# Python labs always run inside a project virtualenv. Nothing is installed globally.
if [ -f "$ROOT/requirements.txt" ]; then
  [ -x "$ROOT/.venv/bin/python" ] || python3 -m venv "$ROOT/.venv"
  "$ROOT/.venv/bin/python" -m pip install --quiet --disable-pip-version-check -r "$ROOT/requirements.txt"
  echo "Python virtualenv ready: .venv (activate with: source .venv/bin/activate)"
fi

echo "Environment ready."
echo "{{SERVICE_URLS_HINT}}"

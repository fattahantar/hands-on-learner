#!/usr/bin/env bash
#
# Installer for the hands-on-learner skill (IBM Bob, Claude Code, Codex and Hermes).
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_NAME="hands-on-learner"
PAYLOAD=(SKILL.md references templates scripts LICENSE)

install_to() {
  local label="$1" target_dir="$2"
  echo "Installing to ${label}: ${target_dir}"
  mkdir -p "$target_dir"
  for item in "${PAYLOAD[@]}"; do
    if [ -e "$SCRIPT_DIR/$item" ]; then
      rm -rf "${target_dir:?}/$item"
      cp -R "$SCRIPT_DIR/$item" "$target_dir/"
    fi
  done
  chmod +x "$target_dir"/scripts/*.sh 2>/dev/null || true
  find "$target_dir/templates" -name '*.sh' -exec chmod +x {} + 2>/dev/null || true
  find "$target_dir/templates" -name '*.py' -exec chmod +x {} + 2>/dev/null || true
  echo "Installed ${label}."
}

show_help() {
  cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Options:
  --all               Install globally for IBM Bob, Claude Code, Codex and Hermes
  --bob               Install globally for IBM Bob       (~/.bob/skills)
  --claude            Install globally for Claude Code   (~/.claude/skills)
  --codex             Install globally for Codex         (~/.agents/skills)
  --hermes            Install globally for Hermes Agent  (~/.hermes/skills)
  --workspace-bob     Install into ./.bob/skills of the current directory
  --workspace-claude  Install into ./.claude/skills of the current directory
  --workspace-codex   Install into ./.agents/skills of the current directory
                      (Hermes has no per-workspace skills directory)
  --help, -h          Show this help
EOF
}

if [ "$#" -eq 0 ]; then
  show_help
  exit 0
fi

for arg in "$@"; do
  case "$arg" in
    --all)
      install_to "IBM Bob (global)" "$HOME/.bob/skills/$SKILL_NAME"
      install_to "Claude Code (global)" "$HOME/.claude/skills/$SKILL_NAME"
      install_to "Codex (global)" "$HOME/.agents/skills/$SKILL_NAME"
      install_to "Hermes (global)" "$HOME/.hermes/skills/$SKILL_NAME"
      ;;
    --bob) install_to "IBM Bob (global)" "$HOME/.bob/skills/$SKILL_NAME" ;;
    --claude) install_to "Claude Code (global)" "$HOME/.claude/skills/$SKILL_NAME" ;;
    --codex) install_to "Codex (global)" "$HOME/.agents/skills/$SKILL_NAME" ;;
    --hermes) install_to "Hermes (global)" "$HOME/.hermes/skills/$SKILL_NAME" ;;
    --workspace-bob) install_to "IBM Bob (workspace)" "$PWD/.bob/skills/$SKILL_NAME" ;;
    --workspace-claude) install_to "Claude Code (workspace)" "$PWD/.claude/skills/$SKILL_NAME" ;;
    --workspace-codex) install_to "Codex (workspace)" "$PWD/.agents/skills/$SKILL_NAME" ;;
    --help|-h) show_help; exit 0 ;;
    *)
      echo "Unknown option: $arg" >&2
      show_help >&2
      exit 1
      ;;
  esac
done

echo "Done. Start a new session in your assistant and ask it to help you learn something."

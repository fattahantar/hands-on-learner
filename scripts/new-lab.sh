#!/usr/bin/env bash
# Create the next lab folder for a level in a learning repository.
# Usage: scripts/new-lab.sh <learning-repo> <B|I|E> <slug>
#   B = Beginner, I = Intermediate, E = Expert
# The folder is named <level letter><two digits>_<slug>, for example B03_first_service.
# The number is the next free one for that level, so labs can be added at any time.
# The script only copies templates/example/ and fills the lab id and level.
# The agent fills every other {{PLACEHOLDER}} afterwards.
set -euo pipefail

SKILL="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

usage() {
  echo "Usage: $0 <learning-repo> <B|I|E> <slug>" >&2
  echo "  B = Beginner, I = Intermediate, E = Expert. Slug: lowercase letters, digits, underscores." >&2
  exit 2
}

[ "$#" -eq 3 ] || usage
REPO="$1"
LEVEL="$2"
SLUG="$3"

case "$LEVEL" in
  B) LEVEL_NAME="Beginner" ;;
  I) LEVEL_NAME="Intermediate" ;;
  E) LEVEL_NAME="Expert" ;;
  *) echo "Level must be B, I or E." >&2; usage ;;
esac

if [[ ! "$SLUG" =~ ^[a-z][a-z0-9_]{0,40}$ ]]; then
  echo "Slug must start with a lowercase letter and use only lowercase letters, digits and underscores (max 41 characters)." >&2
  exit 1
fi

[ -d "$REPO/examples" ] || { echo "Not a learning repository (no examples/ folder): $REPO" >&2; exit 1; }

# Find the highest number already used at this level.
last=0
for dir in "$REPO"/examples/"$LEVEL"[0-9][0-9]_*/; do
  [ -d "$dir" ] || continue
  name="$(basename "$dir")"
  num=$((10#${name:1:2}))
  if [ "$num" -gt "$last" ]; then last="$num"; fi
done
next=$((last + 1))
[ "$next" -le 99 ] || { echo "No free numbers left for level $LEVEL." >&2; exit 1; }

ID="$(printf '%s%02d' "$LEVEL" "$next")"
DEST="$REPO/examples/${ID}_${SLUG}"
[ ! -e "$DEST" ] || { echo "Already exists: $DEST" >&2; exit 1; }

mkdir -p "$DEST"
for src in "$SKILL"/templates/example/*; do
  [ -f "$src" ] || continue
  sed -e "s/{{LAB_ID}}/$ID/g" -e "s/{{LEVEL_NAME}}/$LEVEL_NAME/g" "$src" > "$DEST/$(basename "$src")"
done
chmod +x "$DEST"/*.sh

echo "$DEST"

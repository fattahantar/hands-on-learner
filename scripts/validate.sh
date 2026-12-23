#!/usr/bin/env bash
# Validate a generated learning repository.
# Usage: scripts/validate.sh <path-to-learning-repo>
# Exits non-zero if any check fails.
set -uo pipefail

ROOT="${1:-}"
if [ -z "$ROOT" ] || [ ! -d "$ROOT" ]; then
  echo "Usage: $0 <path-to-learning-repo>" >&2
  exit 2
fi
ROOT="$(cd "$ROOT" && pwd)"

failures=0
fail() { echo "FAIL  $1"; failures=$((failures + 1)); }
pass() { echo "PASS  $1"; }

# Search text files, ignoring vendored/third-party and VCS content.
search() {
  grep -rIn --exclude-dir=.git --exclude-dir=.venv --exclude-dir=vendor --exclude-dir=node_modules \
    --exclude='content.json' -E "$1" "$ROOT" 2>/dev/null
}

# 1. Required files.
for f in README.md .gitignore docs/00_architecture.md docs/01_cheatsheet.md docs/SOURCES.md; do
  [ -f "$ROOT/$f" ] && pass "exists: $f" || fail "missing: $f"
done
ls -d "$ROOT"/examples/*/ >/dev/null 2>&1 && pass "has at least one lab" || fail "no labs in examples/"

# 2. Every lab has a level-prefixed name, README.md and run.sh, and is listed in the root README.
for lab in "$ROOT"/examples/*/; do
  [ -d "$lab" ] || continue
  name="$(basename "$lab")"
  [[ "$name" =~ ^[BIE][0-9]{2}_[a-z0-9_]+$ ]] || fail "lab $name: name must look like B01_topic, I01_topic or E01_topic (B=Beginner, I=Intermediate, E=Expert)"
  grep -qF "examples/$name/" "$ROOT/README.md" 2>/dev/null || fail "lab $name: not listed in the README.md curriculum"
  [ -f "$lab/README.md" ] || fail "lab $name: missing README.md"
  [ -f "$lab/run.sh" ] || fail "lab $name: missing run.sh"
  [ -f "$lab/run.sh" ] && [ ! -x "$lab/run.sh" ] && fail "lab $name: run.sh not executable"
done

# 3. Unfilled template placeholders.
hits="$(search '\{\{[A-Z_]+\}\}' | grep -v 'tests/smoke.sh' || true)"
[ -z "$hits" ] && pass "no unfilled {{PLACEHOLDERS}}" || { fail "unfilled placeholders:"; echo "$hits" | head -10; }

# 4. Network binding: no 0.0.0.0 and no unqualified port publishing.
hits="$(search '0\.0\.0\.0' | grep -v 'validate.sh' || true)"
[ -z "$hits" ] && pass "no 0.0.0.0 binds" || { fail "0.0.0.0 found:"; echo "$hits" | head -10; }

hits=""
while IFS= read -r f; do
  bad="$(grep -nE '^\s*-\s*"?[0-9]+:[0-9]+' "$f" | grep -v '127\.0\.0\.1' || true)"
  [ -n "$bad" ] && hits="$hits$f: $bad"$'\n'
done < <(find "$ROOT" -type f \( -name 'compose*.y*ml' -o -name 'docker-compose*.y*ml' \) -not -path '*/.git/*' -not -path '*/.venv/*' 2>/dev/null)
[ -z "$hits" ] && pass "compose ports bound to 127.0.0.1" || { fail "compose ports not bound to 127.0.0.1:"; echo "$hits" | head -10; }

# 5. Unpinned images.
hits=""
while IFS= read -r f; do
  bad="$(grep -nE '^\s*image:\s*\S+:latest\s*$|^\s*image:\s*[^:[:space:]]+\s*$' "$f" || true)"
  [ -n "$bad" ] && hits="$hits$f: $bad"$'\n'
done < <(find "$ROOT" -type f \( -name '*.yaml' -o -name '*.yml' \) -not -path '*/.git/*' -not -path '*/.venv/*' -not -path '*/vendor/*')
[ -z "$hits" ] && pass "no unpinned container images" || { fail "unpinned images (latest or no tag):"; echo "$hits" | head -10; }

# 6. Hardcoded secrets.
hits="$(search '(password|passwd|secret|token|api[_-]?key)\s*[:=]\s*["'\'']?[A-Za-z0-9/+_-]{8,}' \
  | grep -viE '\.env\.example|__GENERATED|\$\{|\$\(|<[a-z_ -]+>|changeme|example|placeholder|your[-_]|SOURCES\.md' || true)"
[ -z "$hits" ] && pass "no obvious hardcoded secrets" || { fail "possible hardcoded secrets:"; echo "$hits" | head -10; }

# 7. Disabled TLS verification and curl|sh.
hits="$(search 'curl[^|]*\s(-k|--insecure)\b|verify\s*=\s*False|\|\s*(sudo\s+)?(ba)?sh\b' || true)"
[ -z "$hits" ] && pass "no disabled TLS verification or pipe-to-shell" || { fail "unsafe download or TLS pattern:"; echo "$hits" | head -10; }

# 8. Shell scripts have strict mode.
while IFS= read -r s; do
  grep -q 'set -[a-z]*e[a-z]*u\|set -euo pipefail' "$s" || fail "script lacks 'set -euo pipefail': ${s#"$ROOT"/}"
done < <(find "$ROOT" -type f -name '*.sh' -not -path '*/.git/*' -not -path '*/.venv/*' -not -path '*/vendor/*')

# 8b. Python must run in a virtualenv: no global, user or system-wide installs.
hits="$(search '(sudo\s+(-H\s+)?pip3?\s+install|pip3?\s+install\s+(.*\s)?--user|--break-system-packages)' | grep -v 'validate.sh' | grep -v 'references/' || true)"
[ -z "$hits" ] && pass "no global/user/system pip installs" || { fail "pip install outside a virtualenv:"; echo "$hits" | head -10; }

hits=""
while IFS= read -r f; do
  bad="$(grep -nE '(^|[[:space:];&|])(python3?\s+-m\s+)?pip3?\s+install' "$f" | grep -vE '\.venv|\$VENV|\$PY|\$\{?ROOT' || true)"
  [ -n "$bad" ] && hits="$hits${f#$ROOT/}: $bad"$'\n'
done < <(find "$ROOT" -type f -name '*.sh' -not -path '*/.git/*' -not -path '*/.venv/*' -not -path '*/vendor/*')
[ -z "$hits" ] && pass "scripts install Python packages only via the venv" || { fail "script runs pip outside the venv:"; echo "$hits" | head -10; }

pyfiles="$(find "$ROOT/examples" -type f -name '*.py' 2>/dev/null | head -1)"
if [ -n "$pyfiles" ]; then
  [ -f "$ROOT/requirements.txt" ] && pass "Python labs have requirements.txt" || fail "Python labs found but requirements.txt is missing"
  grep -q '\.venv' "$ROOT/.gitignore" 2>/dev/null && pass ".venv is git-ignored" || fail ".gitignore does not list .venv/"
  grep -qs 'venv' "$ROOT/infra/setup.sh" && pass "setup.sh creates the virtualenv" || fail "infra/setup.sh does not create a virtualenv"
  unpinned="$(grep -vE '^\s*(#|$)' "$ROOT/requirements.txt" 2>/dev/null | grep -vE '==' || true)"
  [ -z "$unpinned" ] && pass "requirements.txt fully pinned" || { fail "unpinned requirements:"; echo "$unpinned" | head -5; }
fi

# 8c. Version banner on every learning page, with an honest confidence value.
banner_files="$ROOT/README.md $ROOT/docs/00_architecture.md $ROOT/docs/01_cheatsheet.md $ROOT/docs/SOURCES.md"
for lab in "$ROOT"/examples/*/README.md; do [ -f "$lab" ] && banner_files="$banner_files $lab"; done
missing=""
for f in $banner_files; do
  [ -f "$f" ] || continue
  line="$(grep -m1 -E '^> \*\*Version:\*\*' "$f" || true)"
  if [ -z "$line" ]; then
    missing="$missing${f#$ROOT/}: no version banner"$'\n'
  elif ! grep -qE '\*\*Confidence:\*\* (Verified|Partial|Unverified)( \||$)' <<<"$line"; then
    missing="$missing${f#$ROOT/}: Confidence must be Verified, Partial or Unverified"$'\n'
  elif grep -qE '\*\*Version:\*\* [^|]*(latest|TBD|\?\?)' <<<"$line"; then
    missing="$missing${f#$ROOT/}: version must be exact (or 'unknown'), not 'latest'"$'\n'
  fi
done
[ -z "$missing" ] && pass "version banner present with valid confidence" || { fail "version banner problems:"; echo "$missing" | head -10; }

# Unverified material must say what is unverified.
if grep -qlE '\*\*Confidence:\*\* (Unverified|Partial)' $banner_files 2>/dev/null; then
  grep -qsE '(^|[^`])UNVERIFIED:|^\s*[-*|].*\bUNVERIFIED\b[^`]|^Not yet verified' "$ROOT/docs/SOURCES.md" "$ROOT/docs/01_cheatsheet.md" "$ROOT"/examples/*/README.md \
    && pass "unverified material is marked" || fail "Confidence is Unverified/Partial but nothing is marked UNVERIFIED"
fi

# 8d. Company-policy disclaimer in the root README.
grep -qiE 'Disclaimer: work laptops and company polic' "$ROOT/README.md" 2>/dev/null \
  && pass "company-policy disclaimer present" || fail "README.md lacks the work-laptop / company-policy disclaimer"

# 9. Broken relative Markdown links.
broken=""
while IFS= read -r md; do
  dir="$(dirname "$md")"
  while IFS= read -r link; do
    target="${link%%#*}"
    case "$target" in ""|http*|mailto:*|\#*) continue ;; esac
    [ -e "$dir/$target" ] || broken="$broken${md#$ROOT/} -> $link"$'\n'
  done < <(grep -oE '\]\([^)]+\)' "$md" | sed -E 's/^\]\((.*)\)$/\1/' | awk '{print $1}')
done < <(find "$ROOT" -type f -name '*.md' -not -path '*/.git/*' -not -path '*/.venv/*' -not -path '*/vendor/*')
[ -z "$broken" ] && pass "no broken relative links" || { fail "broken relative links:"; echo "$broken" | head -10; }

# 10. Directories that need explanations have a README.
for d in docs infra tests ui; do
  [ -d "$ROOT/$d" ] && [ ! -f "$ROOT/$d/README.md" ] && fail "directory $d/ lacks README.md"
done

echo
if [ "$failures" -eq 0 ]; then
  echo "All checks passed."
else
  echo "$failures check(s) failed."
  exit 1
fi

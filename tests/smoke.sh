#!/usr/bin/env bash
# Smoke test for the skill itself.
# Builds a throwaway learning repo from the templates, fills the placeholders with
# sample values, then checks that the validator and dashboard behave.
set -euo pipefail

SKILL="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
SERVER_PID=""
cleanup() {
  if [ -n "$SERVER_PID" ]; then kill "$SERVER_PID" 2>/dev/null || true; wait "$SERVER_PID" 2>/dev/null || true; fi
  rm -rf "$WORK"
}
trap cleanup EXIT

LAB="$WORK/learning-demo"
step() { echo "== $1"; }

step "frontmatter of SKILL.md"
head -1 "$SKILL/SKILL.md" | grep -qx -- '---'
grep -q '^name: hands-on-learner$' "$SKILL/SKILL.md"
grep -q '^description: ' "$SKILL/SKILL.md"

step "every reference file named in SKILL.md exists"
for ref in $(grep -oE 'references/[a-z-]+\.md' "$SKILL/SKILL.md" | sort -u); do
  [ -f "$SKILL/$ref" ] || { echo "missing $ref"; exit 1; }
done

step "SKILL.md asks the learner's level and references the levels playbook"
grep -q 'ask the learner.s level' "$SKILL/SKILL.md"
grep -q 'Beginner, Intermediate or Expert' "$SKILL/SKILL.md"
grep -q 'references/learner-levels.md' "$SKILL/SKILL.md"
for lvl in Beginner Intermediate Expert; do grep -q "$lvl" "$SKILL/references/learner-levels.md"; done

step "SKILL.md handles failed research and states versions"
grep -q 'references/research-fallback.md' "$SKILL/SKILL.md"
grep -q 'Never crash on missing research' "$SKILL/SKILL.md"
for word in Verified Partial Unverified 'No usable sources' 'version banner'; do grep -q "$word" "$SKILL/references/research-fallback.md"; done

step "company-policy rule and disclaimers exist"
grep -q 'Company policy comes first' "$SKILL/SKILL.md"
grep -q 'Disclaimer: work laptops and company policy' "$SKILL/README.md"
grep -q 'Disclaimer: work laptops and company policy' "$SKILL/templates/repo-skeleton/README.md"

step "assemble a sample learning repo from templates"
mkdir -p "$LAB/examples" "$LAB/infra" "$LAB/ui"
cp -R "$SKILL/templates/repo-skeleton/." "$LAB/"
mv "$LAB/gitignore.template" "$LAB/.gitignore"
cp "$SKILL/templates/infra/README.md" "$SKILL/templates/infra/setup.sh" "$SKILL/templates/infra/teardown.sh" \
   "$SKILL/templates/infra/compose.yaml" "$SKILL/templates/infra/.env.example" "$LAB/infra/"
bash "$SKILL/scripts/new-lab.sh" "$LAB" B demo >/dev/null
[ -f "$LAB/examples/B01_demo/README.md" ] && [ -x "$LAB/examples/B01_demo/run.sh" ]
grep -q '^# Lab B01: ' "$LAB/examples/B01_demo/README.md"
grep -q '^\*\*Level:\*\* Beginner\.' "$LAB/examples/B01_demo/README.md"
cp "$SKILL/templates/ui/"*.py "$SKILL/templates/ui/"*.sh "$SKILL/templates/ui/"*.html \
   "$SKILL/templates/ui/"*.js "$SKILL/templates/ui/"*.css "$SKILL/templates/ui/"*.json "$SKILL/templates/ui/README.md" "$LAB/ui/"

step "validator reports unfilled placeholders on a raw template copy"
if bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null 2>&1; then
  echo "validator should have failed on raw templates"; exit 1
fi

step "fill placeholders with sample values"
find "$LAB" -type f \( -name '*.md' -o -name '*.sh' -o -name '*.yaml' -o -name '*.json' -o -name '*.html' \) \
  -not -path '*/vendor/*' -print0 | while IFS= read -r -d '' f; do
  sed -E -i.bak -e 's/\{\{CONFIDENCE\}\}/Verified/g' -e 's/\{\{DATE\}\}/2026-01-01/g' -e 's/\{\{TECH_VERSION\}\}/1.0.0/g' \
    -e 's/\{\{LAB_ID\}\}/B01/g' -e 's/\{\{LEVEL_NAME\}\}/Beginner/g' \
    -e 's/\{\{[A-Z_]+\}\}/demo/g' "$f" && rm -f "$f.bak"
done
# Make the sample compliant with the policy checks.
sed -i.bak -E 's#image: demo:demo#image: demo/app:1.0.0#; s#"127\.0\.0\.1:demo:demo"#"127.0.0.1:8081:8081"#' "$LAB/infra/compose.yaml" && rm -f "$LAB/infra/compose.yaml.bak"
sed -i.bak 's#^MODE="demo"#MODE="none"#' "$LAB/infra/setup.sh" "$LAB/infra/teardown.sh" && rm -f "$LAB"/infra/*.bak
sed -i.bak 's#"demo" >/dev/null#"true" >/dev/null#' "$LAB/examples/B01_demo/run.sh" && rm -f "$LAB"/examples/B01_demo/*.bak
chmod +x "$LAB"/infra/*.sh "$LAB"/examples/*/*.sh "$LAB"/tests/*.sh "$LAB"/ui/*.sh "$LAB"/ui/*.py

step "shellcheck on the filled sample scripts (skipped if shellcheck is not installed)"
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck --severity=warning "$LAB"/infra/*.sh "$LAB"/examples/*/*.sh "$LAB"/tests/*.sh "$LAB"/ui/*.sh
else
  echo "shellcheck not installed, skipped"
fi

step "validator passes on the filled sample"
bash "$SKILL/scripts/validate.sh" "$LAB"

step "validator catches a 0.0.0.0 bind"
printf 'host: 0.0.0.0\n' > "$LAB/bad.yaml"
if bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null 2>&1; then echo "should have failed"; exit 1; fi
rm -f "$LAB/bad.yaml"

step "Python labs: venv created by setup.sh, lab runs through it, teardown removes it"
grep -q 'references/python-venv.md' "$SKILL/SKILL.md"
printf '# no third-party packages needed\n' > "$LAB/requirements.txt"
printf 'print("hello from venv")\n' > "$LAB/examples/B01_demo/main.py"
printf '#!/usr/bin/env bash\nset -euo pipefail\nHERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"\nPY="$HERE/../../.venv/bin/python"\n[ -x "$PY" ] || { echo "no venv" >&2; exit 1; }\n"$PY" "$HERE/main.py"\n' > "$LAB/examples/B01_demo/run.sh"
chmod +x "$LAB/examples/B01_demo/run.sh"
if "$LAB/examples/B01_demo/run.sh" >/dev/null 2>&1; then echo "run.sh must fail before setup"; exit 1; fi
bash "$LAB/infra/setup.sh" >/dev/null
[ -x "$LAB/.venv/bin/python" ]
[ "$("$LAB/examples/B01_demo/run.sh")" = "hello from venv" ]
out="$(bash "$SKILL/scripts/validate.sh" "$LAB")"
grep -q 'PASS  requirements.txt fully pinned' <<<"$out"
printf 'requests\n' >> "$LAB/requirements.txt"
if bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null 2>&1; then echo "validator should reject unpinned requirements"; exit 1; fi
sed -i.bak '$d' "$LAB/requirements.txt" && rm -f "$LAB/requirements.txt.bak"
printf 'pip install --user requests\n' > "$LAB/bad.md"
if bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null 2>&1; then echo "validator should reject pip --user"; exit 1; fi
rm -f "$LAB/bad.md"
bash "$LAB/infra/teardown.sh" >/dev/null
[ ! -e "$LAB/.venv" ]
rm -f "$LAB/requirements.txt" "$LAB/examples/B01_demo/main.py"

step "version banner: validator requires it, rejects bad confidence, and demands UNVERIFIED markers"
sed -i.bak 's/\*\*Confidence:\*\* Verified/**Confidence:** Maybe/' "$LAB/docs/00_architecture.md" && rm -f "$LAB/docs/00_architecture.md.bak"
if bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null 2>&1; then echo "validator should reject Confidence: Maybe"; exit 1; fi
sed -i.bak 's/\*\*Confidence:\*\* Maybe/**Confidence:** Verified/' "$LAB/docs/00_architecture.md" && rm -f "$LAB/docs/00_architecture.md.bak"
sed -i.bak '/^> \*\*Version:\*\*/d' "$LAB/docs/01_cheatsheet.md" && rm -f "$LAB/docs/01_cheatsheet.md.bak"
if bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null 2>&1; then echo "validator should reject a missing banner"; exit 1; fi
sed -i.bak '1a\
\
> **Version:** demo 1.0.0 | **Checked:** 2026-01-01 | **Confidence:** Verified | Newer or older releases may differ. See [SOURCES](SOURCES.md).' "$LAB/docs/01_cheatsheet.md" && rm -f "$LAB/docs/01_cheatsheet.md.bak"
bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null
sed -i.bak 's/\*\*Confidence:\*\* Verified/**Confidence:** Unverified/' "$LAB/docs/00_architecture.md" && rm -f "$LAB/docs/00_architecture.md.bak"
if bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null 2>&1; then echo "Unverified without markers should fail"; exit 1; fi
printf '\nUNVERIFIED: flag --x was not confirmed.\n' >> "$LAB/docs/SOURCES.md"
bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null
sed -i.bak 's/\*\*Confidence:\*\* Unverified/**Confidence:** Verified/' "$LAB/docs/00_architecture.md" && rm -f "$LAB/docs/00_architecture.md.bak"

step "validator rejects a generated README without the disclaimer"
cp "$LAB/README.md" "$WORK/README.bak"
sed -i.bak '/Disclaimer: work laptops/d' "$LAB/README.md" && rm -f "$LAB/README.md.bak"
if bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null 2>&1; then echo "validator should require the disclaimer"; exit 1; fi
cp "$WORK/README.bak" "$LAB/README.md"

step "labs: new-lab.sh numbers per level and rejects bad input"
new_lab_dir="$(bash "$SKILL/scripts/new-lab.sh" "$LAB" E expert_probe)"
[ "$(basename "$new_lab_dir")" = "E01_expert_probe" ]
[ "$(basename "$(bash "$SKILL/scripts/new-lab.sh" "$LAB" I intermediate_probe)")" = "I01_intermediate_probe" ]
[ "$(basename "$(bash "$SKILL/scripts/new-lab.sh" "$LAB" B second_probe)")" = "B02_second_probe" ]
if bash "$SKILL/scripts/new-lab.sh" "$LAB" X nope >/dev/null 2>&1; then echo "new-lab.sh must reject an unknown level"; exit 1; fi
if bash "$SKILL/scripts/new-lab.sh" "$LAB" B Bad-Slug >/dev/null 2>&1; then echo "new-lab.sh must reject a bad slug"; exit 1; fi
if bash "$SKILL/scripts/new-lab.sh" "$WORK" B nope >/dev/null 2>&1; then echo "new-lab.sh must reject a directory without examples/"; exit 1; fi
for d in E01_expert_probe I01_intermediate_probe B02_second_probe; do
  sed -E -i.bak -e 's/\{\{CONFIDENCE\}\}/Verified/g' -e 's/\{\{DATE\}\}/2026-01-01/g' -e 's/\{\{TECH_VERSION\}\}/1.0.0/g' \
    -e 's/\{\{[A-Z_]+\}\}/demo/g' "$LAB/examples/$d/README.md" "$LAB/examples/$d/run.sh" "$LAB/examples/$d/verify.sh"
  rm -f "$LAB/examples/$d"/*.bak
done

step "labs: validator requires level-prefixed names and a README curriculum entry"
if bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null 2>&1; then echo "validator should require new labs in the README"; exit 1; fi
printf '\n| [I01](examples/I01_intermediate_probe/README.md) | Intermediate | probe | 5 min |\n| [E01](examples/E01_expert_probe/README.md) | Expert | probe | 5 min |\n| [B02](examples/B02_second_probe/README.md) | Beginner | probe | 5 min |\n' >> "$LAB/README.md"
bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null
mkdir "$LAB/examples/01_old" && cp "$LAB/examples/B01_demo/README.md" "$LAB/examples/B01_demo/run.sh" "$LAB/examples/01_old/"
printf '\n[old](examples/01_old/README.md)\n' >> "$LAB/README.md"
if bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null 2>&1; then echo "validator should reject an unprefixed lab name"; exit 1; fi
rm -rf "$LAB/examples/01_old"
sed -i.bak '$d' "$LAB/README.md" && rm -f "$LAB/README.md.bak"
sed -i.bak '$d' "$LAB/README.md" && rm -f "$LAB/README.md.bak"
bash "$SKILL/scripts/validate.sh" "$LAB" >/dev/null

step "dashboard: labs are ordered Beginner, Intermediate, Expert with level headings"
python3 "$LAB/ui/build.py" >/dev/null
python3 - "$LAB/ui/content.json" <<'PY'
import json, sys
pages = json.load(open(sys.argv[1]))["pages"]
labs = [p for p in pages if p["group"] == "Labs"]
ids = [p["path"].split("/")[1][:3] for p in labs]
assert ids == ["B01", "B02", "I01", "E01"], ids
levels = [p.get("level") for p in labs]
assert levels == ["Beginner", "Beginner", "Intermediate", "Expert"], levels
PY
grep -q 'p.level' "$LAB/ui/app.js"

step "dashboard: files linked from pages are embedded, and nothing else"
LINKS="$WORK/links-demo"
mkdir -p "$LINKS/ui" "$LINKS/infra" "$LINKS/examples/B01_x"
cp "$SKILL/templates/ui/build.py" "$LINKS/ui/"
printf 'replicas: 1\n' > "$LINKS/examples/B01_x/values.yaml"
printf 'export A=1\n' > "$LINKS/infra/env.sh"
printf 'TOKEN=not-a-real-secret\n' > "$LINKS/.env"
printf 'a: 1\n' > "$LINKS/examples/B01_x/unlinked.yaml"
printf 'a: 1\n' > "$LINKS/examples/B01_x/fenced.yaml"
printf '# Root\n\n[env](.env) [passwd](../../../../etc/passwd) [dir](infra/)\n' > "$LINKS/README.md"
printf '# Infra\n\n[env.sh](env.sh)\n' > "$LINKS/infra/README.md"
printf '# Lab\n\n[values](values.yaml) [missing](nope.yaml) [infra env](../../infra/env.sh) [up](../../.env)\n\n```md\n[x](fenced.yaml)\n```\n' > "$LINKS/examples/B01_x/README.md"
python3 "$LINKS/ui/build.py" >/dev/null
python3 - "$LINKS/ui/content.json" <<'PY'
import json, sys
data = json.load(open(sys.argv[1]))
paths = sorted(f["path"] for f in data["files"])
assert paths == ["examples/B01_x/values.yaml", "infra/env.sh"], paths
assert all("TOKEN" not in f["text"] for f in data["files"])
PY
grep -q 'files.some' "$LAB/ui/app.js"
grep -q 'classList.add("unavailable")' "$LAB/ui/app.js"

step "dashboard: build.py produces content.json"
python3 "$LAB/ui/build.py"
python3 -c "import json,sys; d=json.load(open('$LAB/ui/content.json')); assert len(d['pages'])>=3, d"

step "dashboard: server binds to 127.0.0.1, serves allowlist, rejects traversal"
python3 "$LAB/ui/serve.py" >"$WORK/server.log" 2>&1 &
SERVER_PID=$!
url=""
for _ in $(seq 1 20); do
  url="$(grep -oE 'http://127\.0\.0\.1:[0-9]+' "$WORK/server.log" | head -1 || true)"
  [ -n "$url" ] && break
  sleep 0.3
done
[ -n "$url" ] || { cat "$WORK/server.log"; echo "server did not start"; exit 1; }
[ "$(curl -s -o /dev/null -w '%{http_code}' "$url/")" = "200" ]
[ "$(curl -s -o /dev/null -w '%{http_code}' "$url/content.json")" = "200" ]
[ "$(curl -s -o /dev/null -w '%{http_code}' --path-as-is "$url/../serve.py")" = "404" ]
[ "$(curl -s -o /dev/null -w '%{http_code}' "$url/serve.py")" = "404" ]
curl -sI "$url/" | grep -qi '^content-security-policy:'
[ "$(curl -s -o /dev/null -w '%{http_code}' "$url/favicon.ico")" = "204" ]

step "dashboard: JavaScript syntax"
if command -v node >/dev/null 2>&1; then node --check "$LAB/ui/app.js"; else echo "node not installed, skipped"; fi

step "installer: every agent lands in the right directory (temporary HOME, nothing real is touched)"
FAKE_HOME="$WORK/home"
mkdir -p "$FAKE_HOME" "$WORK/ws"
HOME="$FAKE_HOME" bash "$SKILL/install.sh" --all >/dev/null
for dir in .bob/skills .claude/skills .agents/skills .hermes/skills; do
  t="$FAKE_HOME/$dir/hands-on-learner"
  [ -f "$t/SKILL.md" ] && [ -d "$t/references" ] && [ -d "$t/templates" ] && [ -x "$t/scripts/validate.sh" ] \
    || { echo "install incomplete in $dir"; exit 1; }
done
(cd "$WORK/ws" && HOME="$FAKE_HOME" bash "$SKILL/install.sh" --workspace-codex >/dev/null)
[ -f "$WORK/ws/.agents/skills/hands-on-learner/SKILL.md" ]
if HOME="$FAKE_HOME" bash "$SKILL/install.sh" --workspace-hermes >/dev/null 2>&1; then echo "--workspace-hermes should not exist"; exit 1; fi
bash "$SKILL/install.sh" --help >/dev/null

echo
echo "All skill smoke tests passed."

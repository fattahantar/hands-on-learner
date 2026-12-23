# Adding Labs to an Existing Learning Repo

Use this when the learner already has a `learning-<tech>/` repo and asks for more. Examples: "add intermediate labs", "I finished the beginner labs, what next?", "add a lab on failover", "add 2 more labs about security". This path appends labs. It does not regenerate the repo, the infrastructure or the docs, and it never renumbers or deletes existing labs.

## Naming

Every lab folder is `<level letter><two digits>_<slug>`:

| Letter | Level | Example |
|---|---|---|
| `B` | Beginner | `B01_hello_world`, `B02_core_concepts` |
| `I` | Intermediate | `I01_realistic_setup`, `I02_failure_handling` |
| `E` | Expert | `E01_internals`, `E02_scale_test` |

Numbers restart at 01 for each level. Order in the dashboard and README is Beginner, then Intermediate, then Expert, each by number. Prefixes never change once published, so progress checkmarks and links keep working.

## Steps

### 1. Read the repo first (read-only)

- Root `README.md`: tech, version banner, runtime, levels covered, curriculum table.
- `docs/SOURCES.md`: what was verified and when, and the research log.
- `examples/`: the existing lab folders, and `ls` of one lab to see the style used.
- `infra/`: the runtime and what is already set up. Reuse it. Do not reinstall or change infra unless a new lab truly needs it, and then say so in the plan.
- Check whether `.venv` and `requirements.txt` exist for Python labs.

### 2. Understand the request

Work out these four things. Ask only about what is unclear, using your agent's question tool when available:

| Question | Notes |
|---|---|
| Which level? | One or more of Beginner, Intermediate, Expert. "Beginner to intermediate" means a bridge: add Intermediate labs that build on the last Beginner lab |
| How many? | Default 2 to 3 per request. Follow `learner-levels.md` for the total per level. Do not pad |
| Which topics? | Use the learner's topics first. Otherwise suggest topics the existing curriculum does not cover yet, such as failure handling, security, scaling, observability or integration |
| Does it need anything new? | A new image, tool, port or extra Python package. If yes, say what, and repeat the company-policy reminder (rule 9 in `SKILL.md`) |

### 3. Check that the research is still valid

- Read the version banner. If the check date is older than about 90 days, or the learner says a new release is out, do a quick re-check of the latest stable version following `research-playbook.md`.
- If the version has not changed, new labs reuse the existing banner (same version and confidence).
- If it has changed, ask: keep the labs on the existing version (recommended for consistency), or move to the new one. Never put two different versions in one repo silently. If research fails, follow `research-fallback.md` and mark the new labs `Unverified`.
- Record new sources and anything that failed in `docs/SOURCES.md`.

### 4. Propose and confirm (required)

Show a short plan before creating anything. List each new lab as `ID title: goal (time)`, for example `I01 Multi-listener setup: expose two ports and route between them (25 min)`. Say which existing labs they build on, whether infra or `requirements.txt` changes, and what depth the level implies. Wait for the learner to confirm or change it. If the learner already gave an exact list ("add these three labs"), confirm only the parts they left open.

### 5. Build

- Create each lab folder with `scripts/new-lab.sh <repo> <B|I|E> <slug>`. It picks the next free number for that level, copies `templates/example/`, and fills `LAB_ID` and `LEVEL_NAME`. Then fill the remaining placeholders.
- Shape each lab to its level: Beginner labs include `## Hints`, Intermediate labs are open-ended, Expert labs have a goal, constraints, `verify.sh` and a separate `solution.md`. See `learner-levels.md`.
- The first lab of a higher level should say in `Needs:` which earlier labs to finish. If the learner skipped the earlier levels, add a short recap at the top of the lab. Do not copy the earlier lab.
- Reuse the existing setup. A lab that needs something new adds it in the least invasive way (a new compose service, a new pinned requirement) and updates `infra/` and `docs/01_cheatsheet.md` accordingly.
- Run each lab's `run.sh` and `verify.sh` where the runtime is available. Paste real output. Otherwise write `Not yet verified`.

### 6. Update the repo

- Root `README.md`: add one row per new lab to the curriculum table (`| [ID Title](examples/ID_slug/README.md) | Level | goal | time |`). Keep the rows in level order. Update the `Level` line to list every level present, for example `Beginner, Intermediate`.
- `docs/00_architecture.md` and `docs/01_cheatsheet.md`: add concepts, commands and errors the new labs introduce. Add glossary terms.
- Run `python3 ui/build.py` so the dashboard picks up the new labs.
- Run `scripts/validate.sh <repo>` from this skill and fix every failure. It checks the prefix naming and that each lab is listed in the README.
- If the repo is under git, offer to commit the new labs. Do not commit without agreement.

### 7. Report

Say which labs were added, which ran and which did not, any infra or version change, and what the next level or topic could be. Remind the learner they can ask again at any time.

## Rules

- Never rename, renumber or delete existing labs. If an old lab has no prefix (from an earlier version of this skill), offer to rename it (`01_hello` becomes `B01_hello`), update the README links, and ask before doing it.
- One request can add labs at several levels. Create them in level order.
- Keep each lab runnable on its own after the infra is up.
- Same security rules as always (`security-checklist.md`).

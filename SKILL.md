---
name: hands-on-learner
description: Use when the user wants to learn a new technology, framework, tool, database, API or architecture by doing, or asks to add more labs (for example intermediate or expert ones) to an existing learning repo. Researches official docs, proposes learning options for the user to confirm, scaffolds a learning repo, optionally installs the tech locally (Podman/Docker/Kind/Minikube), builds progressive runnable labs named by level (B01, I01, E01) with READMEs and Mermaid diagrams, and generates a local learning dashboard.
---

# Hands-On Learner

Turn any technology into a verified, hands-on learning lab. The learner stays in control: you propose, they confirm, then you build.

## Operating rules (always apply)

1. **Propose, then confirm.** Never create files, install software or start containers before the learner approves the plan (Step 2). Never skip a confirmation because "it is probably fine".
2. **Easiest path first.** Recommend the simplest option that teaches the core ideas. Explain the trade-off of the others in one line each. If the user names a specific tool (for example "use kind" or "use podman"), use it without re-asking.
3. **Ground everything in sources.** Use official docs, release notes and upstream repos, plus any links the user gives you. Record each source in `docs/SOURCES.md` with version and date. If you cannot verify a command, API field or version, mark it `UNVERIFIED` in the docs. Never invent flags or values.
4. **Never crash on missing research, and always show the version.** If search or fetch tools fail or return too little, do not stop and do not guess silently. Log the failure, try the fallback ladder, then offer the learner alternatives (share docs, give the version, continue Unverified, concepts only, a related technology). Every learning page carries a version banner with the target version, check date and confidence (`Verified`, `Partial`, `Unverified`). See `references/research-fallback.md`.
5. **Verify before claiming.** A lab is "working" only if you ran it and captured the real output. If you could not run something, say so plainly in the final summary.
6. **Secure by default.** Read `references/security-checklist.md` before writing any infra, script or UI file.
7. **Python always runs in a virtualenv.** When the labs use Python (no containers or cluster, or Python alongside them), create a project `.venv`, install pinned packages from `requirements.txt` into it only, and run every lab through it. Never `pip install` globally, with `--user`, with `sudo`, or with `--break-system-packages`. See `references/python-venv.md`.
8. **Minimal footprint.** Create files only inside the learning repo. Tell the user before touching anything outside it (global installs, kube contexts, system packages).
9. **Company policy comes first.** Before suggesting or running any install (Podman, Docker, kind, minikube, kubectl, helm, language toolchains, browser assets) or pulling images, say once that on a work-issued or managed laptop the learner must follow their company's policy on which tools may be installed. Ask whether the machine is a work device and whether the tool is approved. If the learner is unsure or says it is not allowed, do not install it. Offer alternatives: "files only", a runtime that is already installed and approved, a personal or sandbox environment, or concepts only. Never try to bypass restrictions (no proxies, no policy workarounds, no `sudo`).

## Workflow

### Step 1: Discover (read-only)

- Detect tooling without changing anything: `podman`, `docker`, `kind`, `minikube`, `kubectl`, `helm`, `python3`, `node`, plus available RAM/CPU if easy to get.
- Research the topic following `references/research-playbook.md`: official docs, quickstart, latest stable version and its release date, supported local-run options, known prerequisites.
- If any search or fetch fails, follow `references/research-fallback.md`. Pick the research mode (Verified, Partial or Unverified) and the target version now.
- Decide what the technology actually needs. Many topics need no cluster or containers at all (a CLI or library is enough).

### Step 2: Ask the level, then present options and get confirmation

**First, ask the learner's level** (Beginner, Intermediate or Expert) as its own question, plus one short question about the prerequisites they already know. Follow `references/learner-levels.md`. The level changes how many labs you build, how much you explain and how hard the challenges are, so do not guess it.

Then present a short plan and ask the learner to confirm or change it. Use your agent's question tool when available. Cover all of these, marking your recommended choice and why:

| Decision | Offer |
|---|---|
| Target version and research mode | The version the labs target, the check date, and Verified, Partial or Unverified. If research was limited, say what is missing and offer the alternatives from `references/research-fallback.md` |
| Level | The level already chosen, shown so it can be corrected |
| Runtime | Only options that fit the tech and are detected locally, for example: none (CLI/library only), Podman or Docker Compose, Kind, Minikube, existing cluster. Recommend the lightest one that works. |
| Install | Install locally now, or generate files only and let the learner run them. State the company-policy reminder here (rule 9) and ask whether the tools are approved on this machine |
| Language / SDK | Only if several are supported |
| Lab outline | Lab ids and titles with one line each, for example `B01 Hello world`, `I01 Realistic setup`. Count and depth follow the level. If the learner wants a range such as Beginner to Intermediate, list both sets |
| Location | Directory name, default `learning-<tech>/` |

Wait for the answer. Apply their changes, then continue. See `references/infra-playbook.md` for how to choose the recommended runtime.

### Step 3: Scaffold the repository

- Create `learning-<tech>/` by copying `templates/repo-skeleton/` and filling `{{PLACEHOLDER}}` tokens (see `references/templates-guide.md`).
- Run `git init` in the new repo and make an initial commit only if the learner agreed.

### Step 4: Write the knowledge docs

- Put the version banner under the title of every page you write (see `references/research-fallback.md`).
- `docs/00_architecture.md`: concepts, components, data flow, a Mermaid diagram, glossary.
- `docs/01_cheatsheet.md`: key commands, config template, common errors.
- `docs/SOURCES.md`: every source with URL, version and retrieval date, plus a research log of what failed and what was used instead.

### Step 5: Infrastructure (only if confirmed)

- Copy and fill `templates/infra/` for the chosen runtime.
- Pin image tags and chart versions to what you verified in research.
- If asked to install now: run prerequisite checks, run `infra/setup.sh`, wait for health, and capture the output. If it fails, diagnose and fix, or report clearly.
- Always provide `infra/teardown.sh`.
- If the runtime is "none" and the labs are Python code, still generate `infra/setup.sh` and `infra/teardown.sh`. Setup creates `.venv` and installs `requirements.txt`. Follow `references/python-venv.md`.

### Step 6: Build progressive labs

Name every lab by level: `B01_topic` (Beginner), `I01_topic` (Intermediate), `E01_topic` (Expert), numbered from 01 within each level. Create each one with `scripts/new-lab.sh <repo> <B|I|E> <slug>`, which copies `templates/example/` and picks the next free number, then fill the remaining placeholders. Follow `references/example-design.md`: each lab has a goal, a diagram, a `run.sh`, expected output captured from a real run, and a "Try this" challenge. Each lab builds on the previous one. Shape the labs to the learner's level using `references/learner-levels.md`.

### Step 7: Docs and dashboard

- Root `README.md` with prerequisites, architecture diagram, curriculum table and a 3-step quickstart.
- A `README.md` in every directory that contains something a learner needs to understand (`infra/`, `docs/`, `tests/`, each lab).
- Copy `templates/ui/` to `ui/`, run `ui/fetch-vendor.sh` to download the pinned Mermaid and Marked files, then `python3 ui/build.py` to generate `ui/content.json` from the repo. Do not hand-write per-lab HTML.

### Step 8: Validate and report

- Run `scripts/validate.sh <learning-repo>` from this skill. Fix every failure.
- Run each lab's `run.sh` where the runtime is available.
- Report to the learner:
  - what was created (short tree),
  - what ran and what did not,
  - how to start the dashboard: `python3 ui/serve.py`,
  - how to tear everything down,
  - the suggested first lab,
  - that more labs can be added later, for example "add intermediate labs".

### Adding labs later (existing learning repo)

When the learner asks for more labs, a higher level, or a new topic in a repo that already exists, follow `references/extend-labs.md`. Read the repo first, ask only what is unclear, check the version is still valid, propose the new labs and wait for confirmation (rule 1 still applies), then build them with `scripts/new-lab.sh`, update the README curriculum, run `ui/build.py` and `scripts/validate.sh`. Never regenerate the repo, renumber or delete existing labs.

## Reference files (load only when needed)

| File | Use it for |
|---|---|
| `references/research-playbook.md` | Source priority, version pinning, recording sources |
| `references/research-fallback.md` | Failed searches, low-data modes, alternatives, version banner |
| `references/infra-playbook.md` | Choosing and configuring Podman/Docker/Kind/Minikube |
| `references/python-venv.md` | Virtualenv rules for Python labs |
| `references/learner-levels.md` | Asking the level and adapting labs, docs and challenges to it |
| `references/example-design.md` | Lab structure, naming and curriculum rules |
| `references/extend-labs.md` | Adding more labs, or a higher level, to an existing repo |
| `references/security-checklist.md` | Mandatory security rules for generated content |
| `references/templates-guide.md` | Every template file and placeholder |

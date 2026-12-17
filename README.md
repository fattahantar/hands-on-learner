# hands-on-learner

An agent skill that turns any technology into a hands-on learning lab. You say what you want to learn. The agent researches the official docs, **proposes options for you to confirm**, then builds a repository with runnable labs, optional local infrastructure, documentation with diagrams, and a local learning dashboard.

Works with **Claude Code**, **Codex**, **Hermes Agent** and **Bob**.

> **Disclaimer: work laptops and company policy.** Labs may need tools such as Podman, Docker, kind, minikube, Kubernetes access or a Python toolchain, and may download images and packages. If you use a work-issued or managed device, check your company's policies first and get approval where required. Install only tools your organization permits. If a tool is not allowed, use a different runtime (for example a personal machine, a sandbox or cloud environment you are approved to use) or ask for "files only" and read the labs without running them. You are responsible for compliance. The authors give no warranty (see [LICENSE](LICENSE)).

## How it works

```mermaid
flowchart LR
    A[You: I want to learn X] --> B[Discover<br/>detect tools, read docs]
    B --> C[Propose options<br/>runtime, level, labs]
    C -->|you confirm| D[Scaffold repo]
    D --> E[Docs + diagrams]
    E --> F[Infra<br/>Podman / Docker / kind / none]
    F --> G[Progressive labs]
    G --> H[Dashboard]
    H --> I[Validate and report]
```

Key behaviours:

- **You stay in control.** Nothing is created, installed or started until you confirm the plan. If you name a tool (for example "use kind"), it is used without asking again.
- **Easiest path first.** The agent recommends the lightest setup that teaches the real concepts and explains the alternatives briefly.
- **Grounded in sources.** Facts trace to `docs/SOURCES.md`. Anything unconfirmed is marked `UNVERIFIED`.
- **Version-aware.** Every page starts with a banner naming the target version, the date it was checked, and a confidence of `Verified`, `Partial` or `Unverified`, because docs and releases change.
- **Never crashes on missing research.** If search or fetch tools fail, the agent logs it, tries other sources and your machine's `--help`/`--version`, then offers choices: share docs, tell it your version, continue unverified, concepts only, or a related technology. See [`references/research-fallback.md`](references/research-fallback.md).
- **Verified, not assumed.** Labs are only called working if they were run. The final report says what ran and what did not.
- **Secure defaults.** Ports on `127.0.0.1`, pinned image tags, no hardcoded secrets, non-root containers, no `curl | sh`.

## Install

```bash
git clone https://github.com/fattahantar/hands-on-learner.git
cd hands-on-learner
./install.sh --all          # IBM Bob, Claude Code, Codex and Hermes, global
```

Other options:

| Flag | Installs to |
|---|---|
| `--bob` | `~/.bob/skills/hands-on-learner` |
| `--claude` | `~/.claude/skills/hands-on-learner` |
| `--codex` | `~/.agents/skills/hands-on-learner` |
| `--hermes` | `~/.hermes/skills/hands-on-learner` |
| `--workspace-bob` | `./.bob/skills/hands-on-learner` |
| `--workspace-claude` | `./.claude/skills/hands-on-learner` |
| `--workspace-codex` | `./.agents/skills/hands-on-learner` |

Hermes only has a global skills directory, so there is no `--workspace-hermes`. You can combine flags, for example `./install.sh --bob --codex`.

Manual install for any agent: copy `SKILL.md`, `references/`, `templates/`, `scripts/` and `LICENSE` into a `hands-on-learner/` folder inside that agent's skills directory.

Start a new session after installing.

## Use it

Ask in plain language:

- "Help me learn k8gb (https://www.k8gb.io) with a local lab."
- "I want to learn Temporal. Use Podman."
- "Teach me Milvus, beginner level, Python."

You can also share doc links, and the agent will read them first. The agent asks how well you know the topic (**Beginner, Intermediate or Expert**) and which prerequisites you already have. It then shows a short plan covering runtime, install-now versus files-only, and the lab outline. Reply to confirm or change it.

The level shapes the labs:

| | Beginner | Intermediate | Expert |
|---|---|---|---|
| Labs | 5 to 6 small steps | 4 to 5, skips hello-world | 3 to 4, deeper |
| Guidance | Every term and command explained, hints included | Explains non-obvious choices | Goals and constraints, a verify script, a separate solution |
| Failure labs | One simple break-and-fix | Several common failures | Realistic outages and scale or timing issues |

## What gets generated

```text
learning-<tech>/
├── README.md              # curriculum, prerequisites, quickstart
├── docs/                  # architecture, cheatsheet, SOURCES.md
├── infra/                 # compose.yaml or kind config, setup.sh, teardown.sh
├── examples/NN_topic/     # README.md, run.sh, verify.sh per lab
├── tests/                 # smoke.sh runs every lab's verify.sh
└── ui/                    # local dashboard (Markdown, Mermaid, progress, service status)
```

Open the dashboard:

```bash
./ui/fetch-vendor.sh && python3 ui/build.py && python3 ui/serve.py
```

## Repository contents

| Path | Purpose |
|---|---|
| [`SKILL.md`](SKILL.md) | The agent protocol (kept short) |
| [`references/`](references/) | Playbooks loaded on demand: research, infra, learner levels, lab design, security, templates |
| [`templates/`](templates/) | Files the agent copies and fills in |
| [`scripts/validate.sh`](scripts/validate.sh) | Checks a generated repo (placeholders, binds, pins, secrets, links) |
| [`tests/smoke.sh`](tests/smoke.sh) | Tests the skill itself |
| [`install.sh`](install.sh) | Installer for Bob, Claude Code, Codex and Hermes |

## Develop

```bash
bash tests/smoke.sh
```

See [CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md).

## Status

**v0.1.0, early release.** The skill, templates, dashboard and validator are complete and covered by a smoke test and CI. Not yet verified:

- end-to-end runs against real technologies (first target: k8gb),
- the Compose and kind setup scripts against a live runtime,
- behaviour inside Codex and Hermes (install paths come from their docs),
- the research fallback with web access blocked.

Findings from real runs will feed back into the playbooks. See the [changelog](CHANGELOG.md).

## License

[Apache 2.0](LICENSE)

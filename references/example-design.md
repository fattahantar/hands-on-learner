# Example (Lab) Design

## Curriculum shape

Lab count and depth depend on the learner's level (see `learner-levels.md`). Each lab adds exactly one new idea on top of the previous lab. The shape below is the default progression. Expert curricula are shorter and start from a working baseline.

Folders are named `<level letter><two digits>_<slug>`: `B` Beginner, `I` Intermediate, `E` Expert. Numbers restart at 01 for each level. Create them with `scripts/new-lab.sh`.

| Lab | Purpose |
|---|---|
| `B01_hello_*` | Smallest working thing. Fast win in under 10 minutes. Few or no extra dependencies. |
| `B02_*` core concepts | The main primitives and how they relate. |
| `B03_*` integration | Connect to something real (another service, data source, client). |
| `B04_*` failure and recovery | Break something on purpose and watch the system react. This is where understanding sticks. |
| `I01_*` realistic setup | Beginner ideas combined in a realistic scenario. Starts a level up. |
| `I02_*` advanced topics | Tuning, scaling, observability, or security. |
| `E01_*` internals | Goals and constraints, a `verify.sh`, and a separate `solution.md`. |

Adjust the outline to the technology. Do not force a database or message queue into topics that do not need one. A repo may hold one level or several. To add labs later, see `extend-labs.md`.

## Required files per lab

```text
examples/B01_name/
├── README.md     # from templates/example/README.md
├── run.sh        # one command that runs the lab and prints visible results
├── verify.sh     # exits 0 only if the lab worked (optional but preferred)
└── ...           # code, manifests, configs
```

## README structure

0. **Version banner** directly under the title (see `research-fallback.md`).
1. **Goal**: one sentence.
2. **Time and prerequisites**: minutes, and which earlier labs are needed.
3. **Diagram**: a Mermaid diagram of the flow.
4. **Steps**: numbered, each with the command and why it matters.
5. **Expected output**: pasted from a real run. If you did not run it, write `Not yet verified` instead of inventing output.
6. **What happened**: explain the output in plain language.
7. **Try this**: one or two small challenges.
8. **Cleanup**: how to undo this lab.

## Quality rules

- Comments in code explain why, not what.
- Commands are copy-paste safe. No placeholders that the learner must guess.
- Use the pinned versions from `docs/SOURCES.md`.
- Python labs run through the project `.venv` created by `infra/setup.sh`. Never tell the learner to install packages globally.
- Link every file a lab uses with a relative Markdown link, for example `[values.yaml](values.yaml)`. The dashboard shows linked files in a viewer (YAML, scripts and similar, up to 100 KB). Run `python3 ui/build.py` after adding links. Do not link to folders or to files outside the repo.
- `run.sh` must fail loudly (`set -euo pipefail`) and check its prerequisites.
- Keep each lab runnable on its own after the infra is up.
- Use simple language. Define a term the first time it appears.

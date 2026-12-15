# Example (Lab) Design

## Curriculum shape

Lab count and depth depend on the learner's level (see `learner-levels.md`). Each lab adds exactly one new idea on top of the previous lab. The shape below is the Beginner and Intermediate default. Expert curricula are shorter and start from a working baseline.

| Lab | Purpose |
|---|---|
| `01_hello_*` | Smallest working thing. Fast win in under 10 minutes. Few or no extra dependencies. |
| `02_*` core concepts | The main primitives and how they relate. |
| `03_*` integration | Connect to something real (another service, data source, client). |
| `04_*` failure and recovery | Break something on purpose and watch the system react. This is where understanding sticks. |
| `05_*` optional advanced | Tuning, scaling, observability, or security. |

Adjust the outline to the technology. Do not force a database or message queue into topics that do not need one.

## Required files per lab

```text
examples/NN_name/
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
- `run.sh` must fail loudly (`set -euo pipefail`) and check its prerequisites.
- Keep each lab runnable on its own after the infra is up.
- Use simple language. Define a term the first time it appears.

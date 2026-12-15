{{TECH_NAME}} Hands-On Lab
===========================

> **Version:** {{TECH_NAME}} {{TECH_VERSION}} | **Checked:** {{DATE}} | **Confidence:** {{CONFIDENCE}} | Newer or older releases may differ. See [SOURCES](docs/SOURCES.md).

> {{ONE_LINE_DESCRIPTION}}

This is a hands-on learning repository for **{{TECH_NAME}}** (version `{{TECH_VERSION}}`), generated with the [hands-on-learner](https://github.com/fattahantar/hands-on-learner) skill. Level: **{{LEVEL}}**. Runtime: **{{RUNTIME}}**.

## Prerequisites

| Tool | Version | Why |
|---|---|---|
| {{PREREQ_TOOL}} | {{PREREQ_VERSION}} | {{PREREQ_REASON}} |

## Architecture

```mermaid
flowchart LR
    Learner[You] --> Lab[Lab scripts]
    Lab --> Tech[{{TECH_NAME}}]
```

Replace this diagram with the real architecture. See [docs/00_architecture.md](docs/00_architecture.md).

## Curriculum

| Lab | What you learn | Time |
|---|---|---|
| [01 {{LAB_TITLE}}](examples/01_{{LAB_SLUG}}/README.md) | {{LAB_GOAL}} | 10 min |

## Quickstart

```bash
# 1. Start the environment
./infra/setup.sh

# 2. Run the first lab
./examples/01_{{LAB_SLUG}}/run.sh

# 3. Open the learning dashboard
./ui/fetch-vendor.sh && python3 ui/build.py && python3 ui/serve.py
```

When you are done:

```bash
./infra/teardown.sh
```

## Repository layout

| Path | Purpose |
|---|---|
| [docs/](docs/README.md) | Architecture, cheatsheet, sources |
| [infra/](infra/README.md) | Local environment setup and teardown |
| `examples/` | Numbered, progressive labs |
| [tests/](tests/README.md) | Smoke tests |
| [ui/](ui/README.md) | Local learning dashboard |

## Sources

Everything here is based on the sources listed in [docs/SOURCES.md](docs/SOURCES.md). Items marked `UNVERIFIED` were not confirmed against a source.

# Python and Virtualenvs

Applies whenever a lab runs Python code, including when the learner has no Podman, Docker or Kubernetes and the labs are plain code ("runtime: none"). The learner's system Python is never modified.

## Rules

1. One virtualenv per learning repo, at `<repo>/.venv`. The agent creates it. The learner is not asked to.
2. Every Python command goes through it: `.venv/bin/python`, never bare `python` or `python3` (except to create the venv).
3. Dependencies live in `requirements.txt` at the repo root, each pinned with `==` to a version verified in research (see `research-playbook.md`). Use only maintained packages.
4. Never run `pip install` outside the venv, with `sudo`, with `--user`, or with `--break-system-packages`. Never ask the learner to.
5. `.venv/` is git-ignored (the skeleton `.gitignore` already lists it).
6. Teardown removes `.venv`.

## What to generate

| File | Content |
|---|---|
| `requirements.txt` | Copy `templates/python/requirements.txt`. Fill in pinned packages |
| `infra/setup.sh` | Already creates `.venv` and installs `requirements.txt` when that file exists. Set `RUNTIME_MODE` to `none` if there are no containers |
| `infra/teardown.sh` | Already removes `.venv` |
| `examples/NN_*/run.sh` | Uses `$PY` (the venv Python) for every Python command. Fails with a clear message if setup was not run |

If the labs need no third-party packages, still create the venv. Leave `requirements.txt` with only comments.

## Checks before you start

- `python3 --version` is 3.9 or newer and `python3 -m venv --help` works. On Debian and Ubuntu this needs the `python3-venv` package. Tell the learner what to install and stop if it is missing.
- If the technology needs a specific Python version, say so in the plan. Do not install Python for the learner without asking.

## Docs

- Root README quickstart: `./infra/setup.sh`, then `source .venv/bin/activate` if the learner wants to run commands by hand.
- Lab READMEs show commands as `./run.sh`, or as `python ...` with a note that the venv is active. Never show a bare `pip install`.
- In the dashboard-served docs, put `source .venv/bin/activate` once in the quickstart, not in every lab.

## Mixed setups

When labs use both containers and Python, setup starts the containers and creates the venv. Python code talks to the services on `127.0.0.1`.

# Checkpoint

Last updated: 2026-12-15. Use this file to resume work. Delete it or move it out of the repo when it stops being useful.

## State

- Skill: `hands-on-learner`, iteration 1 complete and in use.
- Pushed to `github.com/fattahantar/hands-on-learner` (`main` at `737183d`). CI passes (ShellCheck + smoke test).
- `tests/smoke.sh` passes locally. Dashboard checked in headless Chrome (Markdown, Mermaid, copy buttons, service status, XSS stripping, previous/next pager).
- First real use: a `learning-grpc/` repo was generated outside this repo. Its dashboard works and has the pager.

## Commits

| Commit | What |
|---|---|
| `c19e6e4` | Skill iteration 1: protocol, playbooks, templates, dashboard, validator |
| `15f3869` | Dashboard previous/next navigation and arrow keys |
| `3cd8455` | This checkpoint file (the tag `checkpoint-2026-12-15` points here, local only) |
| `bfac9a0` | Ask learner level (Beginner, Intermediate, Expert) and adapt labs |
| `67e494a` | Python labs always run in a project virtualenv |
| `480e926` | Codex and Hermes install targets |
| `815a7ce` | Research fallback modes and mandatory version banner |
| `6b49389` | Work-laptop company-policy disclaimer and rule 9 |
| `737183d` | CI: checkout v7 and ShellCheck fixes |

## What exists

| Area | Where |
|---|---|
| Agent protocol (confirm-before-acting, 8 steps, 9 operating rules) | `SKILL.md` |
| Playbooks loaded on demand | `references/` (research-playbook, research-fallback, infra-playbook, python-venv, learner-levels, example-design, security-checklist, templates-guide) |
| Templates | `templates/` (repo-skeleton, infra, example, ui, python) |
| Generated-repo validator | `scripts/validate.sh` |
| Skill self-test | `tests/smoke.sh` |
| Installer (Bob, Claude Code, Codex, Hermes) | `install.sh` |
| CI | `.github/workflows/ci.yml` (ShellCheck at warning level + smoke test) |

## Decisions made

- Name `hands-on-learner`, license Apache-2.0.
- Targets: IBM Bob (`~/.bob/skills`), Claude Code (`~/.claude/skills`), Codex (`~/.agents/skills`) and Hermes (`~/.hermes/skills`, global only). Codex and Hermes paths come from their docs. The installer was never run against real Codex or Hermes installs.
- The agent asks the learner's level first, then proposes options. The learner confirms before anything is created or installed. A tool the user names explicitly (kind, podman) is used without re-asking.
- Python labs always run inside a project `.venv` with pinned `requirements.txt`. No global, `--user`, `sudo` or `--break-system-packages` installs.
- Research failures never stop the run: fallback ladder, learner alternatives, and a version banner (`Verified`, `Partial`, `Unverified`) on every page, enforced by `scripts/validate.sh`.
- Company-policy disclaimer in this README and in the generated README skeleton, plus operating rule 9 (ask whether the device is a work laptop and the tool is approved, never bypass restrictions). Enforced by `scripts/validate.sh`.
- Dashboard uses Mermaid 12.4.1, Marked 18.4.2 and DOMPurify 3.5.1, downloaded by `templates/ui/fetch-vendor.sh` with SHA-512 checks and git-ignored (not committed). It never executes commands, only copies them.

## Repository and CI gotchas

- **This repo uses the SHA-256 object format** (`git rev-parse --show-object-format` prints `sha256`, commit IDs are 64 characters). The remote is SHA-256 too, and its format cannot be changed. Do not recreate the repo with plain `git init` and force-push. Do not convert it to SHA-1, because GitHub then rejects pushes with "the receiving end does not support this repository's hash algorithm".
- **Keep `actions/checkout` at v6.1.0 or newer (currently v7).** v4 and v5 cannot fetch a SHA-256 repo and fail with "couldn't find remote ref". Do not downgrade it.
- Commit as `Fattah Antar <fattah.antar@outlook.com>`. The local git config is set. Commits `c19e6e4` and `15f3869` carry the older address `abdelfattah.antar@ibm.com`.
- Local backups of the old `.git` folders sit next to the repo: `hands-on-learner.git-sha256-backup` and `hands-on-learner.git-sha1-backup`. Both can be deleted.
- The tag `checkpoint-2026-12-15` is local only. Push it with `git push origin checkpoint-2026-12-15` if you want it on GitHub.
- ShellCheck runs on the real scripts only. Templates with `{{TOKEN}}` text cannot be parsed raw, so `tests/smoke.sh` checks them after filling in sample values.

## Not done / not verified

- `templates/infra/setup.sh` compose and kind paths have not been run against a live runtime.
- No agent has been observed following the level question, the fallback ladder or the policy rule in a real session. The k8gb run is the real test.
- The research fallback has not been tested with web access blocked.
- k8gb reference lab (https://www.k8gb.io) has not been built. This was the planned proof of the skill.
- Multi-cluster support is only a note in `references/templates-guide.md`. k8gb needs two or more kind clusters, so the agent has to extend the scripts. Likely the first thing to improve.
- The installer was not run against real Codex or Hermes installs.
- Existing generated repos (such as `learning-grpc`) do not update automatically. `learning-grpc` also predates the version banner, the policy disclaimer and the venv setup, so it would fail the current validator.

## Next steps

1. Run the skill on k8gb, once normally and once with web access blocked. Record what the agent got wrong and fold the fixes into `SKILL.md` and `references/`.
2. Add first-class multi-cluster templates (`kind-cluster-N.yaml` plus a loop in setup and teardown) if the k8gb run needs them.
3. Review feedback from the `learning-grpc` run and add it to the playbooks.
4. Later: support more agents (Cursor, OpenCode) and add a `scripts/update-ui.sh` that refreshes the dashboard in an existing learning repo.

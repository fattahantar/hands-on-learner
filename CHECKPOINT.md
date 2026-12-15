# Checkpoint

Last updated: 2026-12-15. Use this file to resume work. Delete it or move it out of the repo when it stops being useful.

## State

- Skill: `hands-on-learner`, iteration 1 complete and in use.
- Commits (local, not yet pushed when written):
  - `c19e6e4` feat: skill iteration 1 (protocol, playbooks, templates, dashboard, validator)
  - `15f3869` feat(ui): previous/next page navigation and arrow-key shortcuts
- `tests/smoke.sh` passes. Dashboard checked in headless Chrome (Markdown, Mermaid, copy buttons, service status, XSS stripping, pager on first/middle/last page).
- First real use: a `learning-grpc/` repo was generated outside this repo. Its dashboard works and has the pager.

## What exists

| Area | Where |
|---|---|
| Agent protocol (confirm-before-acting, 8 steps) | `SKILL.md` |
| Playbooks loaded on demand | `references/` (research, infra, example-design, security-checklist, templates-guide) |
| Templates | `templates/` (repo-skeleton, infra, example, ui) |
| Generated-repo validator | `scripts/validate.sh` |
| Skill self-test | `tests/smoke.sh` |
| Installer (Bob, Claude Code) | `install.sh` |
| CI | `.github/workflows/ci.yml` (ShellCheck + smoke test) |

## Decisions made

- Name `hands-on-learner`, license Apache-2.0.
- Targets: IBM Bob, Claude Code, Codex (`~/.agents/skills`) and Hermes (`~/.hermes/skills`, global only). Paths taken from the Codex and Hermes docs. The installer was not run against real Codex or Hermes installs.
- The agent proposes options and the learner confirms before anything is created or installed. A tool the user names explicitly (kind, podman) is used without re-asking.
- Dashboard uses vendored Mermaid, Marked and DOMPurify. They are downloaded by `templates/ui/fetch-vendor.sh` with pinned versions and SHA-512 checks, and git-ignored (not committed). Pins: mermaid 12.4.1, marked 18.4.2, dompurify 3.5.1.
- Dashboard never executes commands. It only copies them.

- Research failures never stop the run: fallback ladder, learner alternatives, and a version banner (`Verified`, `Partial`, `Unverified`) on every page, enforced by `scripts/validate.sh` (`references/research-fallback.md`).

- Company-policy disclaimer: in this README, in the generated-repo README skeleton, and as operating rule 9 (ask whether the device is a work laptop and the tool is approved, never bypass restrictions). Enforced by `scripts/validate.sh`.

## Not done / not verified

- ShellCheck has not been run (not installed locally). CI will be its first run, so expect possible findings.
- `templates/infra/setup.sh` compose and kind paths have not been run against a live runtime.
- k8gb reference lab (https://www.k8gb.io) has not been built. This was the planned proof of the skill.
- Multi-cluster support is only a note in `references/templates-guide.md`. k8gb needs two or more kind clusters, so the agent has to extend the scripts. Likely first thing to improve.
- The README clone URL `github.com/fattahantar/hands-on-learner` came from the original draft and is unconfirmed.
- Existing generated repos (such as `learning-grpc`) do not update automatically. Copy changed template files into them by hand.

## Next steps

1. Push the repo and confirm CI passes. Fix any ShellCheck findings.
2. Run the skill on k8gb. Record what the agent got wrong and fold the fixes into `SKILL.md` and `references/`.
3. Add first-class multi-cluster templates (`kind-cluster-N.yaml` plus a loop in setup and teardown) if the k8gb run needs them.
4. Review feedback from the `learning-grpc` run and add it to the playbooks.
5. Later: support more agents (Cursor, OpenCode) and add a `scripts/update-ui.sh` that refreshes the dashboard in an existing learning repo.

# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/).

## [0.1.0] - 2026-12-17

First release.

### Added

- Agent protocol in `SKILL.md`: discover, ask level, propose options, confirm, scaffold, document, build labs, validate and report. Nothing is created or installed until the learner confirms.
- Learner levels (Beginner, Intermediate, Expert) that change lab count, explanation depth and challenges.
- Playbooks in `references/`: research, research fallback, infrastructure, Python virtualenv, learner levels, lab design, security checklist and template guide.
- Research fallback: when search or fetch fails, the agent logs it, tries other sources, then offers alternatives (share docs, give a version, continue unverified, concepts only, a related technology).
- Version banner (`Verified`, `Partial` or `Unverified`) on every generated page.
- Python labs always run in a project virtualenv with pinned requirements.
- Company-policy disclaimer for work laptops, plus an agent rule to ask before installing anything.
- Templates: repository skeleton, Compose and kind infrastructure with setup and teardown scripts, lab files, and a local learning dashboard (Markdown, Mermaid, copy buttons, progress, service status, previous and next navigation).
- `scripts/validate.sh` to check generated repositories for placeholders, unsafe binds, unpinned images, secrets, unsafe installs, version banners and broken links.
- `install.sh` for IBM Bob, Claude Code, Codex and Hermes.
- Smoke test (`tests/smoke.sh`) and CI with ShellCheck.

### Known limitations

- Not yet run end to end against a real technology.
- Compose and kind setup scripts have not been run against a live runtime.
- Codex and Hermes install paths come from their documentation and were not tested in those agents.
- The research fallback has not been tested with web access blocked.
- Multi-cluster labs need the agent to extend the infrastructure scripts.

### Notes for contributors

- This repository uses the SHA-256 Git object format. CI needs `actions/checkout` v6.1.0 or newer.

[0.1.0]: https://github.com/fattahantar/hands-on-learner/releases/tag/v0.1.0

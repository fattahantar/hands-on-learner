# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- Level-prefixed lab names: `B01_topic` (Beginner), `I01_topic` (Intermediate), `E01_topic` (Expert). Numbers restart at 01 for each level.
- `scripts/new-lab.sh <repo> <B|I|E> <slug>` creates the next lab folder for a level from the lab template.
- `references/extend-labs.md`: how to add more labs, or a higher level, to an existing learning repo (read the repo, re-check the version, propose and confirm, build, update README and dashboard, validate). Includes a "beginner to intermediate" bridge.
- The dashboard groups labs by level (Beginner, Intermediate, Expert) with level headings.
- Lab design rule: link every file a lab uses with a relative Markdown link, so the dashboard can show it.
- `scripts/validate.sh` checks lab folder names and that every lab is listed in the README curriculum.

### Fixed

- Dashboard: clicking a link to a non-Markdown file (for example `router-values.yaml` or `env.sh`) returned `404 Not Found`. `build.py` now embeds the files that pages link to, and the dashboard opens them in a read-only viewer with a copy button and a back link. Links it cannot show (missing, a folder, `.env`, outside the repo, unsupported type) render as plain text instead of a broken link.
- Dashboard server: the browser's automatic `/favicon.ico` request no longer logs a 404.

### Changed

- The lab template placeholder `LAB_NUMBER` is now `LAB_ID` (for example `B01`), and the lab README shows its level. The root README curriculum table has a Level column.
- Labs that use the old `01_topic` names fail validation. Rename them to `B01_topic` and update the README links.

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

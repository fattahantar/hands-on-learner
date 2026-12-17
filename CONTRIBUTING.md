# Contributing

Thanks for helping improve `hands-on-learner`.

## Ground rules

- `SKILL.md` stays short and agent-facing. Put detail in `references/` and reusable files in `templates/`.
- Templates use `{{PLACEHOLDER}}` tokens. Every token must be documented in `references/templates-guide.md`.
- Anything generated for learners must pass `scripts/validate.sh`.
- Security defaults are not optional: bind to `127.0.0.1`, pin image tags, no hardcoded secrets, non-root containers.

## Workflow

1. Fork and create a branch: `git checkout -b feat/my-change`.
2. Make your change.
3. Run the checks locally:
   ```bash
   bash tests/smoke.sh
   shellcheck install.sh scripts/*.sh tests/*.sh templates/*/*.sh   # if installed
   ```
4. Commit using [Conventional Commits](https://www.conventionalcommits.org/), for example `feat: add minikube template`.
5. Open a pull request describing what changed and how you tested it.

## Adding an infrastructure template

1. Add files under `templates/infra/`.
2. Document new placeholders in `references/templates-guide.md`.
3. Extend the decision tree in `references/infra-playbook.md`.
4. Make sure `tests/smoke.sh` still passes.

## Reporting issues

Please include your agent (for example Claude Code, Codex, Hermes or Bob), the technology you asked to learn, and the step where the skill went wrong.

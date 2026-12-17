# Research Fallback and Version Honesty

Two promises to the learner:

1. **Never stall or crash.** If research fails, say what happened, offer alternatives, and carry on in a safe way, or stop with a clear report.
2. **Always say which version the material targets**, when it was checked, and how sure you are. Documentation changes. Old data and new releases both exist.

## Research modes

Decide the mode after Step 1 and show it in the plan (Step 2).

| Mode | Meaning | Banner `Confidence` |
|---|---|---|
| Verified | You read the official docs and release information for the target version in this session | `Verified` |
| Partial | Some sources worked, for example docs but no release info, only learner-provided links, only local `--help` output, or sources older than 12 months | `Partial` |
| Unverified | No source was reachable. Everything comes from your own training knowledge, which has a cutoff and may be outdated | `Unverified` |

Use the lowest mode that applies to any part of the material. State which parts are weaker in the banner note and in `docs/SOURCES.md`.

## When a source fails

A failed search, a timeout, a 404, a rate limit, a blocked tool or a missing MCP server is normal. It must never end the run.

1. Note it in the **Research log** of `docs/SOURCES.md` (source, result, reason).
2. Try the next source from this ladder. Do not retry the same source more than twice. Never loop.
   1. Another web source: official docs, then the project's source repository, then its package or image registry (PyPI, npm, Helm repo, container registry tags), then the release notes page.
   2. The learner's machine, read-only: `<tool> --version`, `<tool> --help`, man pages, `helm show chart`, `pip show`, a local clone, files in the workspace.
   3. The learner: ask for links, pasted docs, a PDF, or the version they run.
3. If the ladder is exhausted, go to "No usable sources" below.

## No usable sources

Do not guess silently. Ask the learner with your agent's question tool (or plain chat) and offer these options, recommending the first that fits:

| Option | When it fits |
|---|---|
| Share docs or links, paste text, or point to a local clone or PDF | The learner has material. Best result |
| Tell me the version you use, then continue with my own knowledge | The learner knows the version and accepts a draft |
| Continue in Unverified mode from my own knowledge | The learner accepts that facts need checking |
| Switch to a closely related, well-documented technology | Only if it truly teaches the same ideas. Say why. Never switch without asking |
| Concepts only, no runnable labs | Nothing can be checked, and a wrong command would mislead |
| Stop here and resume later with docs | The learner prefers to wait |

If the learner does not answer, default to the safest option: **concepts only, Unverified**, and say so.

### How to mark things

Write the tag `UNVERIFIED:` followed by what is unconfirmed, on its own line or at the start of a list item or table row, for example `UNVERIFIED: flag --x not confirmed in docs 0.14.0`. Inline, put `UNVERIFIED` after the value. `scripts/validate.sh` requires at least one such marker when the banner says Partial or Unverified. A lab's "Expected output" may say `Not yet verified` on its own line.

### Rules for Unverified mode

- Banner `Confidence: Unverified` on every page (see below).
- Prefer concepts, mental models and diagrams. Keep commands few, and mark every version number, image tag, flag, config key and API field you cannot confirm with `UNVERIFIED`.
- Pin versions you believe are current, mark them `# UNVERIFIED`, and add the command that confirms them (`docs/01_cheatsheet.md`, section "How to verify").
- Do **not** run `infra/setup.sh` or pull images until the learner has confirmed the versions. Tell them what to check.
- Labs may exist, but their "Expected output" says `Not yet verified`. Outputs from a real run are the exception, and they upgrade that lab's note to "verified locally".
- Finish with a plain report: what you produced, what is unverified, and exactly what to check or provide to upgrade it.

### Rules for Partial mode

- Verified facts are normal. Anything that came from outside the reachable sources gets `UNVERIFIED`.
- Name the gap in the banner note, for example "release notes unreachable, version from package registry".

## Versions: always visible

Every learning page carries a version banner (below). In addition:

1. **Target version.** State it in the plan. A fresh install targets the latest stable release, never a pre-release unless the learner asks. If the learner already runs a version, ask whether to target theirs, and default to theirs if it is still maintained.
2. **Installed vs documented.** If a local tool version differs from the docs you read, say so in the plan and in `docs/SOURCES.md`. Local behaviour wins for commands you ran.
3. **Old data.** Treat a source as stale if it is older than 12 months, is for a different major version, or shows no version. Treat blog posts and tutorials as stale unless dated recently. Prefer release notes and the project's own docs. Say when you used a stale source and what could have changed.
4. **Version differences.** Add a "Version differences" section to `docs/01_cheatsheet.md` for anything you know changed between versions (renamed flags, removed features). Mark entries from memory `UNVERIFIED`.
5. **Pins everywhere.** Image tags, chart versions and package versions come from the target version, never `latest`.

## The version banner

Put this single line directly under the title of `README.md`, `docs/00_architecture.md`, `docs/01_cheatsheet.md` and every lab `README.md`. The validator checks it.

```markdown
> **Version:** k8gb 0.14.0 | **Checked:** 2026-01-15 | **Confidence:** Verified | Newer or older releases may differ. See [SOURCES](docs/SOURCES.md).
```

- `Confidence` is exactly `Verified`, `Partial` or `Unverified`.
- Fix the link path for the page: `docs/SOURCES.md` from the root, `SOURCES.md` inside `docs/`, `../../docs/SOURCES.md` inside a lab.
- If the version could not be determined, write `Version: unknown` and use `Unverified`. Never leave it blank or invent one.
- When the learner upgrades the technology or you re-check sources, update every banner together.

## Final report

Always include:

- target version, check date and research mode,
- what was verified and what was not,
- which sources failed and which alternatives were used,
- the next step to raise confidence (a link to share, a command to run).

A run that ends with "I could not verify X, here is what I did instead, here is how to fix it" is a success. A silent guess or an error dump is not.

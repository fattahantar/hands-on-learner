# Research Playbook

Goal: every claim in the learning repo can be traced to a source you actually read.

## Source priority

1. Links and files the user provided.
2. Official documentation and quickstart of the project.
3. The project's release notes or changelog and its source repository (README, `charts/`, `examples/`, `docs/`).
4. Official container registry or Helm chart repository for exact tags.
5. Reputable secondary sources (conference talks, vendor blogs) only to fill gaps. Mark them as secondary.

For IBM products, use the available IBM documentation search tools before answering.

## What to collect

- Latest stable version, its release date, and whether it is still maintained (recent commits or releases).
- License of the project.
- Supported ways to run it locally and the minimum prerequisites (CPU, RAM, tools, ports).
- The official quickstart steps, verbatim, so you can compare against what you generate.
- Core concepts and terminology.
- Known gotchas and common errors.

## Version pinning

- Pin the exact version you verified: image tag, chart version, package version. Never use `latest`.
- Do not recommend end-of-life or unmaintained versions. If the latest version is a pre-release, say so and prefer the latest stable.
- Record the date you checked. Versions change.

## Recording sources

Write `docs/SOURCES.md`:

```markdown
| Topic | URL | Version | Retrieved |
|---|---|---|---|
| Quickstart | https://example.org/docs/quickstart | 1.2.3 | 2026-01-15 |
```

## Handling uncertainty

- If a command, flag or field is not confirmed by a source, write `UNVERIFIED` next to it in the docs and mention it in the final summary.
- If sources conflict, prefer the newer official source and note the conflict.
- If a search or fetch fails or returns too little, follow `research-fallback.md`: log it, try the other sources, then offer the learner alternatives. Never stop silently and never fill gaps from memory without marking them.

# Security Checklist for Generated Content

Apply to every file you generate. `scripts/validate.sh` enforces the machine-checkable items.

## Company policy and managed devices

- Always tell the learner that on a work laptop they must follow their company's policy on which tools may be installed (Podman, Docker, kind, minikube, Kubernetes access, language runtimes). Ask before installing or pulling anything. If it is not approved, do not install it and offer an alternative.
- Never suggest ways around device restrictions, proxies, endpoint protection or policy controls.
- The generated learning repo README must carry the disclaimer (it is in the skeleton) and `scripts/validate.sh` checks for it.

## Network

- Bind every published port to `127.0.0.1`, for example `127.0.0.1:8080:8080`. Never `0.0.0.0` and never an unqualified `8080:8080`.
- Servers you write (the dashboard, helpers) listen on `127.0.0.1` only.
- Use HTTPS for external downloads. Do not disable certificate verification (`curl -k`, `verify=False`, `--insecure`).
- Always set timeouts on network calls and wait loops.

## Containers

- Pin image tags or digests. Never `latest`.
- Prefer images from `registry.redhat.io` or other trusted publishers (the project itself, a major vendor). If the upstream project only publishes elsewhere, say so in the plan and let the learner confirm.
- Run as non-root where the image supports it (`user:`, `securityContext.runAsNonRoot: true`).
- Drop capabilities (`cap_drop: [ALL]`) and add back only what is needed. Use a read-only root filesystem when practical.
- Never use `privileged: true` unless the technology cannot work without it. If so, explain why in `infra/README.md`.

## Secrets

- Never hardcode passwords, tokens or API keys in any file.
- Ship `.env.example` with placeholders. Generate real values at setup time (`openssl rand -hex 24`) into a git-ignored `.env`.
- `.gitignore` must exist in the learning repo and list `.env`, key files and kubeconfigs.
- Do not print secrets in logs or in captured expected output.

## Dependencies

- Pin versions. Do not recommend end-of-life or abandoned projects.
- Python packages are installed only into the project `.venv`, pinned with `==`. Never `sudo pip`, `pip install --user` or `--break-system-packages`.
- Third-party browser assets are downloaded by a script with a pinned version and an integrity check, never loaded from a CDN at runtime.

## Shell scripts

- Start with `set -euo pipefail`.
- Quote variables. Do not build commands with `eval` from user input.
- Do not pipe downloads into a shell (`curl ... | sh`). Download, verify, then run.
- Do not use `sudo` in generated scripts. If something needs elevated rights, tell the learner instead.

## Dashboard

- Render Markdown from repo files only. The dashboard copies commands to the clipboard and never executes them.
- The server serves a fixed allowlist of files from the repo and rejects path traversal.
- Treat Mermaid and Markdown output as untrusted: use `securityLevel: 'strict'` for Mermaid and sanitize rendered HTML.

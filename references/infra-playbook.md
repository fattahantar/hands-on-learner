# Infrastructure Playbook

Choose the lightest runtime that still teaches the real concepts. Always confirm the choice with the learner (SKILL.md Step 2). If the learner already named a runtime, use it.

## Decision tree

```mermaid
flowchart TD
    A[What does the tech need?] --> B{Library or CLI only?}
    B -- yes --> C[No containers. Python: project .venv. Other languages: local toolchain]
    B -- no --> D{Single service or small stack?}
    D -- yes --> E{Podman or Docker detected?}
    E -- yes --> F[Compose file]
    E -- no --> G[Offer to install Podman, or generate files only]
    D -- no --> H{Needs Kubernetes features?}
    H -- no --> F
    H -- yes --> I{kind or minikube detected?}
    I -- kind --> J[kind cluster]
    I -- minikube --> K[minikube profile]
    I -- neither --> L[Recommend kind. Offer to install it]
```

## Check policy before you choose

Work-issued laptops often restrict container runtimes, local clusters and package installs. Ask whether this is a managed device and whether the runtime is approved before recommending anything that needs installing. Prefer what is already installed and approved. If nothing suitable is allowed, offer "files only" (the learner reads the labs), a personal or sandbox environment they are permitted to use, or a concepts-only path. Never work around restrictions. See operating rule 9 in `SKILL.md`.

## Options and trade-offs

| Option | Best for | Cost |
|---|---|---|
| None (local CLI or library) | Libraries, CLIs, protocols | Needs the language toolchain. Python labs always use a project virtualenv (see `python-venv.md`) |
| Podman or Docker Compose | Databases, brokers, web services | Needs a container runtime |
| kind | Kubernetes concepts, operators, multi-cluster labs | Needs Docker or Podman, more RAM |
| minikube | Single-cluster Kubernetes with addons | Heavier than kind |
| Existing cluster | Learner already has one | Risk of touching shared state. Confirm context first |

When a lab needs several Kubernetes clusters (for example multi-cluster or geo-DNS topics), say so up front with the RAM estimate, and offer a single-cluster fallback.

## Podman notes

- On macOS and Windows, Podman needs a running machine: `podman machine start`. Check `podman machine list` first.
- Prefer `podman compose` or `docker compose` through one compose file. The setup script should detect which is available.
- kind with Podman: set `KIND_EXPERIMENTAL_PROVIDER=podman` and tell the learner you did so.

## Setup script rules

Every `infra/setup.sh` must:

1. Check prerequisites and print what is missing with install hints. Exit non-zero if any are missing.
2. Never modify the learner's current kube context silently. Use a dedicated cluster name and `--context` flags, or tell the learner what changed.
3. Wait for readiness with a timeout (never loop forever) and print progress.
4. Be idempotent: running it twice must not break anything.
5. Print the service URLs and any generated credentials location at the end.

Every `infra/teardown.sh` must remove everything setup created (containers, volumes, clusters) and nothing else.

## Resource guidance

State the expected RAM and disk in the plan and in `infra/README.md`. If the machine looks too small, warn before installing.

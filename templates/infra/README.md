# Environment setup

Runtime: **{{RUNTIME}}**. Expected resources: **{{RESOURCES}}**.

```bash
./infra/setup.sh      # create and start everything, wait until healthy
./infra/teardown.sh   # remove everything this lab created
```

## What setup does

1. Checks that the required tools are installed and tells you what is missing.
2. Creates a git-ignored `.env` from `.env.example` with random secrets (first run only).
3. Starts the services (Compose) or creates the cluster (kind) and waits until it is ready, with a timeout.
4. Prints the local URLs. All ports are bound to `127.0.0.1`.

Running `setup.sh` twice is safe.

## Files

| File | Purpose |
|---|---|
| `setup.sh` | Start and wait for readiness |
| `teardown.sh` | Remove containers, volumes or the cluster |
| `compose.yaml` | Services for Podman or Docker Compose |
| `kind-cluster.yaml` | Cluster definition for kind |
| `.env.example` | Variable names with placeholder values |

Delete the files for the runtime you do not use.

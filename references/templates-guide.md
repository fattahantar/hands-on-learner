# Templates Guide

All templates live in `templates/`. Copy them into the learning repo, replace every `{{TOKEN}}`, and delete anything the chosen runtime does not need. No `{{...}}` token may remain in the final repo (`scripts/validate.sh` checks this).

## Copy map

| From (skill) | To (learning repo) |
|---|---|
| `templates/repo-skeleton/README.md` | `README.md` |
| `templates/repo-skeleton/gitignore.template` | `.gitignore` |
| `templates/repo-skeleton/docs/*` | `docs/` |
| `templates/repo-skeleton/tests/*` | `tests/` |
| `templates/infra/*` (including `.env.example`) | `infra/` |
| `templates/example/*` | `examples/B01_name/` (once per lab). Use `scripts/new-lab.sh`, which picks the next number for the level |
| `templates/ui/*` | `ui/` |
| `templates/python/requirements.txt` | `requirements.txt` (only when labs use Python) |

Make `*.sh` files executable after copying.

## Placeholders

| Token | Meaning |
|---|---|
| `TECH_NAME` | Display name of the technology |
| `TECH_VERSION` | Exact version verified in research |
| `ONE_LINE_DESCRIPTION` | What the technology is, in one sentence |
| `TOOLS_NEEDED` | Tools the labs need, in plain words, for the company-policy disclaimer (for example "Podman or Docker, kind and kubectl") |
| `LEVEL` | Beginner, Intermediate or Expert |
| `RUNTIME` | Human-readable runtime, for example "Podman Compose" or "kind" |
| `RUNTIME_MODE` | `compose`, `kind` or `none` (used in `setup.sh` and `teardown.sh`) |
| `RESOURCES` | Expected RAM, CPU and disk |
| `CLUSTER_NAME` | Dedicated kind cluster name. Use a unique, lab-specific name |
| `KIND_NODE_VERSION` | `kindest/node` tag matching your kind release |
| `PROJECT_NAME`, `SERVICE_NAME` | Compose project and service names |
| `IMAGE`, `IMAGE_TAG` | Container image and pinned tag |
| `UID_GID` | Non-root `uid:gid` the image supports |
| `HOST_PORT`, `CONTAINER_PORT`, `NODE_PORT` | Port numbers. Host ports are bound to 127.0.0.1 |
| `DATA_PATH`, `HEALTH_CMD`, `HEALTH_URL` | Data directory, container health command, URL polled by `setup.sh` |
| `SERVICE_URLS_HINT` | Text printed at the end of setup |
| `LAB_ID`, `LEVEL_NAME` | Level letter plus number (`B01`, `I02`, `E01`) and the level name. `scripts/new-lab.sh` fills both. Fill them yourself only in the root README |
| `LAB_TITLE`, `LAB_SLUG`, `LAB_GOAL` | Lab identity. The slug is lowercase letters, digits and underscores |
| `MINUTES`, `PREREQUISITE_LABS` | Lab time and dependencies |
| `STEP_ONE`, `STEP_TWO`, `STEP_DESCRIPTION`, `WHY`, `COMMAND`, `WHY_THIS_STEP` | Lab walkthrough content |
| `REQUIRED_TOOL`, `VERIFY_COMMAND` | Used in `run.sh` and `verify.sh` |
| `CHALLENGE_ONE`, `CHALLENGE_TWO`, `CLEANUP` | Lab README sections |
| `PREREQ_TOOL`, `PREREQ_VERSION`, `PREREQ_REASON` | Prerequisites table row |
| `TERM`, `DEFINITION`, `SYMPTOM`, `CAUSE`, `FIX`, `COMMAND_PURPOSE` | Docs table rows |
| `SOURCE_TOPIC`, `SOURCE_URL`, `DATE` | Row in `docs/SOURCES.md` |
| `CONFIDENCE` | Exactly `Verified`, `Partial` or `Unverified` (see `research-fallback.md`) |
| `SOURCE_TRIED`, `RESULT`, `FALLBACK_USED` | Row in the research log of `docs/SOURCES.md` |
| `VERSION_FROM`, `VERSION_TO`, `WHAT_CHANGED`, `VERSION_CHECK_COMMAND` | Version differences and "How to verify" in the cheatsheet |

Add or remove table rows and sections freely. The tokens are a guide, not a rigid schema.

## Dashboard assets

`ui/fetch-vendor.sh` downloads Mermaid, Marked and DOMPurify from the npm registry at pinned versions and checks the SHA-512 integrity of each tarball. To upgrade, update the version and the integrity value (`npm view <pkg>@<version> dist.integrity`) together.

## Multi-cluster labs

If the topic needs more than one cluster, copy `kind-cluster.yaml` once per cluster (`kind-cluster-1.yaml`, ...), give each a unique name and host ports, and extend `setup.sh` and `teardown.sh` with a loop. State the combined RAM requirement in the plan.

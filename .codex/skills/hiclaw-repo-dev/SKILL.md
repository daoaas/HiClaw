---
name: hiclaw-repo-dev
description: Work inside this HiClaw workspace. Use when tasks touch `manager/`, `worker/`, `copaw/`, `hiclaw-controller/`, `install/`, `tests/`, `docs/`, `.github/workflows/`, `docker-proxy/`, `openclaw-base/`, `shared/`, or `Makefile`, especially for manager bootstrapping, worker lifecycle, declarative resource management, Matrix/Higress/MinIO integration, CoPaw/OpenClaw runtime behavior, agent skill packaging, or repo-specific build/test/release workflows.
---

# HiClaw Repo Dev

Use this skill instead of a generic Docker, shell, or Go workflow when the task is tied to this repository.

## Quick Start

- Read the root `AGENTS.md` first. It is the main repo map and carries important authoring conventions.
- Read [references/workspace-map.md](references/workspace-map.md) when you need the current architecture, directory map, and runtime entry points.
- Read [references/dev-workflows.md](references/dev-workflows.md) when you need the build, install, test, release, or verification flow.
- Start from the narrowest entry point that matches the task:
  - Manager boot and infra orchestration: `manager/supervisord.conf`, `manager/scripts/init/`, `manager/scripts/lib/`
  - OpenClaw Worker boot: `worker/scripts/worker-entrypoint.sh`
  - CoPaw Worker boot/runtime: `copaw/scripts/copaw-worker-entrypoint.sh`, `copaw/src/`
  - Declarative resource control: `hiclaw-controller/`
  - Manager and Worker behavior: `manager/agent/`
  - Install and local orchestration: `install/hiclaw-install.sh`, `Makefile`
  - Integration coverage: `tests/`, `.github/workflows/test-integration.yml`

## Workflow

1. Build context from docs and implementation together.
- Prefer current runtime scripts and controller code over older prose when they disagree.
- `docs/design/` is the current design area. The root `AGENTS.md` still points at some older `design/` paths that are not present in this checkout.

2. Map the change to the right plane before editing.
- Control plane: Higress, Tuwunel, MinIO, Element Web, install flow, controller wiring.
- Agent plane: Manager prompts, Worker prompts, builtin skills, task/project/team behavior.
- Runtime plane: `openclaw-base`, manager/worker/copaw images, docker-proxy, entrypoints.
- Verification plane: shell tests, controller Go tests, integration suite, GitHub Actions.

3. Verify with the smallest repo-native loop that covers the change.
- Script, prompt, or skill-only changes: use the closest targeted tests or smoke checks, then the smallest relevant integration slice.
- Manager/worker/copaw image changes: build the touched image(s).
- `openclaw-base/` changes: rebuild the base first, then rebuild dependent images with `OPENCLAW_BASE_IMAGE=hiclaw/openclaw-base` and `OPENCLAW_BASE_VERSION=latest`.
- `hiclaw-controller/` changes: run controller tests or CLI tests in addition to integration coverage when the behavior is externally visible.

4. Close out with repo-specific follow-through.
- If the content of a built image changes under `manager/`, `worker/`, `copaw/`, or `openclaw-base/`, add a bullet to `changelog/current.md` before committing.
- Agent-facing files under `manager/agent/`, `manager/agent/worker-agent/`, `manager/agent/copaw-worker-agent/`, `manager/agent/team-leader-agent/`, or `manager/agent/worker-skills/` must be written in second-person voice.
- Call out any env-dependent or unrun verification explicitly.

## Repo-Specific Rules

- `make build` does not build `openclaw-base`; use `make build-openclaw-base` explicitly when you change the shared base layer.
- The current local runtime is still manager-centric: `supervisord` starts MinIO, Tuwunel, Higress, Element Web, `hiclaw-controller`, and the Manager Agent in one container.
- Declarative YAML (`hiclaw apply`) now coexists with the conversational Manager flow. Check both the docs and `hiclaw-controller/` before assuming only one provisioning path exists.
- CI covers both OpenClaw and CoPaw worker paths. The integration workflow also builds `copaw-worker` even when the default worker runtime is OpenClaw.
- Prefer repo-native scripts over ad hoc edits for worker creation, model switching, file sync, task state, team state, or MCP setup.

## Useful Shared Skills

- Use shared `$copaw-repo-dev` when the task goes deep into the embedded CoPaw runtime under `copaw/src/` and needs framework-specific context beyond this repo map.
- Use shared `$gh-address-comments` or `$gh-fix-ci` only for PR review follow-up or GitHub Actions failures.
- Use shared `$openai-docs` only when the task depends on up-to-date OpenAI product behavior.

## References

- [references/workspace-map.md](references/workspace-map.md)
- [references/dev-workflows.md](references/dev-workflows.md)

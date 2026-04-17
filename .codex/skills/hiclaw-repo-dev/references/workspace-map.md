# Workspace Map

## Repo Role

HiClaw is a multi-agent runtime platform built around a Manager plus Worker model with Matrix-based communication, Higress as the AI and MCP gateway, and MinIO as shared storage. The repository now supports both:

- Conversational lifecycle management through the Manager Agent.
- Declarative lifecycle management through `hiclaw-controller` and `hiclaw apply`.

## Current Topology

### Manager container

The manager image is still the primary all-in-one local runtime. `manager/supervisord.conf` starts:

- MinIO
- Tuwunel
- Higress apiserver/controller/pilot/gateway/console
- Element Web
- `hiclaw-controller`
- Manager Agent

That means local development often crosses both infrastructure code and agent behavior in the same container image.

### Worker runtimes

- OpenClaw Worker: `worker/` plus `worker/scripts/worker-entrypoint.sh`
- CoPaw Worker: `copaw/` plus `copaw/scripts/copaw-worker-entrypoint.sh`
- Manager runtime can also switch between OpenClaw and CoPaw via `HICLAW_MANAGER_RUNTIME`

### Declarative controller

`hiclaw-controller/` is a Go controller that supports:

- embedded mode: kine + embedded kube-apiserver + file watcher + controller-runtime manager
- in-cluster mode: controller-runtime against a real Kubernetes API server

Important entry points:

- `hiclaw-controller/cmd/controller/main.go`
- `hiclaw-controller/api/v1beta1/types.go`
- `hiclaw-controller/internal/controller/*.go`
- `hiclaw-controller/internal/executor/*.go`
- `hiclaw-controller/internal/watcher/file_watcher.go`

## Directory Map

### Runtime images and infra

- `openclaw-base/`: shared base image for manager and OpenClaw workers
- `manager/`: all-in-one manager image, init scripts, prompts, builtin skills
- `worker/`: OpenClaw worker image
- `copaw/`: CoPaw worker runtime, packaging, tests
- `docker-proxy/`: restricted Docker socket proxy
- `shared/lib/`: shell libraries copied into multiple images

### Control and provisioning

- `install/`: installer and uninstall flow
- `hiclaw-controller/`: declarative CRD-style control plane
- `scripts/`: replay and local utility scripts
- `hack/`: maintenance scripts

### Agent behavior

- `manager/agent/SOUL.md`: manager identity
- `manager/agent/AGENTS.md`: workspace rules
- `manager/agent/HEARTBEAT.md`: periodic checks
- `manager/agent/skills/`: manager builtin skills
- `manager/agent/worker-agent/`: builtin OpenClaw worker prompt + skills
- `manager/agent/copaw-worker-agent/`: builtin CoPaw worker prompt + skills
- `manager/agent/team-leader-agent/`: team leader prompt + skills
- `manager/agent/worker-skills/`: on-demand skills that can be pushed to workers

### Docs and verification

- `docs/`: current English docs
- `docs/zh-cn/`: Chinese docs
- `docs/design/`: current design notes
- `tests/`: integration suite plus helpers
- `manager/tests/`: shell tests focused on manager-side scripts
- `.github/workflows/`: image builds, integration tests, release flow

## Most Important Entry Points By Task

### Manager startup or service wiring

- `manager/Dockerfile`
- `manager/supervisord.conf`
- `manager/scripts/init/start-manager-agent.sh`
- `manager/scripts/init/setup-higress.sh`
- `manager/scripts/init/start-minio.sh`
- `manager/scripts/init/start-tuwunel.sh`
- `manager/scripts/init/start-mc-mirror.sh`

### Worker lifecycle and sync

- `worker/scripts/worker-entrypoint.sh`
- `copaw/scripts/copaw-worker-entrypoint.sh`
- `manager/scripts/lib/container-api.sh`
- `manager/agent/skills/worker-management/`
- `manager/agent/skills/file-sync-management/`

### Declarative Worker, Team, or Human resources

- `docs/declarative-resource-management.md`
- `docs/import-worker.md`
- `hiclaw-controller/api/v1beta1/types.go`
- `hiclaw-controller/internal/controller/worker_controller.go`
- `hiclaw-controller/internal/controller/team_controller.go`
- `hiclaw-controller/internal/controller/human_controller.go`

### MCP and gateway work

- `manager/scripts/init/setup-higress.sh`
- `manager/agent/skills/mcp-server-management/`
- `manager/agent/skills/matrix-server-management/`
- `manager/agent/skills/channel-management/`

### Agent skill or prompt work

- `manager/agent/TOOLS.md`
- `manager/agent/skills/*/SKILL.md`
- `manager/agent/worker-agent/AGENTS.md`
- `manager/agent/copaw-worker-agent/AGENTS.md`
- `manager/agent/team-leader-agent/AGENTS.md`

### CI or release behavior

- `.github/workflows/build-base.yml`
- `.github/workflows/build.yml`
- `.github/workflows/test-integration.yml`
- `.github/workflows/release.yml`
- `Makefile`

## Feature Surface To Keep In Mind

- Manager bootstraps users, gateway routes, consumers, and default providers.
- Workers are stateless and sync config plus work products through MinIO.
- MCP access is routed through Higress and granted per consumer.
- Teams add Team Leaders, team-scoped workers, and finer-grained human permissions.
- Controller-backed YAML flows coexist with chat-driven Manager flows.
- CoPaw support exists for manager and worker runtimes.
- CMS observability support was added recently and touches both manager and workers.
- Nacos-backed worker discovery/import exists in the manager skill layer and controller package resolution path.

## Current Caveats

- The root `AGENTS.md` mentions `design/` files that are not present in this checkout. Use `docs/design/` plus `hiclaw-controller/` as the current source of truth.
- Local image rebuilds that touch `openclaw-base/` must override both `OPENCLAW_BASE_IMAGE` and `OPENCLAW_BASE_VERSION` for dependent manager/worker builds, otherwise Docker will pull the registry image instead of using the local base.

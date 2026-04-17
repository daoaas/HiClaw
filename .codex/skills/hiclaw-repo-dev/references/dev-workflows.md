# Dev Workflows

## Normal Local Loops

### Build

Use the root `Makefile`.

- `make build`: manager + aliyun manager + copaw manager + worker + copaw worker + docker-proxy
- `make build-manager`
- `make build-worker`
- `make build-manager-copaw`
- `make build-copaw-worker`
- `make build-openclaw-base`
- `make build-hiclaw-controller`

### Critical base-image pitfall

If you changed `openclaw-base/`, do this in two steps:

```bash
make build-openclaw-base
make build-manager build-worker build-copaw-worker \
  OPENCLAW_BASE_IMAGE=hiclaw/openclaw-base \
  OPENCLAW_BASE_VERSION=latest
```

Without the `OPENCLAW_BASE_IMAGE=hiclaw/openclaw-base` override, dependent builds will use the registry image instead of the local base.

### Install and replay

- `HICLAW_LLM_API_KEY=... make install`
- `make uninstall`
- `make replay TASK="..."`
- `make replay-log`

Installer entry point: `install/hiclaw-install.sh`

## Verification Matrix

### Prompt, script, or shell-library changes

Start with the most local checks available:

- `manager/tests/test-*.sh` for manager-side shell behavior when relevant
- focused file inspection or dry-run scripts if the change is in `manager/scripts/` or `shared/lib/`

Then run the smallest relevant integration slice:

- `make test-quick`
- `make test TEST_FILTER="01 02"`
- `make test-installed TEST_FILTER="..."`

### Worker lifecycle, task flow, or Manager behavior

Relevant integration tests live under `tests/` and are named by scenario:

- `01`: manager boot
- `02`: create worker
- `03`: assign task
- `04`: human intervention
- `05`: heartbeat
- `06`: multi-worker collaboration
- `08` to `11`: GitHub and MCP behavior
- `14` onward: newer project, import, config, team, and inline-package scenarios

The repo’s integration workflow defaults to a non-GitHub subset unless a GitHub token is available.

### Controller changes

Run the closest Go tests you can reach from `hiclaw-controller/`:

- `go test ./...` inside `hiclaw-controller/` for broad coverage
- focused tests such as `internal/executor/package_test.go` or `cmd/hiclaw/main_test.go`

If the controller change affects externally visible behavior, pair that with an integration slice that exercises the same workflow.

### GitHub and MCP changes

These usually need:

- `HICLAW_GITHUB_TOKEN=...`
- the relevant tests from `08`, `09`, `10`, or `11`
- end-to-end verification through Manager skills or integration tests, not only config file inspection

## Release and CI Shape

### Build and push

- `build-base.yml`: multi-arch push for `openclaw-base` when that subtree changes
- `build.yml`: multi-arch image push on tags
- `test-integration.yml`: builds CI images, installs HiClaw, enables YOLO mode, and runs the integration suite
- `release.yml`: creates GitHub release content and archives `changelog/current.md`

### CI nuance worth remembering

`test-integration.yml` builds `copaw-worker` even when the selected worker runtime is OpenClaw, because team-worker paths still rely on CoPaw in the workflow matrix.

## Change-Type Checklist

### `manager/`

- Rebuild manager image
- Run the closest manager shell tests
- Run a relevant integration slice
- Update `changelog/current.md` before commit

### `worker/`

- Rebuild worker image
- Run task or worker lifecycle integration slices
- Update `changelog/current.md` before commit

### `copaw/`

- Rebuild copaw worker or manager-copaw image as needed
- Run CoPaw-specific tests plus the relevant integration slice
- Update `changelog/current.md` before commit

### `openclaw-base/`

- Rebuild the base
- Rebuild dependent images using the local base override
- Run at least a smoke-level integration check
- Update `changelog/current.md` before commit

### `hiclaw-controller/`

- Run controller Go tests
- If the change affects provisioning, add an integration slice
- Check whether docs or importer examples also need updates

### `manager/agent/`

- Keep second-person voice
- Preserve builtin markers or managed sections where scripts expect them
- Verify any related shell scripts or agent assembly logic

## Authoring Conventions

- Agent-facing content under `manager/agent/**` is written to the agent as “you”.
- Use repo scripts for worker creation, MCP setup, model switching, task state, and project/team state instead of bypassing them with manual file edits.
- Keep changes to built-image content reflected in `changelog/current.md`.

## Environment Notes

- `HICLAW_LLM_API_KEY` is required for most install/test loops.
- `HICLAW_GITHUB_TOKEN` is only needed for GitHub and MCP-heavy tests.
- China-mainland proxy and mirror guidance is documented in `docs/development.md`.
- Manager runtime: `HICLAW_MANAGER_RUNTIME=openclaw|copaw`
- Worker runtime defaults can be steered during install and in CI.

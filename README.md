# infra-lab

Modular Docker Compose template for local infrastructure experiments. Stack pieces live in optional **plugins** under `infra/compose/services/`; this repository ships the shared layout, networking, operational scripts, and validation only—no bundled application or cloud emulator.

**Related:** [Changelog](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [Agent guide](AGENTS.md)

## Layout

```text
infra-lab/
├── VERSION
├── infra/
│   ├── compose/
│   │   ├── compose.yaml          # Root project; include plugin manifests here
│   │   ├── .env.example
│   │   ├── environments/         # OS-oriented presets to merge into .env
│   │   ├── networks/             # Shared networks (e.g. cloud bridge)
│   │   └── services/             # Plugin service fragments (add your own)
│   ├── data/                     # Persistent state (gitignored)
│   └── backups/                  # Timestamped archives (gitignored)
├── scripts/                      # deploy, stop, status, health, backup, restore
└── src/                          # Optional app code (not used by Compose here)
```

## What you get

- **Composable plugins** — `compose.yaml` uses Compose `include` for networks and per-plugin service files.
- **`cloud` network** — bridge network for attaching multiple services consistently.
- **Local `.env`** — copy `.env.example` to `infra/compose/.env`; presets in `environments/` are starting points.
- **Project identity** — `INFRA_PROJECT_NAME` and `INFRA_ENVIRONMENT` (defaults `infra-lab`, `development`) form the Compose project name `<project>-<environment>`; containers, networks, and named volumes are namespaced automatically (no `container_name` in plugins).
- **Operational scripts** — `./scripts/run <name>` wraps deploy, stop, backup, restore, and health checks.
- **Execution lock** — backup and restore serialize via `infra/backups/.operation-lock`.
- **Data safety** — backup tarballs `infra/data` with SHA-256 checksums; restore confirms, takes a pre-restore snapshot, and rolls back on failure.

Infrastructure hardening patterns (read-only root, capabilities, log rotation, CPU/RAM limits) belong in **your** plugin YAML files; see [Plugin services](#plugin-services).

## Quick start

```bash
cp infra/compose/.env.example infra/compose/.env
# optional: merge infra/compose/environments/ubuntu.env or macos.env

source scripts/lib/compose.sh && "${compose[@]}" config
./scripts/run deploy    # validate config and bring up defined resources
./scripts/run status
```

With no plugins included, `deploy` validates Compose and exits successfully; Docker creates the `cloud` network when the first plugin service attaches to it.

## Plugin services

1. Add a fragment, e.g. `infra/compose/services/my-cache.yaml`, defining `services:` (and optional `volumes:`).
2. Uncomment and adjust an `include` entry in `infra/compose/compose.yaml`:

```yaml
include:
  - networks/cloud.yaml
  - path: services/my-cache.yaml
    project_directory: .
```

3. Add any plugin-specific variables to `.env` (document them in your plugin or in comments).
4. If the plugin writes under `infra/data`, set `INFRA_DATA_HOLD_SERVICES` to its Compose service name(s), comma-separated, so backup and restore stop it gracefully.

Example hardening knobs you can copy into a plugin service definition:

| Concern | Typical Compose fields |
|--------|-------------------------|
| Resources | `cpus`, `mem_limit` |
| Restart | `restart: unless-stopped` |
| Logging | `logging.options.max-size`, `max-file` |
| Security | `read_only`, `tmpfs`, `cap_drop` / `cap_add`, `security_opt` |
| Health | `healthcheck` (enables `depends_on: condition: service_healthy`) |

Attach services to `networks: [cloud]` when they should share the default lab network.

## Scripts

| Script | Purpose |
|--------|---------|
| `deploy` | Validate config, `up -d --wait` for defined services. |
| `stop` | `stop -t 30` for the stack. |
| `status` | `docker compose ps -a`. |
| `health` | Status, health, and restart count per running container. |
| `backup` | Optional stop via `INFRA_DATA_HOLD_SERVICES`, archive `infra/data` to `infra/backups/<timestamp>/`, checksum, restart. |
| `restore` | Verify checksum, confirm, safety backup, swap `infra/data`, recreate data-holding services; rollback on failure. |

Override the env file for scripts:

```bash
INFRA_ENV_FILE=infra/compose/.env ./scripts/run deploy
```

## Environment variables

| Variable | Default | Purpose |
|----------|---------|---------|
| `INFRA_PROJECT_NAME` | `infra-lab` | Project segment of the Compose project name (`-p`); lowercase letters, digits, `-`, `_`. |
| `INFRA_ENVIRONMENT` | `development` | Environment segment; same naming rules. |
| `INFRA_DATA_HOLD_SERVICES` | _(empty)_ | Comma-separated service names to stop before backup/restore; empty = offline backup only. |
| `INFRA_ENV_FILE` | `infra/compose/.env` | Env file path for `scripts/lib/compose.sh` (shell only). |

Resolved Compose project name: **`${INFRA_PROJECT_NAME}-${INFRA_ENVIRONMENT}`** (e.g. `infra-lab-development`). Scripts pass it with `docker compose -p`; do not set a top-level `name:` in `compose.yaml`.

Plugin-specific variables live in your service manifests and `.env`; this repo does not define them.

## Backup and restore

- **Backup:** `./scripts/run backup` creates `infra/backups/<utc-timestamp>-XXXXXX/data.tar.gz` and `checksum.sha256`.
- **Restore:** `./scripts/run restore infra/backups/<timestamp-dir>` — requires `sudo` for directory moves; leaves pre-restore state under `infra/backups/pre-restore.*`.

Do not commit `infra/data/**` or backup trees; they stay gitignored.

## CI

GitHub Actions workflow [`.github/workflows/compose.yml`](.github/workflows/compose.yml) runs `config` via `scripts/lib/compose.sh` for default and alternate project identities.

## Releases

Version is in [`VERSION`](VERSION); history in [`CHANGELOG.md`](CHANGELOG.md). See [`AGENTS.md`](AGENTS.md) for agent release steps.

## License

[MIT](LICENSE) — Copyright (c) 2026 Jayant Rohila
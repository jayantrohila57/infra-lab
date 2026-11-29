# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/), and this project follows [Semantic Versioning](https://semver.org/).

## Unreleased

_Nothing yet._

---

## 0.1.0 — 2026-11-29

Initial **infra-lab** release: a business-agnostic Compose template distilled from reusable infrastructure patterns (modular includes, networking, env management, operational scripts, backup/restore, CI validation). No bundled infrastructure plugins or cloud emulators.

### Repository

- Project identity **infra-lab**; `VERSION` set to `0.1.0`.
- MIT license attribution unchanged.

### Docker Compose

- Root project `infra-lab` with `include` for `networks/cloud.yaml`.
- Empty `infra/compose/services/` ready for optional plugin manifests.
- `.env.example` and `environments/{ubuntu,macos}.env` with `INFRA_DATA_HOLD_SERVICES`.

### Scripts

- `scripts/lib/compose.sh` — `INFRA_ENV_FILE` for env file path.
- `scripts/lib/data-hold.sh` — stop/start services listed in `INFRA_DATA_HOLD_SERVICES`.
- `deploy`, `stop`, `status`, `health`, `backup`, `restore`, `run` — generalized off single-vendor service names.

### Documentation

- README, AGENTS.md, and CONTRIBUTING.md rewritten for infra-lab.
- GitHub issue/PR templates and Cursor rules updated for `jayantrohila57/infra-lab`.

### CI

- Compose `config` validation workflow retained for the root project.
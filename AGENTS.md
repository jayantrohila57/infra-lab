# Agent guide

Instructions for Cursor agents (and humans) working in this repo.

## When the user asks to commit

Follow **[Release workflow (checklist)](#release-workflow-checklist)** end to end:

1. Review **staged and unstaged** changes (`git status`, `git diff`, `git diff --cached`).
2. Update **`CHANGELOG.md`** (and **`README.md`** if usage or layout changed).
3. **Choose the semver bump** from the diff ([Semantic versioning](#semantic-versioning)) — do not default to PATCH.
4. Bump **`VERSION`** and the new **`CHANGELOG`** section to the same `X.Y.Z`.
5. Stage only intentional paths, commit with a clear message, then **`git tag -a vX.Y.Z`** when releasing.

If the user only wants a plain commit (no release), still run step 1, update **Unreleased** in the changelog when behavior changed, and **do not** bump `VERSION` or tag unless they ask for a release.

## Repo role

**infra-lab** is a modular Docker Compose **template**: `infra/compose/` (root manifest, networks, optional `services/` plugins), persistent data (`infra/data/`, gitignored), backups (`infra/backups/`, gitignored), helper scripts (`scripts/`), and an optional app placeholder (`src/`). No bundled plugins, cloud emulators, or CLI—those live in other repositories.

## Version sources of truth

| File | Purpose |
|------|---------|
| [`VERSION`](VERSION) | Current release number (`X.Y.Z`) |
| [`CHANGELOG.md`](CHANGELOG.md) | Human-readable history ([Keep a Changelog](https://keepachangelog.com/)) |
| Git tag `vX.Y.Z` | Immutable pointer to the release **commit** (annotated) |

`VERSION` and the newest `CHANGELOG` section must match before tagging. `git describe --tags` should agree after the tag exists.

## Before any release work

1. **Inspect the full change set** (not only staged files):

 ```bash
 git status
 git diff # unstaged
 git diff --cached # staged
 git diff --cached --stat
 ```

2. **Decide scope** — everything that will ship in this release should be reflected in docs and version files. Unrelated local edits should be unstaged or split into another commit.

3. **Do not commit or tag** unless the user explicitly asks. Prepare files and suggest the commit message; the user (or an explicit request) cuts the commit and tag.

## Release workflow (checklist)

Use this when cutting a versioned release—not for every small commit unless the user wants a release.

### 1. Review changes

- [ ] `git status` — know untracked, staged, and unstaged paths
- [ ] `git diff` and `git diff --cached` — summarize **what** changed and **why**
- [ ] Exclude secrets — only `infra/compose/.env.example` is committed; local `.env` stays gitignored

### 2. Update `CHANGELOG.md`

- [ ] Add bullets under **Unreleased** while work is in progress, **or** open a new section when cutting the release
- [ ] On release: move **Unreleased** content into `## X.Y.Z — YYYY-MM-DD` (newest first, keep `---` between versions)
- [ ] Group by theme (Documentation, Scripts, Docker Compose, Repository, …)
- [ ] Leave **Unreleased** as `_Nothing yet._` or empty placeholder

### 3. Update `README.md` (when user-facing behavior changes)

Update **only if** the release changes how someone uses the repo:

- [ ] Layout tree (`VERSION`, `CHANGELOG.md`, `AGENTS.md`, new paths)
- [ ] Quick start, Compose layout, env vars, scripts, networking, plugins
- [ ] **Releases** section — keep it short; point here for the full process

Skip README edits for internal-only or changelog-only releases.

### 4. Bump `VERSION`

- [ ] Classify the release using **[Semantic versioning](#semantic-versioning)** (write the bump and one-line reason in the commit body).
- [ ] Set `VERSION` to the same `X.Y.Z` as the new `CHANGELOG` section.

## Semantic versioning

`VERSION` and tags must follow [SemVer 2.0.0](https://semver.org/spec/v2.0.0.html). **Pick the bump from what shipped in this release**, not habit.

### Decision order

Answer these **in order**; use the **first** level that applies:

1. **MAJOR** `X+1.0.0` — Would an existing user with a working setup **break** after pull without deliberate changes?
2. **MINOR** `X.Y+1.0` — New **optional** capability, env vars, services, or layout they can ignore?
3. **PATCH** `X.Y.Z+1` — Fixes, docs, CI, polish, or internal-only changes with **no** new knobs?

If multiple apply, use the **highest** bump (e.g. breaking + feature → MAJOR).

### What counts as breaking (MAJOR)

Examples for **this** repo:

- Removing or renaming required env vars without defaults (e.g. dropping `INFRA_DATA_HOLD_SERVICES` documentation or changing backup paths)
- Changing default bind addresses or renaming `infra/compose/` entrypoints users rely on
- Breaking `scripts/run` command names or backup archive layout without migration notes

### What counts as MINOR

- New **optional** env vars with defaults
- New documented plugin patterns, networks, or `environments/*` presets
- New `scripts/*` helpers; new GitHub workflow that does not change runtime
- New documented hardening or ops patterns users can adopt optionally

### What counts as PATCH

- README / AGENTS / CONTRIBUTING / CHANGELOG-only
- Bug fixes (wrong volume path, CI `config` fix, missing keys in `.env.example`)
- Typos, formatting, commit-message or agent-docs policy

### Before you bump

```text
Current VERSION: (cat VERSION)
Shipped in this commit: (from git diff --cached)
Chosen bump: PATCH | MINOR | MAJOR because: <one sentence>
New VERSION: X.Y.Z
```

Include **`SemVer: PATCH because …`** (or MINOR/MAJOR) as the **first line of the commit body** on release commits.

### 5. Commit (user or explicit request)

- [ ] Stage intentional files only (`git add` paths, not blind `git add .` if junk is present)
- [ ] One commit per release is typical: version + changelog + readme
- [ ] Write the message using **[Commit messages](#commit-messages)** below — not a vague one-liner

### 6. Tag after the release commit

```bash
git tag -a vX.Y.Z -m "X.Y.Z"
# git push origin main --tags # when using a remote
```

- [ ] Verify: `cat VERSION` and `git describe --tags` → `vX.Y.Z`

## Commit messages

Every commit needs a **specific** subject and, for releases or non-trivial changes, a **body** that explains what changed and why.

### Rules

- **Imperative mood** in the subject: “Add …”, “Fix …”, “Harden …” (not “Added” or “Adds”).
- **Subject ≤ 72 characters**; no period at the end.
- **Say what and why**, not “update files” or “misc changes”.
- **Release commits** must use subject `Release vX.Y.Z` and a body with 2–5 bullets tied to the actual diff.
- **Non-release commits** use a normal subject; body optional for tiny fixes, required when touching compose, env, or CI.

### Release commit template

```text
Release vX.Y.Z

SemVer: PATCH|MINOR|MAJOR because <one sentence tied to the diff>.

- <concrete change 1>
- <concrete change 2>
- <docs: README/CHANGELOG if applicable>
```

## Day-to-day changes (no release)

1. Make code/config changes.
2. If behavior changes, add a short note under **Unreleased** in `CHANGELOG.md`.
3. Update `README.md` when usage or layout changes.
4. **Do not** bump `VERSION` or tag until the user runs the release workflow above.

## Scripts and Compose conventions

- Compose from repo root: `source scripts/lib/compose.sh && "${compose[@]}" …` (project name from `INFRA_PROJECT_NAME` + `INFRA_ENVIRONMENT`)
- Helpers: `./scripts/run <name>` (see `scripts/*.sh`)
- Env file override: `INFRA_ENV_FILE=…`
- Prefer minimal diffs; match existing style in `compose.yaml` and shell scripts.
- **Do not** delete `infra/data/**` or committed backup trees on disk; gitignore only prevents tracking.

## Git safety

- Never change `git config`, force-push `main`, or skip hooks unless the user explicitly requests it.
- Do not commit `.env` secrets or `infra/data/**` runtime state.

## GitHub (this repo)

- Use **jayantrohila57** for `origin`, `gh`, and any URLs documented here.
- Prefer `https://github.com/jayantrohila57/infra-lab.git` for push (matches `gh` for that account).
- Do not record other GitHub accounts in this repo’s docs, config, or commits.
- Do not reference or add remotes to the former Floci upstream repository.
# Contributing

Thanks for improving **infra-lab**.

## Scope

This repository is a **template**: shared Compose layout, scripts, and docs. Infrastructure plugins and business applications belong in separate repos or in local `infra/compose/services/*.yaml` files you maintain—avoid committing vendor-specific stacks here unless the project explicitly adopts them.

## Pull requests

1. Open an issue or discuss the change first for large layout or script behavior changes.
2. Keep diffs focused; match existing shell and Compose style.
3. Update **README.md** when usage changes; add notes under **Unreleased** in **CHANGELOG.md** when behavior changes.
4. Test locally when you can:

```bash
cp infra/compose/.env.example infra/compose/.env
docker compose -f infra/compose/compose.yaml --env-file infra/compose/.env config
./scripts/run deploy
```

5. Fill out the [pull request template](.github/pull_request_template.md).

## Secrets

Do not commit real credentials. Local `infra/compose/.env` is gitignored; only **`.env.example`** belongs in git.

## Releases

Maintainers cut releases per [AGENTS.md](AGENTS.md). Contributors usually land changes on `main` under **Unreleased** until a version bump.
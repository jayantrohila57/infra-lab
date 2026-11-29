compose=(
  docker compose
  --env-file "${INFRA_ENV_FILE:-infra/compose/.env}"
  -f infra/compose/compose.yaml
)
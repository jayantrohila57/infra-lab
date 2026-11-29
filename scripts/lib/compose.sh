# shellcheck shell=bash
# Shared docker compose invocation; sources the env file and resolves -p from project identity.

INFRA_ENV_FILE="${INFRA_ENV_FILE:-infra/compose/.env}"

if [[ ! -f "$INFRA_ENV_FILE" ]]; then
  echo "Env file not found: $INFRA_ENV_FILE" >&2
  return 1 2>/dev/null || exit 1
fi

set -a
# shellcheck disable=SC1090
source "$INFRA_ENV_FILE"
set +a

_infra_validate_compose_identifier() {
  local label=$1
  local value=$2

  if [[ -z "$value" ]]; then
    echo "$label must not be empty." >&2
    return 1
  fi

  if [[ ${#value} -gt 63 ]]; then
    echo "$label must be at most 63 characters (got ${#value})." >&2
    return 1
  fi

  if [[ ! "$value" =~ ^[a-z0-9][a-z0-9_-]*$ ]]; then
    echo "Invalid $label '$value': use lowercase letters, digits, dashes, or underscores; start with a letter or digit." >&2
    return 1
  fi
}

INFRA_PROJECT_NAME="${INFRA_PROJECT_NAME:-infra-lab}"
INFRA_ENVIRONMENT="${INFRA_ENVIRONMENT:-development}"

_infra_validate_compose_identifier "INFRA_PROJECT_NAME" "$INFRA_PROJECT_NAME"
_infra_validate_compose_identifier "INFRA_ENVIRONMENT" "$INFRA_ENVIRONMENT"

INFRA_COMPOSE_PROJECT_NAME="${INFRA_PROJECT_NAME}-${INFRA_ENVIRONMENT}"
_infra_validate_compose_identifier "Compose project name" "$INFRA_COMPOSE_PROJECT_NAME"

compose=(
  docker compose
  --env-file "$INFRA_ENV_FILE"
  -p "$INFRA_COMPOSE_PROJECT_NAME"
  -f infra/compose/compose.yaml
)
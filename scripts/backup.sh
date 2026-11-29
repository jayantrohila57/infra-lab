#!/usr/bin/env bash

set -euo pipefail
umask 077

cd "$(dirname "$0")/.."

# shellcheck source=scripts/lib/compose.sh
source scripts/lib/compose.sh
# shellcheck source=scripts/lib/lock.sh
source scripts/lib/lock.sh
# shellcheck source=scripts/lib/backup.sh
source scripts/lib/backup.sh
# shellcheck source=scripts/lib/data-hold.sh
source scripts/lib/data-hold.sh

set -a
# shellcheck disable=SC1091
source "${INFRA_ENV_FILE:-infra/compose/.env}"
set +a

acquire_lock

cleanup() {
  local status=$?
  start_data_hold_services || status=1
  release_lock || status=1
  exit "$status"
}

trap cleanup EXIT

stop_data_hold_services

create_backup
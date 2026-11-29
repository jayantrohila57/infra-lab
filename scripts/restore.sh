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

backup="${1:?Provide a backup directory}"

staging=""
rollback=""
recovery_required=false

acquire_lock

cleanup() {
  local status=$?
  trap - EXIT

  if [[ "$recovery_required" == "true" ]]; then
    echo "Restoration failed. Attempting rollback..."

    if (
      stop_data_hold_services || exit 1

      if [[ -d "$rollback/data" ]]; then
        if [[ -d infra/data ]]; then
          sudo mv infra/data "$rollback/failed-data" || exit 1
        fi

        sudo mv "$rollback/data" infra/data || exit 1
      fi

      test -d infra/data || exit 1

      recreate_data_hold_services || exit 1
    ); then
      echo "Rollback completed."
    else
      echo "Rollback failed. Manual recovery required." >&2
      echo "Recovery directory: $rollback" >&2
      status=1
    fi
  fi

  if [[ -n "$staging" ]]; then
    rm -rf -- "$staging" || status=1
  fi

  release_lock || status=1

  exit "$status"
}

trap cleanup EXIT

echo "Verifying backup integrity..."

(
  cd "$backup"

  if command -v sha256sum >/dev/null; then
    sha256sum -c checksum.sha256
  else
    shasum -a 256 -c checksum.sha256
  fi
)

echo "Extracting backup into staging directory..."

staging=$(mktemp -d infra/backups/restore-staging.XXXXXX)

tar -xzpf "$backup/data.tar.gz" -C "$staging"

test -d "$staging/data"

read -r -p "Restore backup and replace current state? [y/N] " confirm

if [[ "$confirm" != "y" ]]; then
  echo "Restoration cancelled."
  exit 0
fi

rollback=$(mktemp -d infra/backups/pre-restore.XXXXXX)

sudo -v

echo "Stopping services that hold persistent data..."

recovery_required=true

stop_data_hold_services

echo "Creating safety backup..."

create_backup

echo "Restoring persistent data..."

sudo mv infra/data "$rollback/data"
mv "$staging/data" infra/data

echo "Starting and validating infrastructure..."

recreate_data_hold_services

recovery_required=false

echo "Previous state preserved at: $rollback/data"
echo "Restoration completed."
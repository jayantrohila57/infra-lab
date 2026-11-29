#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

source scripts/lib/compose.sh
source scripts/lib/lock.sh

acquire_lock
trap release_lock EXIT

echo "Stopping infrastructure..."
"${compose[@]}" stop -t 30

echo "Infrastructure stopped."
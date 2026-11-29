#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

source scripts/lib/compose.sh
source scripts/lib/lock.sh

acquire_lock
trap release_lock EXIT

echo "Validating configuration..."
"${compose[@]}" config --quiet

mapfile -t services < <("${compose[@]}" config --services)

if [[ ${#services[@]} -eq 0 ]]; then
  echo "No plugin services are included; configuration is valid."
  echo "Add manifests under infra/compose/services/ and include them in compose.yaml to deploy."
  exit 0
fi

echo "Starting infrastructure..."
"${compose[@]}" up -d --wait --wait-timeout 120

echo "Deployment completed."
"${compose[@]}" ps
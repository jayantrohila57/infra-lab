#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

# shellcheck source=scripts/lib/compose.sh
source scripts/lib/compose.sh

mapfile -t ids < <("${compose[@]}" ps -q 2>/dev/null || true)

if [[ ${#ids[@]} -eq 0 ]]; then
  echo "No Compose services are running."
  exit 0
fi

for cid in "${ids[@]}"; do
  [[ -z "$cid" ]] && continue
  docker inspect "$cid" --format \
    '{{.Name}} ({{index .Config.Labels "com.docker.compose.service"}}): Status={{.State.Status}} | Health={{if .State.Health}}{{.State.Health.Status}}{{else}}n/a{{end}} | Restarts={{.RestartCount}}' \
    | sed 's#^/##'
done
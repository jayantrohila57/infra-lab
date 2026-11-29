#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

source scripts/lib/compose.sh

"${compose[@]}" ps -a
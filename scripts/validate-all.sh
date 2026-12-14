#!/usr/bin/env bash
# fmt + validate every environment (no cloud credentials needed). Works with terraform or tofu.
set -euo pipefail
cd "$(dirname "$0")/.."
TF="${TF:-terraform}"
$TF fmt -check -recursive
for env in */envs/*/; do
  echo "== $env"
  $TF -chdir="$env" init -backend=false -input=false >/dev/null
  $TF -chdir="$env" validate
done

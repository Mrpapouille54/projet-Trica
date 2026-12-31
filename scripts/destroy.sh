#!/usr/bin/env bash
# Detruit un ou plusieurs environnements : bash scripts/destroy.sh prod
set -euo pipefail
[ $# -gt 0 ] || { echo "Usage : $0 env [env...]"; exit 1; }
cd "$(dirname "$0")/../terraform/environments"
for ENV in "$@"; do
  # les composants d'abord, le reseau en dernier
  for DIR in $(ls -d "$ENV"/*/ | grep -v '/network/$') "$ENV/network/"; do
    (cd "$DIR" && terraform init -input=false >/dev/null && terraform destroy)
  done
done

#!/usr/bin/env bash
# Liste les composants Terraform a traiter.
#   detect.sh <plage git>    composants modifies (directement ou via un module)
#   detect.sh --all [env]    tous les composants, ou ceux d'un environnement
set -euo pipefail

ONLY=""; CHANGED=""
if [ "$1" = "--all" ]; then ONLY="${2:-}"; else CHANGED=$(git diff --name-only "$1"); fi

first='[]'; others='[]'
for dir in terraform/environments/*/*; do
  ls "$dir"/*.tf >/dev/null 2>&1 || continue
  env=$(basename "$(dirname "$dir")")
  component=$(basename "$dir")
  modules=$(cat "$dir"/*.tf | { grep -oE '\.\./\.\./\.\./modules/[^"/]+' || true; } | sed 's#.*/##' | sort -u | xargs)

  if [ -z "$CHANGED" ]; then
    [ "$1" = "--all" ] || continue
    [ -z "$ONLY" ] || [ "$ONLY" = "$env" ] || continue
  else
    hit=no
    grep -q "^$dir/" <<<"$CHANGED" && hit=yes
    for m in $modules; do
      grep -q "^terraform/modules/$m/" <<<"$CHANGED" && hit=yes
    done
    [ "$hit" = yes ] || continue
  fi

  item=$(jq -nc --arg env "$env" --arg component "$component" --arg dir "$dir" --arg modules "$modules" \
    '{env: $env, component: $component, dir: $dir, modules: $modules}')
  # le reseau passe en premier, tout le reste ensuite
  if [ "$component" = network ]; then
    first=$(jq -c --argjson i "$item" '. + [$i]' <<<"$first")
  else
    others=$(jq -c --argjson i "$item" '. + [$i]' <<<"$others")
  fi
done

echo "first=$first"
echo "others=$others"
echo "all=$(jq -nc --argjson a "$first" --argjson b "$others" '$a + $b')"

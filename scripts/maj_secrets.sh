#!/usr/bin/env bash
# A lancer a chaque nouvelle session du Learner Lab
set -euo pipefail
aws sts get-caller-identity >/dev/null
for NOM in aws_access_key_id aws_secret_access_key aws_session_token; do
  VALEUR=$(aws configure get "$NOM")
  SECRET=${NOM^^}
  # depot : utilise par la CI
  printf '%s' "$VALEUR" | gh secret set "$SECRET"
  # environnements : utilises par le CD
  for ENV in dev staging prod; do
    printf '%s' "$VALEUR" | gh secret set "$SECRET" --env "$ENV"
  done
done

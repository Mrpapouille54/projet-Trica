#!/usr/bin/env bash
# Cree et securise les 3 buckets d'etat Terraform (a lancer une seule fois)
# Si un nom est deja pris : SUFFIX=-mesinitiales bash scripts/create_bucket.sh
set -euo pipefail
REGION=us-east-1
SUFFIX="${SUFFIX:-}"

for ENV in dev staging prod; do
  BUCKET="heh-tfstate-${ENV}${SUFFIX}"
  if aws s3api head-bucket --bucket "$BUCKET" 2>/dev/null; then
    echo "$BUCKET existe deja"
  else
    aws s3api create-bucket --bucket "$BUCKET" --region "$REGION"
  fi
  # Aucun acces public
  aws s3api put-public-access-block --bucket "$BUCKET" --public-access-block-configuration \
    BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
  # Historique des versions de l'etat
  aws s3api put-bucket-versioning --bucket "$BUCKET" --versioning-configuration Status=Enabled
  # Chiffrement au repos
  aws s3api put-bucket-encryption --bucket "$BUCKET" --server-side-encryption-configuration \
    '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
  echo "OK : $BUCKET"
done

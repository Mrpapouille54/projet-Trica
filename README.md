# Automatisation d'une infrastructure AWS avec Terraform et GitHub Actions

## Architecture
Par environnement (us-east-1) : un VPC, 2 sous-reseaux publics, 2 prives, Internet Gateway, NAT Gateway,
une instance EC2 Nginx publique (HTTP seul, pas de SSH). State dans un bucket S3 par environnement.

| | dev | staging | prod |
|---|---|---|---|
| CIDR | 10.10.0.0/16 | 10.20.0.0/16 | 10.30.0.0/16 |
| Instance | t3.micro | t3.small | t3.medium |
| NAT Gateways | 1 | 1 | 2 |
| Approbation | non | non | oui |

Les noms de buckets demandes etant deja pris, le suffixe `-gguillery` a ete ajoute.

## Arborescence
- `terraform/modules/` : logique commune
- `terraform/environments/<env>/<composant>/` : valeurs et backend
- `.github/workflows/` : `ci.yml`, `cd.yml`, `deploy.yml`
- `scripts/` : buckets, configuration GitHub, secrets, detection, destruction

## Mise en route
1. `SUFFIX=-gguillery bash scripts/create_bucket.sh`
2. `bash scripts/setup_github.sh`
3. `bash scripts/maj_secrets.sh` (a chaque session du Learner Lab)

## Pipelines
- **CI** (pull request) : detection, fmt, init, validate, plan, TFLint, Checkov, Infracost, commentaire, `check`.
- **CD** (fusion dans main) : detection, reseaux puis autres composants, plan en artefact, approbation
  pour prod, apply, verification HTTP.
- `detect.sh` retient un composant si son dossier ou un module qu'il utilise a change.
- Ajouter un environnement ou un composant : ajouter un dossier (et son bucket). `network` passe en premier.
- Relance manuelle : `gh workflow run cd.yml -f env=dev`

## Limites
- Si le reseau d'un environnement n'existe pas, la CI differe le plan des composants qui en dependent.
- Une approbation prod en attente retarde les composants applicatifs des autres environnements.
- Les identifiants du Learner Lab expirent.

## Securite
Voir `docs/securite.md`.

## Destruction
`bash scripts/destroy.sh prod staging dev`

## Source d'inspiration
Zencore, « The only Terraform pipeline you will ever need » :
https://medium.com/zencore/the-only-terraform-pipeline-you-will-ever-need-github-actions-for-multi-environment-deployments-a2cb25d72473

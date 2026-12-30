#!/usr/bin/env bash
# A lancer une fois : environnements GitHub et protection de main
set -euo pipefail
REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)

for ENV in dev staging prod; do
  echo '{"deployment_branch_policy":{"protected_branches":false,"custom_branch_policies":true}}' |
    gh api -X PUT "repos/$REPO/environments/$ENV" --input - >/dev/null
  # seule la branche main peut utiliser cet environnement
  gh api -X POST "repos/$REPO/environments/$ENV/deployment-branch-policies" -f name=main >/dev/null 2>&1 || true
  echo "Environnement $ENV OK"
done

gh api -X PUT "repos/$REPO/branches/main/protection" --input - >/dev/null <<'JSON'
{
  "required_status_checks": { "strict": true, "contexts": ["check"] },
  "enforce_admins": true,
  "required_pull_request_reviews": { "required_approving_review_count": 0 },
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false
}
JSON
echo "Branche main protegee"

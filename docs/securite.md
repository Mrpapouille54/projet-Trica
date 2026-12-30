# Choix de securite

| Choix | Raison | Limite |
|---|---|---|
| Permissions par job, `contents: read` par defaut | Moindre privilege | L'appelant doit autoriser `issues: write` pour le job d'approbation |
| `issues: write` utilise par le seul job `approval` (prod) | manual-approval cree une issue | |
| Secrets dans les environnements GitHub, limites a `main` | Une autre branche ne peut pas utiliser ces environnements | La CI utilise des secrets de depot |
| Identifiants temporaires du Learner Lab | Ils expirent | A renouveler a chaque session ; OIDC serait preferable mais demande de creer un role IAM |
| Numero de compte masque | Depot public | |
| Artefact de plan conserve 1 jour | Un plan peut contenir des donnees sensibles | Visible sur un depot public pendant ce delai |
| main protegee : PR et check `check` obligatoires, pas de force-push | Rien n'arrive sans verification | 0 revue exigee : on ne peut pas approuver sa propre PR |

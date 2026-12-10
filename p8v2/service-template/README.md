# $REPO_NAME

Created from the platform's service template. It's already live at https://$REPO_NAME.lab.example, running a starter image.

- Put your code in `app/` and build it with the pipeline; then change the digest in `deploy/envs/production/kustomization.yaml` in a pull request.
- `ci/gate.sh` checks every change against the platform's policies before it merges.
- Ownership and links: `catalog-info.yaml`. What to do when it breaks: `runbook.md`.

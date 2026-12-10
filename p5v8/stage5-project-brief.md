# Project brief: Git to production

**Scenario (fictional):** the hello team wants every change to reach production the same way: reviewed, tested, built once, signed, and deployed from Git. Nobody runs `kubectl apply` against production.

## Requirements

1. **App repo:** pull requests run tests, a Dockerfile lint and a secrets scan. A merge to `main` builds the image **once**, pushes it, and records its digest.
2. **Supply chain:** the pipeline generates an SBOM, signs the image and attaches the signed SBOM, all by digest.
3. **Staging:** the pipeline opens a pull request to the deployment repo that changes only the staging digest.
4. **Production:** a person promotes the *same digest* to production in a reviewed pull request.
5. **Gates:** every pull request to the deployment repo renders each environment and checks signatures and admission policies.
6. **Cluster:** Argo CD deploys both environments with self-heal; admission policies (from Git) block privileged pods and unpinned images; the team can read production but not change it.

## Deliverables

- the app repo, deployment repo and cluster-config repo
- `verify-stage5.sh` output with every check passing
- one failed gate (a pull request the gate blocked) and how you fixed it
- one page of notes: what each gate protects against, and what's still not covered

## How it's judged

- the same digest runs in staging and production, and it verifies against your key
- no pipeline or person holds write access to production; Git is the only way in
- you've shown each check can fail, not just pass
- a teammate can add a new app by following your README

# P5-V8 · Stage 5 Project: Git to Production

Stage 5 · Delivery: CI/CD and GitOps · Lesson 58 of 99

*Put the whole stage together: a release pipeline that builds once and signs, pull requests that promote a digest from staging to production, gates that check every change, and Argo CD doing the deploys. Along the way, the gates caught the course's own mistakes.*

**Video:** this lesson's video is linked from chapter P5-V8 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Build a full path from pull request to production, with GitOps, policy checks, and signed images.

## Before you start

Your labs from P5-V1 to P5-V7. Time: about 12 to 16 hours.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`cluster-config/apps/hello-staging.yaml`](cluster-config/apps/hello-staging.yaml)
- [`cluster-config/apps/hello.yaml`](cluster-config/apps/hello.yaml)
- [`cluster-config/apps/platform-policies.yaml`](cluster-config/apps/platform-policies.yaml)
- [`cluster-config/apps/web-access.yaml`](cluster-config/apps/web-access.yaml)
- [`cluster-config/policies/bindings.yaml`](cluster-config/policies/bindings.yaml)
- [`cluster-config/policies/no-privileged.yaml`](cluster-config/policies/no-privileged.yaml)
- [`cluster-config/policies/require-digest.yaml`](cluster-config/policies/require-digest.yaml)
- [`cluster-config/policies/require-team-label.yaml`](cluster-config/policies/require-team-label.yaml)
- [`cluster-config/root.yaml`](cluster-config/root.yaml)
- [`hello-app/.github/workflows/release.yml`](hello-app/.github/workflows/release.yml)
- [`hello-deploy/.github/workflows/gate.yml`](hello-deploy/.github/workflows/gate.yml)
- [`hello-deploy/base/deployment.yaml`](hello-deploy/base/deployment.yaml)
- [`hello-deploy/base/kustomization.yaml`](hello-deploy/base/kustomization.yaml)
- [`hello-deploy/base/service.yaml`](hello-deploy/base/service.yaml)
- [`hello-deploy/ci/gate.sh`](hello-deploy/ci/gate.sh)
- [`hello-deploy/envs/production/kustomization.yaml`](hello-deploy/envs/production/kustomization.yaml)
- [`hello-deploy/envs/staging/kustomization.yaml`](hello-deploy/envs/staging/kustomization.yaml)
- [`hello-deploy/policies/no-privileged.yaml`](hello-deploy/policies/no-privileged.yaml)
- [`hello-deploy/policies/only-signed-images.yaml`](hello-deploy/policies/only-signed-images.yaml)
- [`hello-deploy/policies/require-digest.yaml`](hello-deploy/policies/require-digest.yaml)
- [`stage5-project-brief.md`](stage5-project-brief.md)
- [`verify-stage5.sh`](verify-stage5.sh)

## Steps

1. Build the release pipeline: build once, SBOM, sign, and open a staging pull request that changes one line.
2. Gate every change to the deployment repository: render each environment, verify signatures, and run the policies.
3. Promote a digest from staging to production by pull request, and check both run the identical signed image.
4. Run the acceptance script until it passes. Then make each check fail at least once, on purpose, and confirm it fails for the right reason.
5. Write down what each gate stops, and what could still get through.

#### Deliverables

| Deliverable | What it contains |
|---|---|
| App and deployment repos | Workflows, chart or kustomizations, policies, and Applications |
| Release evidence | A release run, its staging PR, and its promotion PR |
| Acceptance output | A passing run, and a failing run for each check |
| Threat notes | What each gate stops, and what could still get through |
| README | How a teammate adds a new app |

## You're done when

- [ ] The same signed digest runs in staging and production.
- [ ] Every acceptance check has failed once, for the right reason.
- [ ] A teammate can add a new app from your README.

## If it doesn't work

- **The pipeline's pull request changes the whole file.** Write the file once in the tool's own format, so later edits change one line.
- **A push is rejected with a bot's identity.** A job saved its token in a shared credential store. Turn off the credential helper in the job, or use fresh runners.

## About this kit

Builds on every lab in this stage: Gitea (or another Git server), Argo CD, the admission policies, cosign and the Kyverno CLI.

| Path | What it is |
|---|---|
| `stage5-project-brief.md` | the brief, deliverables and how it's judged |
| `hello-app/.github/workflows/release.yml` | merge to main → test, build once, push, SBOM, sign, attest, open a staging pull request |
| `hello-deploy/base/`, `envs/staging/`, `envs/production/` | one base, one digest per environment (Kustomize) |
| `hello-deploy/ci/gate.sh` + `.github/workflows/gate.yml` | every pull request: render each environment, check signatures and policies |
| `hello-deploy/policies/` | the policies the gate checks (signatures, digests, privileged) |
| `cluster-config/apps/` | Argo CD Applications: production, staging, team access, admission policies |
| `cluster-config/policies/` | the admission policies, deployed by Argo CD |
| `verify-stage5.sh` | ten acceptance checks against the live cluster |

```bash
# promotion: copy the digest that passed in staging to production, in a pull request
d=$(grep -- "- digest:" envs/staging/kustomization.yaml | cut -d" " -f3)
(cd envs/production && kustomize edit set image localhost:5000/hello@$d)
ci/gate.sh                                   # before you push

COSIGN_FLAGS=--insecure-ignore-tlog=true ./verify-stage5.sh   # drop the flag if you use the public transparency log
```

Set the release workflow's variables (`REGISTRY`, `DEPLOY_REPO`, `FORGE_API`) and secrets (`COSIGN_KEY`, `COSIGN_PASSWORD`, `DEPLOY_TOKEN`) for your setup.
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

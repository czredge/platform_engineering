# P5-V2 · Artifacts and Environments

Stage 5 · Delivery: CI/CD and GitOps · Lesson 52 of 99

*If production runs a different build than the one you tested, you didn't really test it. Build one image per commit, deploy it to dev by digest, prove a rebuild isn't the same thing, and promote the exact image to prod behind an approval.*

**Video:** this lesson's video is linked from chapter P5-V2 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Promote the same image digest from dev to prod, with a manual approval step.

## Before you start

Your registry from P4-V2, and the dev and prod Helm releases from P4-V10. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`.github/workflows/deliver.yml`](.github/workflows/deliver.yml)
- [`WORKSHEET.md`](WORKSHEET.md)
- [`hello-chart/Chart.yaml`](hello-chart/Chart.yaml)
- [`hello-chart/templates/_helpers.tpl`](hello-chart/templates/_helpers.tpl)
- [`hello-chart/templates/configmap.yaml`](hello-chart/templates/configmap.yaml)
- [`hello-chart/templates/deployment.yaml`](hello-chart/templates/deployment.yaml)
- [`hello-chart/templates/hpa.yaml`](hello-chart/templates/hpa.yaml)
- [`hello-chart/templates/service.yaml`](hello-chart/templates/service.yaml)
- [`hello-chart/values-dev.yaml`](hello-chart/values-dev.yaml)
- [`hello-chart/values-prod.yaml`](hello-chart/values-prod.yaml)
- [`hello-chart/values.yaml`](hello-chart/values.yaml)

## Steps

1. Build and push one image for your current commit, and record the digest:
```
TAG=$(git rev-parse --short HEAD)
docker build -t localhost:5000/hello:$TAG . && docker push localhost:5000/hello:$TAG
DIGEST=$(docker inspect --format '{{index .RepoDigests 0}}' localhost:5000/hello:$TAG | cut -d@ -f2)
```
2. Deploy it to dev by digest, and check the version it reports:
```
helm upgrade hello-dev ./hello-chart -n dev -f values-dev.yaml --set image.digest=$DIGEST
```
3. Rebuild the same commit with `--no-cache`, push it under another tag, and compare the two digests.
4. Promote the first digest to prod with prod's values, then prove both run the identical image:
```
helm upgrade hello-prod ./hello-chart -n prod -f values-prod.yaml --set image.digest=$DIGEST
kubectl get pods -n dev -o jsonpath='{.items[0].status.containerStatuses[0].imageID}'; echo
kubectl get pods -n prod -o jsonpath='{.items[0].status.containerStatuses[0].imageID}'; echo
```
5. Diff the two releases' values: `diff <(helm get values hello-dev -n dev) <(helm get values hello-prod -n prod)`
6. Add the folder's three-job workflow to your repository, and set up a `production` environment with a required reviewer.

## You're done when

- [ ] Dev and prod run the identical image ID.
- [ ] A no-cache rebuild of the same commit gave a different digest.
- [ ] The values diff shows only configuration, and prod needs an approval.

## If it doesn't work

- **Dev doesn't answer right after the upgrade.** A single replica means a brief gap while it's replaced. Wait a few seconds, and retry.
- **The pod pulls by tag, not digest.** Check the chart's image line uses `image.digest` when it's set: `helm template ... | grep image:`.

## About this kit

| File | What it is |
|---|---|
| `hello-chart/` | the Helm chart, now with `image.digest` (deploy an exact image) |
| `.github/workflows/deliver.yml` | build once → deploy to dev → approval → deploy the same digest to production |
| `WORKSHEET.md` | the task, step by step |

The workflow needs a registry and a cluster your GitHub runner can reach, plus the `dev` and `production` environments
(Settings → Environments; add yourself as a required reviewer on `production`). In a home lab, you can follow the same steps by hand,
as shown in the video: build once, push, deploy the digest to dev, check it, then deploy the same digest to prod.
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

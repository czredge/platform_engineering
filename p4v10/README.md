# P4-V10 · Packaging with Helm

Stage 4 · Containers and Kubernetes · Lesson 49 of 99

*Copying YAML for every environment doesn't last. Turn the lab app into a Helm chart, install it to dev and prod with different values, upgrade it, watch a bad upgrade fail, and roll back with one command.*

**Video:** this lesson's video is linked from chapter P4-V10 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Turn the lab app's manifests into a Helm chart with separate dev and prod values.

## Before you start

Your `hello` manifests from P4-V4 to P4-V9, and Helm installed from helm.sh. Time: about 75 minutes, including the video.

## Files

This folder holds:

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

1. Lint and render the chart:
```
helm lint ./hello
helm template hello-prod ./hello -f values-prod.yaml | less
```
2. Install a dev and a prod release, and check both answer with their own greeting:
```
helm install hello-dev ./hello -n dev --create-namespace -f values-dev.yaml
helm install hello-prod ./hello -n prod --create-namespace -f values-prod.yaml
helm list -A
```
3. Upgrade prod to 1.2, then try the broken 1.3 with a deadline:
```
helm upgrade hello-prod ./hello -n prod -f values-prod.yaml --set image.tag=1.2
helm upgrade hello-prod ./hello -n prod -f values-prod.yaml --set image.tag=1.3 --wait --timeout 60s
```
4. Roll back, and show the history and the values prod is really running with:
```
helm history hello-prod -n prod
helm rollback hello-prod 2 -n prod
helm get values hello-prod -n prod
```

## You're done when

- [ ] Dev and prod run from one chart, with different values.
- [ ] The 1.3 upgrade failed under `--wait`, and you rolled back to revision 2.
- [ ] You've explained why APP VERSION didn't change in the history.

## If it doesn't work

- **`helm install` says the release name is in use.** A release with that name exists in that namespace. Use `helm list -A` to find it, or pick another name.
- **The failed upgrade still left broken pods.** That's expected until you roll back; `--wait` only reports the failure.

## About this kit

Install Helm from helm.sh. The chart in `hello-chart/` packages the lab app: Deployment (with probes and resources), Service, ConfigMap and an optional autoscaler.

```bash
helm lint ./hello-chart -f hello-chart/values-prod.yaml
helm template hello-prod ./hello-chart -f hello-chart/values-prod.yaml
helm install hello-dev  ./hello-chart -n dev  --create-namespace -f hello-chart/values-dev.yaml  --wait
helm install hello-prod ./hello-chart -n prod --create-namespace -f hello-chart/values-prod.yaml --wait
helm list -A
```

The image defaults to `localhost:5000/hello` (from the images and registry labs); change `image.repository` in `values.yaml` if yours is elsewhere.
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

# P6-V2 · Metrics with Prometheus

Stage 6 · Observability · Lesson 60 of 99

*Install Prometheus with Helm, point it at an app, and write the three queries you'll use most: request rate, error rate, and p95 latency. Plus why a new rate looks wrong, and why the average hides your slowest users.*

**Video:** this lesson's video is linked from chapter P6-V2 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Install Prometheus with Helm, and write queries for request rate, error rate, and p95 latency.

## Before you start

The shop from P6-V1, and Helm. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`lab-images/Dockerfile.node-exporter`](lab-images/Dockerfile.node-exporter)
- [`lab-images/Dockerfile.prometheus`](lab-images/Dockerfile.prometheus)
- [`ns.yaml`](ns.yaml)
- [`prometheus-values.yaml`](prometheus-values.yaml)
- [`queries.promql`](queries.promql)

## Steps

1. Install Prometheus with the folder's values:
```
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
kubectl apply -f ns.yaml
helm install prometheus prometheus-community/prometheus --version 31.0.0 -n monitoring -f prometheus-values.yaml
```
2. Add the scrape annotations to the shop and payments pods, and check every target is up: `kubectl -n monitoring port-forward svc/prometheus-server 9090:80`, then open the **Targets** page.
3. Send at least five minutes of traffic with the P6-V1 load script.
4. Write the three queries above, run them, and record the results per route.
5. Compare p95 with the average for checkout, and decide which one goes on the dashboard.

## You're done when

- [ ] Every target is up, including all shop and payments pods.
- [ ] You've recorded request rate, error rate, and p95 per route.
- [ ] You've explained why the average isn't enough.

## If it doesn't work

- **The rate looks far too low.** The window isn't full yet. Wait at least as long as the window after pods restart.
- **node exporter fails with a mount error.** Your root mount isn't shared, which happens in some sandboxes. Machines booted with systemd don't have this problem.

## About this kit

Builds on the shop from the previous lesson (its pods need the `prometheus.io/scrape: "true"` and `prometheus.io/port: "8080"` annotations).

| File | What it is |
|---|---|
| `ns.yaml` | the `monitoring` namespace (with a `team` label, for the namespace policy) |
| `prometheus-values.yaml` | values for the prometheus-community `prometheus` chart: one server, node exporter, nothing else yet |
| `queries.promql` | request rate, error rate, p95 and average latency |
| `lab-images/` | only for labs without registry access: Dockerfiles that rebuild the images from the release binaries |

```bash
kubectl apply -f ns.yaml
helm install prometheus prometheus-community/prometheus --version 31.0.0 -n monitoring -f prometheus-values.yaml
kubectl -n monitoring exec deploy/prometheus-server -- promtool query instant http://localhost:9090 'up'
```

If node exporter fails with `path "/" is mounted on "/" but it is not a shared or slave mount`, your lab machine's root mount is private: run `sudo mount --make-rshared /` (systemd machines already have this).
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

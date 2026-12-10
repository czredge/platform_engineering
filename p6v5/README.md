# P6-V5 · Dashboards That Answer Questions

Stage 6 · Observability · Lesson 63 of 99

*A dashboard with every metric on it answers nothing. Rebuild one around a single question, for a single audience, with a top row that says whether the service is healthy, then RED and USE rows that say why, all defined as code.*

**Video:** this lesson's video is linked from chapter P6-V5 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Build a service dashboard someone new can use to answer "is it healthy?" in ten seconds.

## Before you start

Prometheus from P6-V2, and the dashboard tool from the lesson folder. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`dashboards/00-project.yaml`](dashboards/00-project.yaml)
- [`dashboards/first-draft.yaml`](dashboards/first-draft.yaml)
- [`dashboards/shop-health.yaml`](dashboards/shop-health.yaml)
- [`lab-images/Dockerfile.perses`](lab-images/Dockerfile.perses)
- [`perses.yaml`](perses.yaml)
- [`shot.js`](shot.js)

## Steps

1. Apply the first draft, look at it for ten seconds, and write down why you can't answer the question.
2. Write down your audience and its one question.
3. Build the top row: requests per second, error share, and checkout p95, each with thresholds and a description of normal, plus a note on where to look next.
4. Add a RED row by route, and a USE row with CPU and memory against limits.
5. Apply it from Git, and check that every panel shows data. Fix any that don't.
6. Show it to someone new for ten seconds, and ask: is it healthy?

## You're done when

- [ ] Your dashboard is a file in Git, applied from there.
- [ ] Every panel shows data, and the top row has thresholds.
- [ ] Someone new answered "is it healthy?" in ten seconds.

## If it doesn't work

- **A panel shows "no data".** Run its query on its own. A metric from a component that isn't installed returns nothing, not an error.
- **The ten-second test fails.** Move the answer to the top row, and remove panels that don't help answer it.

## About this kit

Builds on Prometheus and the shop. Dashboards are YAML files in Git, applied with `percli` to Perses (an open source dashboard tool that reads Prometheus, Loki and Tempo). The same layout works in any dashboard tool.

| File | What it is |
|---|---|
| `perses.yaml` | Perses with a volume and an HTTPRoute (`dashboards.lab.example`) |
| `dashboards/00-project.yaml` | the `shop` project and the Prometheus data source |
| `dashboards/first-draft.yaml` | the "every metric I could find" dashboard, for comparison |
| `dashboards/shop-health.yaml` | the on-call dashboard: a top row that answers "is it healthy?", then RED, then USE |
| `shot.js` | takes a screenshot of a dashboard with Playwright (handy for reviews) |
| `lab-images/` | only for labs without registry access |

```bash
kubectl apply -f perses.yaml
percli login https://dashboards.lab.example
percli apply -f dashboards/00-project.yaml
percli apply -f dashboards/shop-health.yaml
```

Panels that use `kube_pod_container_resource_limits` need kube-state-metrics; this lab uses cAdvisor's `container_spec_memory_limit_bytes` instead.
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

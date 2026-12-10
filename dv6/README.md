# D-V6 · Running Pipelines in Production

Module 2 · Data Engineering Essentials · Lesson 88 of 99

*Put the orders pipeline on a schedule in Kubernetes: no overlapping runs, retries, a history of every run, backfills, and alerts measured from the data itself. On its first run the storage is down and all three tries fail; later, a stopped schedule pages nobody, until the data gets old.*

**Video:** this lesson's video is linked from chapter D-V6 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Run the pipeline as a CronJob with retries and a run history, backfill a week, and alert when the data gets stale.

## Before you start

Skim P7-V7 (the CronJob pattern) and P6-V6 (alerts and runbooks). The scripts from D-V3 to D-V5. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`image/Dockerfile`](image/Dockerfile)
- [`image/exporter.py`](image/exporter.py)
- [`image/run.py`](image/run.py)
- [`k8s/backfill.yaml`](k8s/backfill.yaml)
- [`k8s/data-alerts-values.yaml`](k8s/data-alerts-values.yaml)
- [`k8s/exporter.yaml`](k8s/exporter.yaml)
- [`k8s/namespace.yaml`](k8s/namespace.yaml)
- [`k8s/orders-pipeline.yaml`](k8s/orders-pipeline.yaml)
- [`orders-pipeline.md`](orders-pipeline.md)

## Steps

1. Build the image, pin it by digest, and deploy the CronJob. Your admission policies may require a `team` label on the new namespace.
2. Run it once by hand: `kubectl -n data create job --from=cronjob/orders-pipeline first-run`
3. Stop the object storage, run it again, and watch the retries; then restore it.
4. Backfill a week with the backfill Job, and read the run history in `analytics.pipeline_runs`.
5. Deploy the exporter and the alerts, and reload Prometheus if your lab has no reload sidecar.
6. Suspend the schedule, wait for the freshness alert, and follow the runbook to catch up.

## You're done when

- [ ] The pipeline runs every 15 minutes, with no overlaps, and records every run.
- [ ] A week's backfill finished without doubling anything.
- [ ] A stopped schedule raised the freshness alert, and you caught up from the runbook.

## If it doesn't work

- **All retries fail on the same line.** It's an outage, not a blip. Fix the dependency, then rerun.
- **The namespace or image is refused.** Your admission policies from Stage 5 need a `team` label and an image pinned by digest.

## About this kit

Runs the orders pipeline from the earlier lessons (`land.py`, `checks.py`, `pipeline.py`) as a Kubernetes CronJob, with retries, backfills, run history, and alerts measured from the data.

```bash
# image: the three scripts, the contract, run.py and exporter.py, on a Python base with DuckDB, PyArrow, PyYAML and psycopg
docker build -t <registry>/orders-pipeline:1.0 image/ && docker push <registry>/orders-pipeline:1.0
# put the pushed digest in k8s/orders-pipeline.yaml, k8s/exporter.yaml and k8s/backfill.yaml

kubectl apply -f k8s/namespace.yaml
kubectl -n data create secret generic pipeline-env \
  --from-literal=SOURCE_DSN=... --from-literal=TARGET_DSN=... \
  --from-literal=S3_KEY=... --from-literal=S3_SECRET=... --from-literal=S3_ENDPOINT=...
kubectl apply -f k8s/orders-pipeline.yaml -f k8s/exporter.yaml
kubectl -n data create job first-run --from=cronjob/orders-pipeline     # run now, without waiting for the schedule
kubectl apply -f k8s/backfill.yaml                                       # rerun past days
helm upgrade prometheus <chart> -n monitoring -f <your values> -f k8s/data-alerts-values.yaml
```

| File | What it is |
|---|---|
| `image/run.py` | one run: land, check, transform; records each run in `analytics.pipeline_runs` |
| `image/exporter.py` | exposes data age, last success and last failure for Prometheus |
| `image/Dockerfile` | the image (adds the scripts and packages to a Python base) |
| `k8s/orders-pipeline.yaml` | the CronJob: every 15 minutes, UTC, no overlapping runs, 2 retries, 15-minute limit |
| `k8s/backfill.yaml` | a one-off Job for past days |
| `k8s/exporter.yaml` | the exporter Deployment, scraped by Prometheus |
| `k8s/data-alerts-values.yaml` | OrdersDataStale, OrdersPipelineFailing, OrdersPipelineExporterDown |
| `orders-pipeline.md` | the runbook the alerts link to |
| `WORKSHEET.md` | the task |

The lab cluster's admission policies need a `team` label on the namespace and images by digest; yours may differ.

These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

# Orders pipeline: data stale or run failing

**Owner:** data team (#data). **Source owner:** shop team (#shop).
**What it does:** every 15 minutes, `data/orders-pipeline` lands today's orders in `s3://lake/raw/orders/`, checks them against the contract, and updates `analytics.daily_sales`.

## Look

```bash
kubectl -n data get cronjob,jobs                  # suspended? last schedule? failed jobs?
kubectl -n data logs job/<latest-job>             # which step failed: land, checks or pipeline
kubectl -n shop exec postgres-0 -- psql -U postgres -d analytics -c "SELECT * FROM pipeline_runs ORDER BY id DESC LIMIT 5"
```

## Common causes

| Symptom | Likely cause | Fix |
|---|---|---|
| no new jobs | CronJob suspended, or schedule missed | `kubectl -n data patch cronjob orders-pipeline -p '{"spec":{"suspend":false}}'` |
| `land.py` fails: S3 could not connect | object storage down | restore it, then run once by hand (below) |
| `checks.py` FAIL schema | the source changed a column | talk to #shop; update the contract or the landing script |
| `pipeline.py` fails | analytics database unreachable | check `postgres-0` in `shop` |

## Catch up

Every step is idempotent, so rerunning is safe:

```bash
kubectl -n data create job catch-up-$(date -u +%H%M) --from=cronjob/orders-pipeline   # today
# past days: edit k8s/backfill.yaml (name and days), then kubectl apply -f k8s/backfill.yaml
```

Tell the report's readers the data was late, and from when to when.

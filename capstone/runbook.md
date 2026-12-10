# Runbook: reviews

**Owner:** shop team (`catalog-info.yaml`). **Namespace:** `reviews`. **SLO:** 99.5% of requests succeed (30 days). **Data:** database `reviews` on the shop's Postgres, in the hourly backup.

## ReviewsErrorBudgetFastBurn (page)
1. Is it up? `kubectl -n reviews get pods` and `curl https://reviews.lab.example/ready` (503 = the database isn't answering).
2. What changed? `kubectl -n reviews rollout history deploy/reviews`; roll back with `kubectl -n reviews rollout undo deploy/reviews`, then revert the commit in this repository.
3. Logs: `{k8s_namespace_name="reviews"}` in Loki; look for `Traceback`.

| log says | likely cause | fix |
|---|---|---|
| `TypeError: Object of type bytes` | text read without `client_encoding="utf8"` (the database is SQL_ASCII) | keep the encoding in `db()`; roll back if a change removed it |
| `connection failed` / `/ready` 503 | the shop's Postgres is down or restarting | check `postgres-0` in `shop`; requests fail fast (connect_timeout=2) and recover by themselves |
| `password authentication failed` | the `reviews-db` Secret doesn't match the role | recreate both with `capstone/db-setup.sh` (platform team) |

## Restore
Data is in the hourly restic backup (`p7v5/`). Drill: restore the latest `reviews` snapshot into a scratch database and compare counts (`capstone/restore-drill.sh`).

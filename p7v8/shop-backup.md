# Runbook: ShopBackupFailed

**What it means:** the hourly shop backup (CronJob `shop-backup` in `shop`) failed. Nothing is down yet, but the RPO (1 hour) is at risk with every missed hour.
**Ticket, not a page:** fix it in working hours, unless two backups in a row have failed.

1. What failed: `kubectl -n shop logs job/$(kubectl -n shop get jobs --sort-by=.status.startTime -o name | tail -1 | cut -d/ -f2)`
2. Common causes:

| log says | likely cause | fix |
|---|---|---|
| `Access Denied` / `Is there a repository` | wrong bucket or key in the `shop-backup-restic` Secret | recreate it from `p7v5/dr.env` |
| `pg_dump: error: connection` | database down or restarting | check `postgres-0`; rerun when it's back |
| `HTTP 500` / `internal error` | object storage below its free-space limit | free disk on the object store host, restart it |
| `DeadlineExceeded` | backup took over 15 minutes | look at database size and storage speed |

3. Run it again now: `kubectl -n shop create job backup-manual-$(date -u +%H%M) --from=cronjob/shop-backup`
4. Check: `restic snapshots --tag shop --latest 1` (with `p7v5/dr.env`) shows a snapshot from the last few minutes.

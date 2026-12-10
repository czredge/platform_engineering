# Handover: reviews

**From:** platform team · **To:** shop team (owner) · **Live since:** 2026-11-30

| you need to | how |
|---|---|
| ship a change | pull request here; `ci/gate.sh` must pass; Argo CD deploys `main`; then `capstone/smoke.sh` in the lab repository |
| roll back | revert the commit (or `kubectl -n reviews rollout undo deploy/reviews`, then revert) |
| know it's healthy | the SLO: 99.5% of requests succeed; `ReviewsErrorBudgetFastBurn` pages the shop team |
| fix it at 3 a.m. | `runbook.md` |
| get data back | hourly backup with the shop's databases; drill with `capstone/restore-drill.sh reviews` in the lab repository |
| know what it costs | the shop team's line in `p8v4/cost.py` |

## Known risks (accepted, with owners)
- **One node:** a node loss is a full outage (platform lead, second node by 2027-01-15).
- **Shared Postgres:** reviews shares the shop's database server; a heavy query in one slows the other (shop team, review at 10,000 reviews a day).
- **Backup alerts:** a failed backup opens a ticket, but nothing alerts if the job never runs; add a freshness alert (platform team, 2026-12-15).

## Tested before launch
- game day: a reviews pod deleted (0 failures), the database pod deleted (2 fast failures each way, slowest 2.0 s)
- restore drill: 3 s, rows match the snapshot

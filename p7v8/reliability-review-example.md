# Reliability review: shop

**Reviewed:** 2026-11-29 · **Service owner:** shop team · **Platform:** platform team · **Next review:** in 3 months
**Evidence:** `./verify-stage7.sh` against the live system, plus the documents linked below.

## Scorecard
| area | state | evidence |
|---|---|---|
| SLOs and error budget | good | 99.5% checkout SLO, burn-rate alerts tested; within budget |
| capacity | gap | limit 60 req/s known (capacity.md), but nothing alerts before it |
| incidents | good | written process; mock incident ran page to resolution in 20 min |
| postmortems | good | blameless; 3 actions, each owned and dated |
| backup and restore | good | hourly CronJob, alerts on failure; restore drill: RTO 1.5 of 30 min |
| failure testing | good | game day found a 10 s hang, fixed and re-tested |
| alerts | gap | 2 alerts without a runbook |
| redundancy | risk | one node: two replicas of everything, on one machine |

## Findings
| # | finding | decision | owner | due |
|---|---|---|---|---|
| 1 | an alert fires before the tested capacity limit | fix now: ShopNearCapacity at 45 req/s for 15 min | platform team | today |
| 2 | every alert links to a runbook that opens | fix now: write the two runbooks | platform team | today |
| 3 | shop pods are spread over two or more nodes | accepted risk until a second node: a node loss is a full outage | platform lead | 2027-01-15 |

**Top risk:** #3. Until it's fixed, don't promise more availability than one machine can give.

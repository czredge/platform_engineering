# P6-V7 · Stage 6 Project: Observe Everything

Stage 6 · Observability · Lesson 65 of 99

*Put the whole stage together, prove it with an acceptance script, then hunt a planted performance problem from the page to the root cause. The first fix helped. The trace showed it wasn't enough.*

**Video:** this lesson's video is linked from chapter P6-V7 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Make the platform fully observable, and find a planted performance problem.

## Before you start

Your labs from P6-V1 to P6-V6, and a teammate to plant the problem. Time: about 10 to 14 hours.

## Files

This folder holds:

- [`root-cause-example.md`](root-cause-example.md)
- [`shop-health.yaml`](shop-health.yaml)
- [`shop-rules.test.yaml`](shop-rules.test.yaml)
- [`shop-rules.yaml`](shop-rules.yaml)
- [`stage6-project-brief.md`](stage6-project-brief.md)
- [`verify-stage6.sh`](verify-stage6.sh)

## Steps

1. Build the five requirements, with dashboards, rules, and runbooks in Git.
2. Run the acceptance script until it passes, then make each check fail at least once, on purpose.
3. Ask a teammate to plant a problem without telling you what it is.
4. When the page comes, follow the runbook: dashboard, then logs, then a slow trace, then the database.
5. Fix it, then check whether the fix really worked, in p95 and in new traces. Keep going until it has.
6. Write it up, with the latency chart, the trace, the query, and actions with owners.

## You're done when

- [ ] The acceptance script passes, and every check has failed once.
- [ ] You found the planted problem from telemetry alone.
- [ ] Your write-up shows the metric, the trace, the query, and actions with owners.

## If it doesn't work

- **Error panels show "no data" when there are no errors.** The query returns nothing instead of zero. Add `or vector(0)`.
- **The fix resolved the page but traces still look slow.** The alert threshold isn't the goal. Check the query plan with the exact types the app sends.

## About this kit

Builds on every lesson in this stage: Prometheus with Alertmanager, Loki and the log collector, Tempo and the trace collector, Perses, and the shop.

| File | What it is |
|---|---|
| `stage6-project-brief.md` | the brief, deliverables and how it's judged |
| `verify-stage6.sh` | eight acceptance checks: scraping, logs, traces, dashboard data, alert tests, runbook links, quiet when healthy, routing |
| `shop-health.yaml` | the on-call dashboard, with error panels that show 0 instead of "no data" |
| `shop-rules.yaml`, `shop-rules.test.yaml` | the two symptom alerts and their tests |
| `root-cause-example.md` | an example root-cause write-up for the planted problem in the video |

```bash
./verify-stage6.sh
```

Ask a teammate to plant the problem, so you don't know what it is. These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

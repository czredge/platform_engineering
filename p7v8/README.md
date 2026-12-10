# P7-V8 · Stage 7 Project: Reliability Review

Stage 7 · Reliability Engineering · Lesson 73 of 99

*Review a service across eight reliability areas, with checks against the live system, not documents alone. Three checks fail. Fix two the same day, accept the third as a written risk with an owner and a date, and run the checks again.*

**Video:** this lesson's video is linked from chapter P7-V8 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Run a reliability review of the shop, and decide every finding.

## Before you start

Everything from P7-V1 to P7-V7 in place. The scoring rubric is in P1-V12. Time: about 8 to 12 hours.

## Files

This folder holds:

- [`drills.md`](drills.md)
- [`reliability-review-example.md`](reliability-review-example.md)
- [`shop-backup.md`](shop-backup.md)
- [`shop-capacity.md`](shop-capacity.md)
- [`stage7-project-brief.md`](stage7-project-brief.md)
- [`verify-stage7.sh`](verify-stage7.sh)

You create these as you work through the steps: `reliability-review.md`.

## Steps

1. Write a check for each of the eight areas, against the live system, or adapt the folder's script.
2. Run them, and list what fails: `./verify-stage7.sh`
3. Score each area in `reliability-review.md` (the folder has `reliability-review-example.md`) as good, a gap, or a risk, with its evidence.
4. Decide each finding: fix now, plan it, or accept it, with an owner and a date.
5. Fix what you said you'd fix. After a Helm upgrade, wait until the new rules are in the pod before reloading Prometheus, and run any changed job once straight away.
6. Run the checks again, and give the team a one-sentence answer.

## You're done when

- [ ] Each of the eight areas has a check against the live system.
- [ ] Every finding has a decision, an owner, and a date.
- [ ] Your second run shows the fixes, and any remaining failure is tracked as an accepted risk.

## If it doesn't work

- **The new alert rule isn't loaded after the upgrade.** Mounted ConfigMaps sync periodically. Wait until the new rules are in the pod's files, then reload.
- **Alerts disappeared after a Helm upgrade.** Helm replaces lists. Upgrade with every values file.

## About this kit

```bash
./verify-stage7.sh                  # 10 checks against the live system
```

- `stage7-project-brief.md`: the brief: areas, deliverables, how it's judged.
- `verify-stage7.sh`: the acceptance checks. A failing check that's named in `reliability-review.md` prints "tracked".
- `reliability-review-example.md`: one finished review: scorecard, findings, decisions, the top risk.
- `drills.md`: the restore drill record the review relies on.
- `shop-backup.md`, `shop-capacity.md`: the two runbooks written during the review.

The capacity alert added in the video (in the Prometheus chart values):
```yaml
- alert: ShopNearCapacity      # 75% of the tested limit (p7v2/capacity.md: 60 req/s)
  expr: sum(rate(http_requests_total{namespace="shop",service="shop"}[15m])) > 45
  for: 15m
  labels: { severity: ticket, team: shop }
```
Helm replaces lists instead of merging them, so upgrade with every values file each time, and give the ConfigMap a minute or two to reach the Prometheus pod before reloading.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

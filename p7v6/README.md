# P7-V6 · Testing Failure on Purpose

Stage 7 · Reliability Engineering · Lesson 71 of 99

*Plan a small game day with roles, an abort condition, and a hypothesis for each fault. Kill a shop pod, kill the database pod, and slow a dependency under real load, measure what a customer sees, and fix the hang it finds.*

**Video:** this lesson's video is linked from chapter P7-V6 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Run a game day with three planned faults, and record what you learned.

## Before you start

The shop with background load from Stage 6. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`gameday.md`](gameday.md)
- [`probe.sh`](probe.sh)

## Steps

1. Write the plan: roles, the abort condition, the blast radius, and a hypothesis for each fault.
2. Start background load, and two probes, one browsing and one checking out: `./probe.sh browse & ./probe.sh checkout &`
3. Run each fault under load, one at a time, undoing each before the next:
```
kubectl delete pod -l app=shop --field-selector=status.phase=Running --wait=false | head -1
kubectl delete pod postgres-0
kubectl set env deploy/payments SLOW_MS=4000   # then remove it with SLOW_MS-
```
4. Measure what a customer saw for each: failures, slow answers, and the slowest request.
5. Fix one finding, such as a missing connect timeout, and run the same fault again to prove it.
6. Record the results next to the hypotheses, with a follow-up for each finding, and note what you couldn't test, and why.

## You're done when

- [ ] Your plan has roles, an abort condition, and a hypothesis per fault.
- [ ] You've measured failures and slow answers for each fault.
- [ ] You've fixed one finding and re-run its fault, and recorded what you couldn't test.

## If it doesn't work

- **A request hangs until the probe gives up.** That's a finding: a missing timeout. The real wait may be longer than the probe's limit.
- **You can't test losing a node.** Note it as a finding. On a cluster with several nodes, cordon and drain one, after checking replicas are spread across nodes.

## About this kit

Run a small game day: three planned faults under load, each with a hypothesis, then record what really happened.

```bash
./probe.sh 60 products > p.log &      # one customer request every quarter second
./probe.sh 60 checkout > c.log &
kubectl -n shop delete pod <one shop pod> --wait=false      # fault 1
kubectl -n shop delete pod postgres-0 --wait=false          # fault 2
kubectl -n shop set env deploy/payments SLOW_MS=4000        # fault 3 (undo: SLOW_MS-)
```

- `gameday.md`: roles, the abort condition, blast radius, the faults with hypotheses, and the results from the video.
- `probe.sh`: measures what a customer sees: failures, slow answers, the slowest request.

Keep background load running (`k6 run -e RATE=5 load.js`) so the faults hit real traffic. One fault at a time; undo each before the next.
The fix found in the video: `?connect_timeout=2` on the shop's `DATABASE_URL`, so requests fail fast instead of hanging while the database restarts.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

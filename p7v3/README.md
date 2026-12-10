# P7-V3 · Incident Response and On-Call

Stage 7 · Reliability Engineering · Lesson 68 of 99

*A bad change makes a quarter of checkouts fail, and the page fires. Follow a written incident process: declare a severity and roles, keep a timeline, mitigate first by rolling back, send a status update, wait before closing, and hand off cleanly.*

**Video:** this lesson's video is linked from chapter P7-V3 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Run a mock incident from alert to resolution using a written incident process.

## Before you start

Your shop with SLO alerts from P7-V1, and someone to play game master. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`example_handoff.md`](example_handoff.md)
- [`example_timeline.md`](example_timeline.md)
- [`example_update.md`](example_update.md)
- [`inc`](inc)
- [`incident-process.md`](incident-process.md)
- [`status-update.md`](status-update.md)

## Steps

1. Agree the process and the roles with your team, using the folder's `incident-process.md`.
2. Let the game master break something, without telling you what.
3. When the page comes: acknowledge, declare a severity and roles, and start the timeline with `inc "declared SEV2, IC and ops: <name>"`.
4. Follow the runbook: confirm, find where, and ask what changed: `kubectl rollout history deployment/payments`
5. Mitigate first, saying it in the timeline before you do it, and check which revision you're rolling back to.
6. Send a status update from the template, with a next-update time.
7. Wait for fifteen minutes of stability, resolve, name a postmortem owner, and write a handoff note.

## You're done when

- [ ] You declared a severity and roles, and kept a timeline from page to resolution.
- [ ] You mitigated by rolling back, before finding the root cause.
- [ ] You sent a status update with a next-update time, and wrote a handoff note.

## If it doesn't work

- **The page takes longer than in the video.** The video's one-hour window held errors from an earlier run. A fresh failure this size pages in about 12 minutes.
- **Two revisions have the same description.** The change-cause annotation was copied forward. Compare the images with `kubectl rollout history deployment/payments --revision=<n>`.

## About this kit

Run a mock incident from the page to resolution, with a written process and a timeline.

```bash
# game master (someone else, or you, before you "go on call"): a bad change to payments
kubectl -n shop set env deploy/payments FAIL_PERCENT=25
# on call: wait for the page (the checkout error-budget burn alert), then follow incident-process.md
./inc IC "Paged: CheckoutErrorBudgetFastBurn. Acknowledged. Declaring SEV2."
./inc ops "..."                         # every check and every change, before you make it
kubectl -n shop rollout history deploy/payments
kubectl -n shop rollout undo deploy/payments     # mitigate first
./inc show                              # the timeline, for the postmortem
```

- `incident-process.md`: severities, the three roles, the seven steps, healthy on-call.
- `inc`: appends a UTC timestamped line to `timeline.md`.
- `status-update.md`: the status update template.

**Mitigate first.** Rolling back the last change is almost always faster than understanding it. Root cause is for the postmortem (next lesson).

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

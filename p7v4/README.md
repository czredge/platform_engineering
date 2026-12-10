# P7-V4 · Blameless Postmortems

Stage 7 · Reliability Engineering · Lesson 69 of 99

*Turn a mock incident into a postmortem. Measure the impact from metrics and logs, rebuild the timeline, rewrite a blaming draft into contributing factors, name where you got lucky, and write three actions that have owners and dates.*

**Video:** this lesson's video is linked from chapter P7-V4 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Write a postmortem for the mock incident, with three actions that have owners and dates.

## Before you start

Your timeline and notes from P7-V3, and Prometheus and Loki from Stage 6. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`draft.md`](draft.md)
- [`example_postmortem.md`](example_postmortem.md)
- [`incident_timeline.md`](incident_timeline.md)
- [`template.md`](template.md)

## Steps

1. Pull the impact from two sources, for the window from the change to recovery:
```
sum(increase(http_requests_total{route="/checkout",status=~"5.."}[6m]))
count_over_time({service_name="shop"} | json | msg="checkout failed" [6m])
```
2. Build the timeline from your incident log, adding times you only found out later.
3. List the contributing factors: what the system and the process allowed.
4. Write what went well, what didn't, and where you got lucky.
5. Write three actions, one each to prevent, detect, and improve the process, each with one owner and a date.
6. Commit it next to the runbook, and get one person to review it.

## You're done when

- [ ] Your impact comes from two sources that agree.
- [ ] Your postmortem names contributing factors, not a person.
- [ ] Three actions each have one owner, a date, and a type, and someone has reviewed it.

## If it doesn't work

- **Prometheus gives a fraction of a request.** Counters are interpolated over the window. Round it, and cross-check with the logs.
- **Your actions sound like "be more careful".** Ask what change to the system would have stopped it or caught it sooner.

## About this kit

Turn the mock incident's timeline into a postmortem with three actions that have owners and dates.

```bash
# impact from the data, not from memory (adjust the time to the end of your incident)
kubectl -n monitoring exec deploy/prometheus-server -- promtool query instant --time=<end, UTC> http://localhost:9090 \
  'sum(increase(http_requests_total{namespace="shop",service="shop",route="/checkout",status=~"5.."}[6m]))'
# share it where people will find it
cd runbooks && git add postmortems && git commit -m "postmortem: ..." && git push
```

- `template.md`: the sections: summary, impact (numbers), timeline, contributing factors, what went well / didn't / where we got lucky, actions, sharing.
- `draft.md`: a first draft to fix: it names a person as the root cause, and its "actions" ("be more careful") can't be done or checked.
- `example_postmortem.md`: one finished version.

**Blameless** means asking what the system allowed, not who slipped. **Contributing factors**, not one root cause. **Actions** are specific, owned, dated, and change the system: prevent, detect, or improve the process.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

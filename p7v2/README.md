# P7-V2 · Capacity Planning

Stage 7 · Reliability Engineering · Lesson 67 of 99

*Ramp the lab shop's traffic until it breaks. The app's own metrics say zero errors while users get 503s, because under load the readiness probe pulls every pod out of service. Fix the cliff, retest, and write a capacity note with a limit, headroom, and owners.*

**Video:** this lesson's video is linked from chapter P7-V2 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Load test with k6 to find the breaking point, and write a capacity note with a clear limit.

## Before you start

Skim P3-V2 (the USE method) and P4-V9 (requests, limits, and k6). The shop and Prometheus from Stage 6. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`burst.js`](burst.js)
- [`capacity.md`](capacity.md)
- [`load.js`](load.js)
- [`ramp.js`](ramp.js)
- [`steps.sh`](steps.sh)

## Steps

1. Record a baseline: `./steps.sh 5` prints five minutes of rate, p95, errors, and CPU.
2. Run the stepped test with the real traffic mix, and keep `steps.sh` running alongside: `k6 run ramp.js`
3. Find the knee, and what saturates, from the minute-by-minute numbers.
4. Find out how it breaks, at the edge: run `k6 run --out json=burst.json burst.js`, count status codes, and compare with the ingress's metrics and `kubectl get events`.
5. If the readiness probe pulls pods out under load, give it a longer timeout and more chances, and rerun the burst.
6. Write the capacity note: the limit and its condition, headroom, growth, what saturates, and actions with owners.

## You're done when

- [ ] You've found the knee, and what saturates first.
- [ ] You've measured how it breaks at the edge, not just in the app's metrics.
- [ ] Your capacity note has a limit with a condition, headroom, and actions with owners.

## If it doesn't work

- **The app's metrics show no errors, but k6 does.** The failures happen before requests reach the app. Check the ingress's metrics and the Kubernetes events.
- **The load generator competes for CPU.** It's running on the same machine. On a real platform, run it elsewhere; in the lab, note it as a limit of the test.

## About this kit

Find where the shop breaks, how it breaks, and write a capacity note with a clear limit.

```bash
export SSL_CERT_FILE=~/pki/ca.crt          # the lab's own CA
./steps.sh 5                                # per-minute rate, p95, errors and CPU from Prometheus
k6 run -q ramp.js                           # stepped arrival rate: 20, 40, ... 120 req/s; stops when more than 5% fail
./steps.sh 9                                # where the latency bent
k6 run -q -e RATE=90 burst.js --out json=burst.json
jq -r 'select(.type=="Point" and .metric=="http_reqs") | "\(.data.tags.status) \(.data.tags.error_code // "-")"' burst.json | sort | uniq -c
```

**What the video found**
- p95 stayed under 100 ms up to about 30 req/s, 246 ms at 63, 450 ms at 82: the knee.
- The app's own error rate stayed at 0% while k6 saw 5% failures. At 90 req/s, 99.9% were **503** from the ingress: under CPU saturation the readiness probe (1 s timeout) failed, both pods were taken out of the Service, and there was nothing to send traffic to. Measure at the edge, not only in the app.
- Relaxing the probe (3 s, failureThreshold 5) turned the cliff into a slope: 0% errors, but p95 3.8 s and only 46 req/s served. The limit stays 60.

**The note** (`capacity.md`): what was tested and how; a table of rate, p95, errors; the limit with its condition (60 req/s at p95 < 300 ms); headroom against today's normal; what saturates; actions with owners; when to retest.

Headroom and growth: at 12x headroom, traffic growing 10% a month reaches the limit in about 26 months (ln 12 ÷ ln 1.1). Use your own growth rate from your metrics.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

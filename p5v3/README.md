# P5-V3 · Deployment Strategies

Stage 5 · Delivery: CI/CD and GitOps · Lesson 53 of 99

*Not every release should reach every user at once. Compare rolling, blue-green, and canary releases, run a real 90/10 canary with Gateway API weights, measure it, then promote or abort in seconds.*

**Video:** this lesson's video is linked from chapter P5-V3 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Run a canary that sends 10 percent of traffic to a new version, then promote or abort.

## Before you start

Your Gateway from P4-V6, and two image versions from P5-V2. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`canary-route.yaml`](canary-route.yaml)
- [`hello-canary.yaml`](hello-canary.yaml)
- [`hello-live.yaml`](hello-live.yaml)
- [`hello-stable.yaml`](hello-stable.yaml)

## Steps

1. Deploy the stable and canary versions side by side, and apply the 90/10 route: `kubectl apply -f hello-stable.yaml -f hello-canary.yaml -f canary-route.yaml`
2. Prove the split with 200 requests through the gateway:
```
for i in $(seq 200); do
  curl -s --cacert ca.crt --resolve hello.lab.example:443:<node IP> https://hello.lab.example/version; echo
done | sort | uniq -c
```
3. Compare requests and errors for each track from their logs, as the README shows. Check that your count matches the number of requests you sent.
4. Promote: set the weights to 0 and 100, apply, and time how long until 50 of 50 requests reach the canary.
5. Abort: set them back to 100 and 0, and time it again.
6. Optional: try blue-green by switching the `hello-live` Service's selector, and check its endpoints before you switch.

## You're done when

- [ ] Your 200 requests split close to 90/10.
- [ ] You've compared requests and errors for stable and canary.
- [ ] You've promoted and aborted, with the time each took.

## If it doesn't work

- **Your count finds zero requests.** Check the pattern against one real log line. Measure your measurement too.
- **The split is far from 90/10.** Send more requests; small samples vary. Check both backends are ready.

## About this kit

Builds on the Gateway API lab (`lab-gateway`, the `lab-tls` secret) and uses two hello versions from the earlier labs.

| File | What it is |
|---|---|
| `hello-stable.yaml`, `hello-canary.yaml` | two Deployments + Services, labeled `track: stable` and `track: canary` |
| `canary-route.yaml` | an HTTPRoute sending 90% to stable and 10% to canary |
| `hello-live.yaml` | a Service for the blue-green switch |
| `WORKSHEET.md` | the task, step by step |

```bash
kubectl apply -f hello-stable.yaml -f hello-canary.yaml -f canary-route.yaml
for i in $(seq 1 200); do curl -s --resolve hello.lab.example:443:<node-ip> --cacert ca.crt https://hello.lab.example/ | grep -o "version [^ ]*"; done | sort | uniq -c
```
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

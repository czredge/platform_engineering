# P8-V4 · Cost Visibility and FinOps Basics

Stage 8 · Internal Platforms and AI Workloads · Lesson 93 of 99

*Build a cost-per-team view from requests, real usage, and the node's price. Find the biggest unowned spend, prove nobody uses it, scale it to zero safely, label every namespace with an owner, and learn why the bill didn't move.*

**Video:** this lesson's video is linked from chapter P8-V4 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Produce a cost-per-team view, and act on one piece of waste.

## Before you start

Skim P7-V2 (capacity) and P4-V9 (requests and limits). Prometheus from Stage 6. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`cost.py`](cost.py)

## Steps

1. Run the cost view with your node's real monthly price: `python cost.py --node-price <your price>`
2. Who costs most, how much is idle, and how much has no owner?
3. Pick the biggest unowned item, and get evidence that nobody uses it.
4. Scale it to zero with a note and a delete date.
5. Give every namespace an owner label, and run the view again.
6. Explain why the bill hasn't changed yet.

## You're done when

- [ ] Your cost view shows cost per team, idle, and unowned.
- [ ] One unused item is scaled to zero, with evidence, a note, and a delete date.
- [ ] Every namespace has an owner, and you can explain why the bill hasn't moved.

## About this kit

See what each team's namespaces cost, find waste with evidence, and act on it safely.

```bash
./cost.py 70                 # your node's monthly price; 70 is an example
# who owns the biggest "(no owner)" spend, and is anyone using it?
kubectl -n default get deploy,sts --show-labels
kubectl -n monitoring exec deploy/prometheus-server -- promtool query instant http://localhost:9090 \
  'round(sum by (service) (increase(traefik_service_requests_total[24h])))'
# reversible first: scale to zero with a note, delete later if nobody claims it
kubectl -n default annotate deploy/api finops/scaled-to-zero='<date>: no owner, no traffic; delete after <date> unless claimed'
kubectl -n default scale deploy/api --replicas=0
kubectl label ns <namespace> team=<team>
```

`cost.py` charges each namespace for max(requested, used) CPU and memory over the last 30 minutes, splits the node's price half by CPU and half by memory, and shows what's left as idle.
It's showback (who uses what), not a bill. Tools such as OpenCost do the same allocation continuously, with real prices.

Freeing requests doesn't lower the bill until the node itself shrinks: fewer or smaller nodes.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

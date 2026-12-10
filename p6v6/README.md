# P6-V6 · Alerts People Trust

Stage 6 · Observability · Lesson 64 of 99

*Five alerts sent sixteen pages in ten minutes while customers were fine. Replace them with two symptom-based alerts, fix a metric that was lying, test the rules, link each one to a runbook, and break the app to see a real page.*

**Video:** this lesson's video is linked from chapter P6-V6 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Replace five noisy alerts with two symptom-based alerts, each linked to a runbook.

## Before you start

Prometheus from P6-V2, with Alertmanager turned on, and `promtool`. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`alert-sink.yaml`](alert-sink.yaml)
- [`alertmanager-values.yaml`](alertmanager-values.yaml)
- [`alerts-noisy.yaml`](alerts-noisy.yaml)
- [`alerts-symptoms.yaml`](alerts-symptoms.yaml)
- [`alerts/shop-rules.test.yaml`](alerts/shop-rules.test.yaml)
- [`alerts/shop-rules.yaml`](alerts/shop-rules.yaml)
- [`runbooks/checkout-errors.md`](runbooks/checkout-errors.md)
- [`runbooks/checkout-slow.md`](runbooks/checkout-slow.md)
- [`shop.py`](shop.py)

## Steps

1. Load the noisy rules, and count how many pages they send in ten minutes of normal traffic.
2. Deploy the shop version that answers declines with 402, and check checkouts by status in Prometheus.
3. Replace the rules with the two symptom alerts, each with a summary, a runbook link, and a dashboard link.
4. Test them, including the case that must not fire: `promtool test rules alerts/shop-rules.test.yaml`
5. Apply the Alertmanager route, and confirm the old alerts resolve.
6. Break the app: `kubectl scale deploy/payments --replicas=0`. Time how long until the page, follow the runbook, fix it, and time the resolve.

## You're done when

- [ ] You've counted the old alerts' pages on a normal day.
- [ ] Your two alerts pass `promtool test rules`, including a case that must not fire.
- [ ] A real failure paged once, with the runbook link, and you've recorded both times.

## If it doesn't work

- **Prometheus loaded 0 rules.** The ConfigMap can take a minute to reach the pod. Without a config reloader, reload Prometheus again after the file appears.
- **Your test expects the page too early.** A rate over a window has to climb past the threshold before the `for` starts. Work out both delays.

## About this kit

Builds on Prometheus (installed with Helm) and the shop.

| File | What it is |
|---|---|
| `alerts-noisy.yaml` | the five alerts we started with: CPU, memory, any 5xx, any declined card, any restart |
| `alerts/shop-rules.yaml` | the two symptom alerts that replace them: checkout errors over 2%, checkout p95 over 250 ms |
| `alerts/shop-rules.test.yaml` | unit tests for the rules (`promtool test rules`) |
| `alerts-symptoms.yaml` | the same two rules as Helm values |
| `alertmanager-values.yaml` | Alertmanager: `severity=page` goes to on call, everything else to a ticket queue |
| `alert-sink.yaml` | a stand-in for a pager: logs every notification it receives |
| `runbooks/` | one runbook per alert; each alert links to its runbook |
| `shop.py` | the shop now answers a declined card with 402, not 502 |

```bash
promtool check rules alerts/shop-rules.yaml && promtool test rules alerts/shop-rules.test.yaml
helm upgrade prometheus prometheus-community/prometheus --version 31.0.0 -n monitoring \
  -f prometheus-values.yaml -f alertmanager-values.yaml -f alerts-symptoms.yaml
kubectl -n monitoring exec deploy/prometheus-server -- wget -qO- --post-data= http://localhost:9090/-/reload
kubectl -n monitoring exec prometheus-alertmanager-0 -- amtool alert query --alertmanager.url=http://localhost:9093
```

ConfigMap changes reach the pod after up to a minute; reload Prometheus after that (or keep the chart's config reloader on).
Change the runbook links to wherever your runbooks live. These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

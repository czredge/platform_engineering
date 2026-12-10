# P7-V1 · SLIs, SLOs and Error Budgets

Stage 7 · Reliability Engineering · Lesson 66 of 99

*Write an SLO for checkouts, turn it into an error budget, and build burn-rate alerts that page for fast burns and file tickets for slow ones. Then fail 30 percent of checkouts, and watch what pages, and what pages twice.*

**Video:** this lesson's video is linked from chapter P7-V1 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Define an SLO for the lab app, and build a burn-rate alert from Prometheus data.

## Before you start

Prometheus with Alertmanager and the shop from Stage 6. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`checkout-slo.md`](checkout-slo.md)
- [`checkout-slo.test.yaml`](checkout-slo.test.yaml)
- [`checkout-slo.yaml`](checkout-slo.yaml)
- [`slo-values.yaml`](slo-values.yaml)

## Steps

1. Write the SLI and the objective down, with an owner and what happens when it's missed, in the folder's `checkout-slo.md`.
2. Add the recording rules for the error ratio over 5 minutes, 30 minutes, 1 hour, and 6 hours.
3. Add the two burn-rate alerts: fast burn (14.4 times, over 1 hour and 5 minutes) as a page, and slow burn (6 times, over 6 hours and 30 minutes) as a ticket.
4. Test them, with a case that must not page: `promtool test rules checkout-slo.test.yaml`
5. Burn the budget on purpose, as the README shows, and time the page.
6. Retire the P6-V6 alert the fast-burn alert replaces, and work out how much budget is left.

## You're done when

- [ ] Your SLO is written down, with an owner and a rule for when it's missed.
- [ ] Your burn-rate alerts pass their tests, including a case that must not page.
- [ ] A real burn paged once, and the alert it replaces is retired.

## If it doesn't work

- **The unit test fails now and then.** The summary probably prints `{{ $value }}`, which differs between runs. Describe what's happening in words instead.
- **The live page takes longer than the test.** The one-hour window includes the clean time before the failures started. That's expected.

## About this kit

Builds on Prometheus and the shop. Payments can fail on purpose: set `FAIL_PERCENT` on the payments Deployment.

| File | What it is |
|---|---|
| `checkout-slo.md` | the SLO written down: SLI, objective, budget, alerts, and what happens when the budget is spent |
| `checkout-slo.yaml` | recording rules for the error ratio over 5m, 30m, 1h and 6h, and the fast- and slow-burn alerts |
| `checkout-slo.test.yaml` | unit test: 1% failures never page; 30% failures page about 12 minutes after they start |
| `slo-values.yaml` | the same rules (plus the symptom alerts) as Helm values for the prometheus chart |

```bash
promtool test rules checkout-slo.test.yaml
helm upgrade prometheus prometheus-community/prometheus -n monitoring -f prometheus-values.yaml -f alertmanager-values.yaml -f slo-values.yaml
kubectl -n shop set env deployment/payments FAIL_PERCENT=30     # practice only; set back to 0 afterwards
```

These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

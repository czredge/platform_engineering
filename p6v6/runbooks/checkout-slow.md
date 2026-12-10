# Runbook: CheckoutSlow

**What it means:** for 10 minutes, the slowest 5% of checkouts took longer than 250 ms.

**Dashboard:** https://dashboards.lab.example/projects/shop/dashboards/shop-health

## 1. Confirm
- Dashboard: p95 by route. Only `/checkout`, or everything? Did traffic jump at the same time?

## 2. Find the slow step
- Tempo: `{ name="POST /checkout" && duration > 250ms }`, open two or three traces.
- Payments span long: check payments' CPU and its own latency.
- `INSERT` or `SELECT` long: check the database (CPU, disk, locks).
- A gap with no span: something not instrumented; note it.

## 3. Fix or mitigate
- One slow pod: delete it and let the Deployment replace it.
- Everything slow under higher traffic: scale out (`kubectl -n shop scale deploy/shop --replicas=4`), then plan capacity.

## 4. After
- Write down which step was slow and why, with a trace ID.

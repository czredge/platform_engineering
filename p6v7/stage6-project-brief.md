# Project brief: observe everything

**Scenario (fictional):** the shop runs on your platform. The team wants to know, without asking you, whether it's healthy, and to be woken only when customers are affected.
Then a teammate will change something that makes the shop slow, without telling you what. Find it from telemetry alone.

## Requirements
1. **Metrics** from every shop and payments pod, scraped by Prometheus.
2. **Logs** from every pod and the ingress in one place, with a request ID on every line.
3. **Traces** across shop, payments and the database, kept by tail sampling (errors and slow traces always).
4. **A dashboard** for on call that passes the ten-second test, kept in Git.
5. **Alerts** on symptoms only, unit-tested, each linked to a runbook; pages to on call, the rest to tickets.

## Deliverables
- dashboards, alert rules and their tests, runbooks, all in Git
- `verify-stage6.sh` output with every check passing
- a root-cause write-up of the planted problem: what you saw, in what order, the cause, the fix, and the evidence

## How it's judged
- the problem is found from telemetry alone: the write-up points to the metric, the trace and the query
- the alert fires for the real symptom, and stays quiet otherwise
- every check in the acceptance script has been seen failing at least once

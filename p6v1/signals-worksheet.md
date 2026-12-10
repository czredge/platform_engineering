# Golden signals map: the shop

Fill in one row per signal. For each, name the metric (with its labels), the log field, and the trace detail you'd use.

| Signal | Question it answers | Metric | Log | Trace |
|---|---|---|---|---|
| Latency | How long do requests take, for the slowest users? | `http_request_duration_seconds` (histogram) → p95 | `duration_ms` per request | which span took the time |
| Traffic | How much are we being asked to do? | `rate(http_requests_total[5m])` by route | | |
| Errors | How many requests fail, and why? | `http_requests_total{status=~"5.."}` | `level=error`, `order_id` | the span with an error |
| Saturation | How full is the service? | CPU, memory, DB connections, busy threads | | |

Then answer:
1. A customer says "my checkout failed at 14:47". Which signal do you open first, and which second?
2. Which label would you **never** put on a metric, and why?
3. 8 of 64 checkouts returned 502. Are they all errors? What should the shop return for a declined card?

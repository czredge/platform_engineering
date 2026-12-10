# SLO: checkout availability

| | |
|---|---|
| **Service** | shop, `POST /checkout` |
| **SLI** | successful checkouts ÷ all checkouts. A success is any answer that isn't a 5xx (a declined card, 402, is a success: the shop did its job). |
| **Measured at** | the shop's own metrics (`http_requests_total`), per 5 minutes, 30 minutes, 1 hour, 6 hours |
| **Objective** | **99.5%** over a rolling 30 days |
| **Error budget** | 0.5% of checkouts. At 5 checkouts/s for 30 days, about 64,800 failed checkouts, or 3.6 hours of total outage. |
| **Owner** | shop team |

## Burn-rate alerts
| Alert | Condition | Means | Action |
|---|---|---|---|
| Fast burn | error ratio > 14.4 × 0.5% over **1h and 5m** | 2% of the month's budget gone in an hour | page |
| Slow burn | error ratio > 6 × 0.5% over **6h and 30m** | 5% of the budget gone in 6 hours | ticket |

The short window makes the alert stop soon after the problem stops; the long window stops a short spike from paging.

## When the budget is spent
- Pause risky releases for the shop; ship only fixes and reliability work until the 30-day ratio is back under 0.5%.
- Review the incidents that spent it.

## A second SLI to add (latency)
`sum(rate(http_request_duration_seconds_bucket{route="/checkout",le="0.25"}[5m])) / sum(rate(http_request_duration_seconds_count{route="/checkout"}[5m]))`
— the share of checkouts faster than 250 ms. Objective idea: 99% over 30 days.

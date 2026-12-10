# Runbook: CheckoutErrorsHigh

**What it means:** more than 2% of checkouts returned a server error (5xx) for 5 minutes. Customers can't pay.
Declined cards (402) don't count.

**Dashboard:** https://dashboards.lab.example/projects/shop/dashboards/shop-health

## 1. Confirm (2 minutes)
- Dashboard top row: is the error share still above 2%? Is it every route, or only `/checkout`?
- Logs: `{service_name="shop"} | json | level="error"` — what does `msg` say?

## 2. Find where (5 minutes)
- `payment_status` in the logs: 5xx or connection errors point at **payments**.
- Open one failed checkout's trace (`trace_id` in the log line): which span is marked ERROR?
- `kubectl -n shop get pods`: anything not Running, or restarting?

## 3. Fix or mitigate
- Payments down: `kubectl -n shop rollout status deploy/payments`; roll back the last change (`git revert` in the deployment repo).
- Database: `kubectl -n shop exec postgres-0 -- pg_isready`.
- Still failing after 15 minutes: escalate to the shop team lead.

## 4. After
- Note the start, the cause and the fix in the incident channel. Open a postmortem if customers were affected for more than 15 minutes.

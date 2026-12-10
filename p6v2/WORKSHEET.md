# Worksheet: three queries

1. Install Prometheus with Helm. Paste `kubectl -n monitoring get pods`.
2. List the scrape targets. Is every shop and payments pod `up`?
3. Send traffic with `load.js` for at least 5 minutes. Why does a `[5m]` rate look wrong in the first few minutes?
4. Write and run: request rate per route, error rate, p95 latency per route. Paste the results.
5. Compare p95 with the average. Which would you put on a dashboard, and why?
6. Run the raw counter `http_requests_total{route="/checkout"}`. Which labels did Prometheus add? How does that change your series count?

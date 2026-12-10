# Root cause: slow checkouts after the duplicate-order check (example write-up)

**Impact:** checkout p95 rose from about 97 ms to about 480 ms for roughly 25 minutes. No failed checkouts.

## Timeline (lab clock, UTC−5)
- 10:57 the shop version with a "duplicate-order check" was deployed; the orders table already held about 2 million historical rows.
- 11:08 page: **CheckoutSlow** — "Checkout p95 is 460ms (normal: under 250 ms)". Errors 0%, traffic normal.
- 11:08 dashboard: p95 up on `/checkout` only; `postgres-0` CPU up from about 0.02 to about 0.6 cores.
- 11:08 a slow trace (284.8 ms): the third `SELECT` took 202.8 ms; its statement was
  `SELECT count(*) FROM orders WHERE total = %s AND created > now() - interval '30 days'`.
- 11:09 `EXPLAIN ANALYZE`: Parallel Seq Scan, 660,994 rows removed by filter per worker, 113 ms. Added index `orders (total, created)`: 9 ms with a literal.
- 11:18 page resolved, but p95 stayed at about 245 ms. Traces still showed the same `SELECT` at 157–213 ms.
- 11:20 `EXPLAIN ANALYZE` with a float parameter: the index was only used for `created`; `total` was cast to double precision on every row (495,230 rows removed), 87–136 ms. The app sends a Python float; the column is numeric.
- 11:24 fix deployed: `total = %s::numeric`. By 11:31 p95 was 97 ms and database CPU 0.04 cores.

## Cause
A new query on a 2-million-row table, first without an index, then unable to use the index because the parameter type didn't match the column type.

## What helped
The trace pointed at one span and gave the exact SQL. Without it, payments (the usual slowest step) would have been the first suspect.

## Actions
- Schema changes and the queries that need them ship together, through a migration in Git (owner: shop team).
- Code review checks new queries with `EXPLAIN ANALYZE` on production-sized data (owner: shop team).
- Add a dashboard panel for database CPU and slow queries (owner: platform team).

# D-V1 · How Data Systems Fit Together

Module 2 · Data Engineering Essentials · Lesson 83 of 99

*Every app writes data, and someone always wants a report from it. See why running reports on the app's own database hurts, what a pipeline is made of, and where batch and streaming fit, using a real shop database with two million orders.*

**Video:** this lesson's video is linked from chapter D-V1 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Draw the data flow for the lab app, from the orders table to a daily sales report.

## Before you start

The shop and its Postgres database from Stage 4. Time: about 45 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`data-flow-template.md`](data-flow-template.md)

## Steps

1. List the app's tables, with row counts, and orders by status: `kubectl -n shop exec postgres-0 -- psql -U postgres -c '\dt+'`
2. Time a daily-revenue query on the app database, with `EXPLAIN ANALYZE`, and compare it with a normal request.
3. Draw the four parts, from the orders table to a daily sales report.
4. Write down who owns each step, and how often it runs.

## You're done when

- [ ] You've timed a report query, and compared it with a normal request.
- [ ] Your diagram shows source, landing, transform, and serve.
- [ ] Each step has an owner and a schedule.

## About this kit

Uses the lab shop: its PostgreSQL database holds `products`, `orders` and `order_items`. Any app with a database works the same way.

```bash
kubectl -n shop exec postgres-0 -- psql -U postgres -c "SELECT count(*) FROM orders"
kubectl -n shop exec postgres-0 -- psql -U postgres -c "EXPLAIN (ANALYZE) SELECT created::date, sum(total) FROM orders WHERE status = 'paid' GROUP BY 1"
```

| File | What it is |
|---|---|
| `WORKSHEET.md` | the task: draw the data flow from the app's tables to a daily sales report |
| `data-flow-template.md` | a starting point for the drawing (source, landing, transform, serve) |

These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

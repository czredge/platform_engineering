# D-V2 · SQL for Engineers

Module 2 · Data Engineering Essentials · Lesson 84 of 99

*Joins, aggregates, and window functions on a real two-million-row orders table, including the join that quietly doubles your revenue, the inner join that drops most of your orders, and an index that takes a query from 227 milliseconds to under one.*

**Video:** this lesson's video is linked from chapter D-V2 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Answer three business questions with SQL, check each answer, then make the slow one fast with one index.

## Before you start

The shop's database from D-V1. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`queries.sql`](queries.sql)

## Steps

1. Revenue per product: write it, then check it against the order-level total.
2. Count what every join drops, with a left join, or repeats, with a count per order.
3. Daily revenue with the change and a running total, and find the day that looks wrong.
4. Take the slowest query, and read its plan with `EXPLAIN ANALYZE`.
5. Make it fast with one index, built concurrently, and write down what it costs in size and writes.

## You're done when

- [ ] Each answer is checked against a second query.
- [ ] You've counted what each join drops or repeats.
- [ ] Your slow query uses an index, and you've written down its cost.

## If it doesn't work

- **Your totals are bigger than expected.** You're summing an order-level column after joining to lines. Sum it before the join, or at its own level.
- **The index isn't used.** Check that its first column matches the query's filter, and run `ANALYZE` on the table.

## About this kit

Uses the lab shop's PostgreSQL database (`products`, `orders`, `order_items`). Run the queries in `queries.sql` one at a time:

```bash
kubectl -n shop exec -it postgres-0 -- psql -U postgres
```

| File | What it is |
|---|---|
| `queries.sql` | the joins, aggregates, window functions and EXPLAIN runs from the video, in order |
| `WORKSHEET.md` | the task: answer three questions with SQL, then make the slow one fast |

Creating an index on a busy table: use `CREATE INDEX CONCURRENTLY`, which doesn't block writes while it builds. Drop practice indexes when you're done: `DROP INDEX CONCURRENTLY orders_status_created;`

These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

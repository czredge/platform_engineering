# D-V5 · Data Quality and Contracts

Module 2 · Data Engineering Essentials · Lesson 87 of 99

*Write down what the orders data must look like, check every day against it, and send bad rows to quarantine instead of the report. On its first run, the contract catches the landing script itself, which had guessed two column types wrong.*

**Video:** this lesson's video is linked from chapter D-V5 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Write a contract for the orders data, and enforce it on every landed day.

## Before you start

The landed lake from D-V4. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`checks.py`](checks.py)
- [`lakeconf.py`](lakeconf.py)
- [`orders.contract.yaml`](orders.contract.yaml)

You create these as you work through the steps: `land.py`.

## Steps

1. Agree the schema and rules with the source owner, and write them in `orders.contract.yaml`.
2. Check every landed day: `python checks.py <day>`, for each landed day
3. If the schema check fails on your own landing, cast to the contract's types in `land.py` (in the `dv4` folder), and land again.
4. Add bad rows to the source on purpose, land today again, and find them in quarantine with their reasons.
5. Write down the known gaps, with dates, and who to tell when a check fails.
6. Delete the test rows from the source.

## You're done when

- [ ] Your contract has a schema, row rules, dataset rules, and owners.
- [ ] Every landed day passes, and your bad rows are in quarantine with reasons.
- [ ] Known gaps and who to tell are written in the contract.

## If it doesn't work

- **The check reports an unexpected `date` column.** DuckDB reads the `date=` folder as a column. Read the file with `hive_partitioning = false`.

## About this kit

Checks one day of landed orders (from the storage lesson's `land.py`) against a written contract. Good rows go to `s3://lake/clean/orders/`, bad rows to `s3://lake/quarantine/orders/` with the reason.

```bash
. ./env.sh                                   # same settings as the D-V4 lab
./venv/bin/python checks.py 2026-11-26        # PASS or FAIL, exit code 0 or 1

# add some bad rows to the source, land the day again, check again
kubectl -n shop exec postgres-0 -- psql -U postgres -c "INSERT INTO orders (id, total, status) VALUES ('test-neg', -12, 'paid'), ('test-refund', 20, 'refunded')"
./venv/bin/python ../dv4/land.py $(date -u +%F) && ./venv/bin/python checks.py $(date -u +%F)

# clean up
kubectl -n shop exec postgres-0 -- psql -U postgres -c "DELETE FROM orders WHERE id LIKE 'test-%'"
```

| File | What it is |
|---|---|
| `orders.contract.yaml` | the contract: owners, schema, row rules, dataset rules, known gaps |
| `checks.py` | runs the contract against one day; splits clean and quarantined rows; exits 1 on a schema or dataset failure |
| `lakeconf.py` | DuckDB with S3 access, in UTC (same as the D-V4 lab) |
| `WORKSHEET.md` | the task |

`checks.py` doesn't delete an old quarantine file when a later run finds no bad rows; clear the folder yourself, or add that as an exercise.

These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

# D-V3 · Building a Data Pipeline: Extract, Load, Transform

Module 2 · Data Engineering Essentials · Lesson 85 of 99

*A pipeline that doubles the revenue when it runs twice, and one that said "done" while saving nothing. Fix both: extract only what's new, upsert instead of insert, rebuild only the touched days, all in one transaction, then prove the numbers match the source.*

**Video:** this lesson's video is linked from chapter D-V3 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Build an orders pipeline that is incremental, safe to rerun, and all-or-nothing, then prove it matches the source.

## Before you start

The shop's database, and the queries from D-V2. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`env.example.sh`](env.example.sh)
- [`naive.py`](naive.py)
- [`pipeline.py`](pipeline.py)

You create these as you work through the steps: `env.sh`.

Copy `env.example.sh` to `env.sh`, fill in your values, and source it.

## Steps

1. Run the first try twice, and explain the numbers: `python naive.py; python naive.py`
2. Run the real pipeline twice, and compare what each run did: `python pipeline.py; python pipeline.py`
3. Crash it halfway, as the README shows, and check that the watermark hasn't moved and nothing is half done.
4. Rerun it, and check that it finishes normally.
5. Prove the report matches the source: compare today's row with the app database up to the watermark, and check there's one row per day.

## You're done when

- [ ] A second run adds nothing it shouldn't.
- [ ] A crash halfway leaves nothing half done, and a rerun finishes.
- [ ] The report matches the source exactly, with one row per day.

## If it doesn't work

- **It prints "done" but the tables are empty.** The driver opened a transaction that was never committed. Turn on autocommit, so your transaction block is the only transaction.
- **Rows go missing between runs.** Your overlap is too short. Size it from your longest transaction.

## About this kit

Moves the shop's orders into an `analytics` database and builds a `daily_sales` table from them.

```bash
kubectl -n shop exec postgres-0 -- psql -U postgres -c 'CREATE DATABASE analytics'
python3 -m venv venv && ./venv/bin/pip install "psycopg[binary]"
cp env.example.sh env.sh   # fill in the password and the postgres service IP
. ./env.sh
./venv/bin/python naive.py      # run it twice, then look at daily_sales_naive
./venv/bin/python pipeline.py   # run it, run it again, then with FAIL_BEFORE_TRANSFORM=1
```

| File | What it is |
|---|---|
| `naive.py` | the first attempt: extract, sum in Python, insert. Not safe to rerun |
| `pipeline.py` | incremental and idempotent: watermark with overlap, upsert, rebuild the touched days, one transaction |
| `env.example.sh` | connection settings to copy and fill in |
| `WORKSHEET.md` | the task |

The password is in the `shop-db` secret: `kubectl -n shop get secret shop-db -o jsonpath='{.data.password}' | base64 -d`. Keep `env.sh` out of Git.

These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

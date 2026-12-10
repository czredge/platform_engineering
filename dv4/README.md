# D-V4 · Storage and File Formats

Module 2 · Data Engineering Essentials · Lesson 86 of 99

*The same day of orders as CSV, JSON, and Parquet: 1.7 MB, 3.0 MB, and 168 KB. Land every day in object storage, one folder per date, then query two months of orders in a fifth of a second with DuckDB, after a time-zone mistake splits one day in two.*

**Video:** this lesson's video is linked from chapter D-V4 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Land every day of orders in object storage as Parquet, partitioned by date in UTC, then query the lake.

## Before you start

Skim P3-V6 (object storage). The shop's database. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`duck.py`](duck.py)
- [`env.example.sh`](env.example.sh)
- [`lakeconf.py`](lakeconf.py)
- [`land.py`](land.py)

## Steps

1. Export one day in three formats, and compare their sizes.
2. Check the column types each format gives you, with DuckDB's `DESCRIBE`.
3. Check the time zone: group the day by date, set `TimeZone = 'UTC'`, and group again.
4. Land every day as Parquet, one folder per date, in UTC: `python land.py <first-day> <last-day>`
5. Land today again, and check there's still one file.
6. Query the lake over all days, then filtered on one date, and compare the times.

## You're done when

- [ ] You've compared the three formats by size and types.
- [ ] Every day is landed as one Parquet file in a UTC date folder.
- [ ] A query filtered on the date reads only that day's folder.

## If it doesn't work

- **One day splits into two.** The session isn't in UTC. Set the time zone before grouping by date.

## About this kit

Lands the shop's orders in object storage as Parquet, one folder per day, and queries them with DuckDB.

```bash
python3 -m venv venv && ./venv/bin/pip install duckdb pyarrow "psycopg[binary]"
cp env.example.sh env.sh && . ./env.sh       # fill in your values
alias duck='./venv/bin/python duck.py'

# one day, three formats
kubectl -n shop exec postgres-0 -- psql -U postgres -c "\copy (SELECT id, total, status, created FROM orders WHERE created >= '2026-11-26' AND created < '2026-11-27') TO STDOUT WITH (FORMAT csv, HEADER)" > orders-day.csv
duck "COPY (FROM 'orders-day.csv') TO 'orders-day.json' (FORMAT json)"
duck "COPY (FROM 'orders-day.csv') TO 'orders-day.parquet' (FORMAT parquet)"
ls -lh orders-day.*

# land every day, then query the lake
./venv/bin/python land.py <first-day> <last-day>
duck "SELECT date, count(*), sum(total) FROM read_parquet('s3://lake/raw/orders/*/*.parquet', hive_partitioning = true) GROUP BY date ORDER BY date DESC LIMIT 3"
```

| File | What it is |
|---|---|
| `lakeconf.py` | opens DuckDB with S3 access, in UTC |
| `duck.py` | runs one SQL statement and prints the result (`--time` adds the time) |
| `land.py` | lands one day, or a range of days, as `s3://lake/raw/orders/date=YYYY-MM-DD/orders.parquet`; rerunning a day replaces its file |
| `WORKSHEET.md` | the task |

If DuckDB can't download its S3 extension in your lab, install the `duckdb-extension-httpfs` package from PyPI with a matching DuckDB version; `lakeconf.py` loads it from there.

These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

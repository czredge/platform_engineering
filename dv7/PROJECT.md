# Project brief: daily sales, every morning

**The request:** revenue per day, with the change from the day before, ready every morning, and correct.

## Build

1. Land every day of orders in object storage as Parquet, one folder per date, in UTC.
2. Check every day against the contract; bad rows to quarantine.
3. Load `daily_sales` incrementally and idempotently.
4. Serve the report from the clean data: last 14 days, change from the day before, today marked incomplete.
5. Run it as a CronJob every 15 minutes; keep a history of every run.
6. Alert when the data is older than two runs, or when runs keep failing. Link a runbook.

## Prove

- `verify-data-module.sh` passes, every line.
- Yesterday's numbers in the report match the app database exactly.
- Rerun a past day: nothing changes.
- Break one thing on purpose (a bad row, a stopped schedule, unreachable storage) and show where you found out.

## Hand in

- The data flow drawing, with an owner for each step.
- The contract, with its known gaps.
- The verify output, and one paragraph: what would fail first if the orders grew ten times?

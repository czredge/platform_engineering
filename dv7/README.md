# D-V7 · Module Project: Source to Report

Module 2 · Data Engineering Essentials · Lesson 89 of 99

*Put the whole module together: land, check, transform, and serve the shop's orders on a schedule, then prove it with a verify script. Its first run fails three checks, and the report's first draft shows a "drop" that isn't real.*

**Video:** this lesson's video is linked from chapter D-V7 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Build the full pipeline from the app database to a served daily report, and prove it with the verify script.

## Before you start

Everything from D-V1 to D-V6 in place. The scoring rubric is in P1-V12. Time: about 6 to 10 hours.

## Files

This folder holds:

- [`PROJECT.md`](PROJECT.md)
- [`backfill-all.yaml`](backfill-all.yaml)
- [`report.py`](report.py)
- [`verify-data-module.sh`](verify-data-module.sh)

## Steps

1. Run the verify script, and list what's missing: `./verify-data-module.sh`
2. Add the serve step, with a `complete` column for each day, and move the CronJob to the new image, pinned by digest.
3. Backfill every past day, and run today.
4. Run the verify script until every check passes.
5. Rerun one past day through the whole pipeline, and show its rows and total don't change.
6. Break one thing on purpose, and show where you found out.
7. Hand in the flow drawing, the contract, the verify output, and one paragraph: what fails first at ten times the data?

## You're done when

- [ ] Every verify check passes.
- [ ] Rerunning a past day changes nothing.
- [ ] Your report marks incomplete days, and you've handed in all four pieces.

## About this kit

Put the whole module together: the shop's orders, from the app database to a daily sales report that's on time, checked, and correct.

```
app database ──► land (raw, Parquet, date=) ──► check (contract) ──► clean / quarantine
                                                         │
                                  analytics.daily_sales ◄┴► report.py ──► s3://lake/reports/daily_sales.csv
       every 15 minutes as a CronJob · run history in pipeline_runs · alerts on data age and failures
```

| File | What it is |
|---|---|
| `PROJECT.md` | the brief and what to hand in |
| `report.py` | the serve step: daily revenue, change from the day before, today marked incomplete |
| `verify-data-module.sh` | checks the whole thing: schedule, last run, lake, contract, numbers, report, alerts |

Everything else comes from the earlier lessons' lab kits: `land.py`, `lakeconf.py`, `checks.py`, `orders.contract.yaml`, `pipeline.py`, `run.py`, `exporter.py`, the Kubernetes files and the alert rules.

```bash
./verify-data-module.sh        # run it first: it tells you what's missing
```

These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.

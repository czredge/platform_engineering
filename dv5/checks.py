"""Check one day of landed orders against the contract.

Good rows go to s3://lake/clean/orders/date=DAY/, bad rows to s3://lake/quarantine/orders/date=DAY/ with a reason.
Exits 1 if the schema or a dataset rule fails.
"""
import sys, datetime, yaml
from lakeconf import connect

day = sys.argv[1]
c = yaml.safe_load(open("orders.contract.yaml"))
con = connect()
con.execute(f"CREATE VIEW raw AS FROM read_parquet('s3://lake/raw/orders/date={day}/orders.parquet', hive_partitioning = false)")
failed = []

# 1. schema
have = dict(con.execute("SELECT column_name, column_type FROM (DESCRIBE raw)").fetchall())
for col, typ in c["schema"].items():
    if col not in have:
        failed.append(f"schema: column {col} is missing")
    elif have[col] != typ:
        failed.append(f"schema: {col} is {have[col]}, contract says {typ}")
for col in have.keys() - c["schema"].keys():
    print(f"note: new column {col} ({have[col]}) is not in the contract; ignored")

# 2. row rules: split into clean and quarantine
reasons = " || ".join(f"CASE WHEN ({r['check']}) IS NOT TRUE THEN '{r['name']}; ' ELSE '' END" for r in c["rows"])
con.execute(f"CREATE TABLE checked AS SELECT *, {reasons} AS reason FROM raw")
total, bad = con.execute("SELECT count(*), count(*) FILTER (WHERE reason <> '') FROM checked").fetchone()
for reason, n in con.execute("SELECT reason, count(*) FROM checked WHERE reason <> '' GROUP BY 1 ORDER BY 2 DESC").fetchall():
    print(f"quarantine: {n} row(s): {reason.rstrip('; ')}")

# 3. dataset rules
if c["dataset_rules"].get("unique_id"):
    dup = con.execute("SELECT count(*) - count(DISTINCT id) FROM raw").fetchone()[0]
    if dup: failed.append(f"unique_id: {dup} duplicate id(s)")
fm = c["dataset_rules"].get("freshness_minutes")
if fm and day == datetime.datetime.now(datetime.timezone.utc).date().isoformat():
    age = con.execute("SELECT date_diff('minute', max(created), now()) FROM raw").fetchone()[0]
    if age is None or age > fm: failed.append(f"freshness: newest order is {age} minutes old (limit {fm})")
if total == 0: failed.append("volume: no rows")

if failed:
    for f in failed: print("FAIL", f)
    sys.exit(1)
con.execute(f"COPY (SELECT * EXCLUDE reason FROM checked WHERE reason = '') TO 's3://lake/clean/orders/date={day}/orders.parquet' (FORMAT parquet)")
if bad:
    con.execute(f"COPY (SELECT * FROM checked WHERE reason <> '') TO 's3://lake/quarantine/orders/date={day}/orders.parquet' (FORMAT parquet)")
print(f"PASS {day}: {total - bad} clean, {bad} quarantined")

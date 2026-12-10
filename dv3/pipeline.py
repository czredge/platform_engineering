"""Orders pipeline: incremental, idempotent extract-load-transform.

Extract: orders created after the last watermark (minus an overlap, for late rows).
Load:    upsert them into raw_orders, unchanged.
Transform: rebuild daily_sales for the days that were touched.
Everything after the extract runs in one transaction: it all lands, or none of it does.
"""
import os, sys, time, datetime, psycopg

OVERLAP = datetime.timedelta(minutes=int(os.environ.get("OVERLAP_MINUTES", "10")))
SCHEMA = """
CREATE TABLE IF NOT EXISTS raw_orders  (id text PRIMARY KEY, total numeric, status text, created timestamptz, loaded_at timestamptz DEFAULT now());
CREATE TABLE IF NOT EXISTS daily_sales (day date PRIMARY KEY, orders int, revenue numeric, built_at timestamptz DEFAULT now());
CREATE TABLE IF NOT EXISTS etl_state   (name text PRIMARY KEY, watermark timestamptz);
"""

def main():
    t0 = time.time()
    src = psycopg.connect(os.environ["SOURCE_DSN"])
    # autocommit: each statement commits on its own, so the block below is one real transaction
    # (without it, everything ran inside an implicit transaction that was never committed)
    dst = psycopg.connect(os.environ["TARGET_DSN"], autocommit=True)
    dst.execute(SCHEMA)

    row = dst.execute("SELECT watermark FROM etl_state WHERE name = 'orders'").fetchone()
    since = (row[0] - OVERLAP) if row else datetime.datetime(1970, 1, 1, tzinfo=datetime.timezone.utc)
    print(f"watermark: {row[0] if row else 'none (first run)'}  extracting from {since}")

    with dst.transaction():
        dst.execute("CREATE TEMP TABLE stage (id text, total numeric, status text, created timestamptz) ON COMMIT DROP")
        n = 0
        with src.cursor().copy("COPY (SELECT id, total, status, created FROM orders WHERE created > %s) TO STDOUT", (since,)) as out, \
             dst.cursor().copy("COPY stage FROM STDIN") as into:
            for chunk in out:
                into.write(chunk); n += bytes(chunk).count(b"\n")
        print(f"extracted {n} rows")

        res = dst.execute("""INSERT INTO raw_orders (id, total, status, created) SELECT id, total, status, created FROM stage
                             ON CONFLICT (id) DO UPDATE SET total = EXCLUDED.total, status = EXCLUDED.status, loaded_at = now()
                             WHERE (raw_orders.total, raw_orders.status) IS DISTINCT FROM (EXCLUDED.total, EXCLUDED.status)
                             RETURNING (xmax = 0) AS inserted""").fetchall()
        ins = sum(1 for r in res if r[0]); upd = len(res) - ins
        print(f"loaded: {ins} new, {upd} changed, {n - len(res)} already up to date")

        if os.environ.get("FAIL_BEFORE_TRANSFORM"):
            raise RuntimeError("simulated failure before transform")

        days = dst.execute("SELECT count(DISTINCT created::date) FROM stage").fetchone()[0]
        dst.execute("DELETE FROM daily_sales WHERE day IN (SELECT DISTINCT created::date FROM stage)")
        dst.execute("""INSERT INTO daily_sales (day, orders, revenue)
                       SELECT created::date, count(*), sum(total) FROM raw_orders
                       WHERE status = 'paid' AND created::date IN (SELECT DISTINCT created::date FROM stage) GROUP BY 1""")
        new_wm = dst.execute("SELECT max(created) FROM raw_orders").fetchone()[0]
        dst.execute("""INSERT INTO etl_state VALUES ('orders', %s)
                       ON CONFLICT (name) DO UPDATE SET watermark = EXCLUDED.watermark""", (new_wm,))
        print(f"rebuilt daily_sales for {days} day(s); watermark now {new_wm}")
    print(f"done in {time.time() - t0:.1f}s")

if __name__ == "__main__":
    main()

"""Land one day of orders from the app database into the lake, as Parquet.

Writes s3://lake/raw/orders/date=YYYY-MM-DD/orders.parquet, replacing that day's file,
so landing the same day twice gives the same result.
"""
import os, sys, datetime, io, psycopg, pyarrow.csv as pcsv
from lakeconf import connect

def land(day, src, con):
    buf = io.BytesIO()
    with src.cursor().copy("COPY (SELECT id, total, status, created FROM orders WHERE created >= %s AND created < %s) TO STDOUT WITH (FORMAT csv, HEADER)",
                           (day, day + datetime.timedelta(days=1))) as cp:
        for chunk in cp:
            buf.write(chunk)
    buf.seek(0)
    table = pcsv.read_csv(buf)               # an Arrow table, with types read from the CSV
    con.register("day_orders", table)
    con.execute(f"COPY day_orders TO 's3://lake/raw/orders/date={day}/orders.parquet' (FORMAT parquet)")
    print(f"{day}: {table.num_rows} rows -> s3://lake/raw/orders/date={day}/orders.parquet")

if __name__ == "__main__":
    first = datetime.date.fromisoformat(sys.argv[1])
    last = datetime.date.fromisoformat(sys.argv[2]) if len(sys.argv) > 2 else first
    src, con = psycopg.connect(os.environ["SOURCE_DSN"]), connect()
    d = first
    while d <= last:
        land(d, src, con); d += datetime.timedelta(days=1)

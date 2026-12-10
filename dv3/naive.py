"""First attempt: extract today's paid orders, sum them in Python, insert the result."""
import os, datetime, psycopg

src = psycopg.connect(os.environ["SOURCE_DSN"])
dst = psycopg.connect(os.environ["TARGET_DSN"])
day = datetime.date.fromisoformat(os.environ.get("DAY", datetime.date.today().isoformat()))

rows = src.execute("SELECT total FROM orders WHERE status = 'paid' AND created >= %s AND created < %s",
                   (day, day + datetime.timedelta(days=1))).fetchall()
revenue = sum(r[0] for r in rows)

dst.execute("CREATE TABLE IF NOT EXISTS daily_sales_naive (day date, orders int, revenue numeric)")
dst.execute("INSERT INTO daily_sales_naive VALUES (%s, %s, %s)", (day, len(rows), revenue))
dst.commit()
print(f"{day}: {len(rows)} orders, revenue {revenue}")

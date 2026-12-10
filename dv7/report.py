"""Serve: build the daily sales report from the clean data in the lake.

Writes s3://lake/reports/daily_sales.csv (last 14 days) and prints it.
Today is still filling up, so it's marked complete = false.
"""
from lakeconf import connect

con = connect()
SQL = """
WITH days AS (
  SELECT date AS day, count(*) AS orders, sum(total) AS revenue
  FROM read_parquet('s3://lake/clean/orders/*/*.parquet', hive_partitioning = true)
  WHERE status = 'paid'
  GROUP BY date
)
SELECT day, day < current_date AS complete, orders, revenue,
       revenue - lag(revenue) OVER (ORDER BY day) AS change,
       round(100.0 * (revenue - lag(revenue) OVER (ORDER BY day)) / lag(revenue) OVER (ORDER BY day), 1) AS change_pct
FROM days ORDER BY day DESC LIMIT 14
"""
con.execute(f"COPY ({SQL}) TO 's3://lake/reports/daily_sales.csv' (HEADER)")
con.sql(SQL).limit(5).show()
print("report: s3://lake/reports/daily_sales.csv")

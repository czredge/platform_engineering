# Worksheet: a pipeline you can rerun

1. Run `naive.py` twice. What does `SELECT day, sum(revenue), count(*) FROM daily_sales_naive GROUP BY day` show? Why?
2. Run `pipeline.py` once. How many rows did the first run extract, and how long did it take?
3. Run it again. How many rows did it extract, how many were new, and why were some "already up to date"?
4. Run it with `FAIL_BEFORE_TRANSFORM=1`. What happened to `raw_orders`, `daily_sales` and the watermark? Run it again without the variable.
5. Prove it: compare today's `daily_sales` row with the same numbers from the source, up to the watermark.
6. Write down why the pipeline extracts with a 10-minute overlap, and what would break if the overlap were zero.

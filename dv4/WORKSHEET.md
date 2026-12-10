# Worksheet: land it, then query it

1. Export one day of orders as CSV, then convert it to JSON and Parquet. Write down the three sizes.
2. Run `DESCRIBE` on the CSV and on the Parquet file. Which one stores its column types, and which one has them guessed every time it's read?
3. Group that day's Parquet file by `created::date` with your session in local time, then in UTC. What changed, and which should a partition use?
4. Land every day with `land.py`. How many files, and how big is the whole lake?
5. Query daily revenue from the lake, then for one `date` only. Compare the times. Why is the second one faster?
6. Land today again. How many files are in today's folder? Why does that matter when a pipeline retries?

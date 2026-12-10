# Worksheet: draw the data flow

1. List the app's tables and their row counts. Which ones change on every request?
2. Run the daily-revenue query on the app database with `EXPLAIN (ANALYZE)`. How many rows did it read, and how long did it take? Compare with one checkout.
3. Draw the flow from the app's tables to a daily sales report: source, landing, transform, serve. Use `data-flow-template.md`.
4. For each step, write who owns it and how often it runs.
5. Look at the dates and statuses in `orders`. What looks different about the older rows? Who would you ask about it?

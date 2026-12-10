# Data flow: <app> → <report>

| Step | Where | What happens | Who owns it | How often |
|---|---|---|---|---|
| Source | app database (`orders`, `order_items`) | the app writes one row per checkout | app team | every request |
| Landing | object storage (`s3://lake/raw/orders/date=…/`) | a copy of new rows, unchanged, in files | data/platform team | hourly or daily |
| Transform | SQL or Python | clean, join, aggregate (daily revenue by product) | data/platform team | after each landing |
| Serve | report table, dashboard, API, AI assistant | people and tools read the result | consumers | on demand |

Questions to answer next to the drawing:
1. Which step would you rerun if yesterday's numbers were wrong?
2. What breaks downstream if the app renames a column?
3. Who should be told when the report is late?

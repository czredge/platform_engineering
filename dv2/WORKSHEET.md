# Worksheet: answer it with SQL

1. Revenue per product for paid orders. Check your total against `sum(total)` on `orders` for the same orders. Do they match? If not, why?
2. Write a query that joins orders to their lines and sums `orders.total`. Compare it with the sum at the order level. Explain the difference in one sentence.
3. For each of the last seven days: revenue, the change from the day before, and a running total. Which day looks wrong, and why?
4. Find the 20 latest failed payments. Run it with `EXPLAIN ANALYZE` and write down the plan's scan type and the execution time.
5. Add one index that makes question 4 fast. Write down the new plan, the new time, and the index size. What does every insert into `orders` now cost?

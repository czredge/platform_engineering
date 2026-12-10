# Worksheet: write the contract, then enforce it

1. Read `orders.contract.yaml`. For each rule, write what would go wrong in the daily sales report without it.
2. Run `checks.py` on a day landed before you fixed the column types (or land one with the original `land.py`). What failed, and why is a schema failure better than a quiet wrong number?
3. Insert three bad rows in the source, land today again, and run the checks. Where did the bad rows go, and with what reason?
4. Find when `order_items` started being written. Add that to the contract's `known_gaps`, and write a rule that checks it only for orders after that time.
5. Who do you tell when a check fails? Write the message you'd send to the source owner for the bad rows in step 3.

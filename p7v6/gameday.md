# Game day: shop

**Roles:** game master (runs the faults) · observer (watches the dashboard, keeps time) · on-call (responds as if it were real)
**Abort:** checkout errors above 5% for 2 minutes, or any sign of lost data: stop, undo the fault, and write down why.
**Blast radius:** the lab cluster only, under steady background load. One fault at a time, each undone before the next.

| # | fault | hypothesis | how we measure |
|---|---|---|---|
| 1 | delete one shop pod | customers see no errors: there's a second replica | probe.sh on /products and /checkout |
| 2 | delete the database pod | errors for under 30 s, then it recovers by itself | probe.sh on /products |
| 3 | payments answers 4 s slower | checkout slows down; browsing is unaffected | probe.sh on both at once |
| 4 | lose the node | (not run: the lab has one node) | |

## Results
| # | result | hypothesis | follow-up |
|---|---|---|---|
| 1 | 0 of 244 requests failed | held | none |
| 2 | 2 failed, and a request hung until the probe gave up at 10 s (no database connect timeout); after adding connect_timeout=2: 1 failed, slowest 2.1 s | held, but found a hang | connect_timeout added to DATABASE_URL (done) |
| 3 | checkouts up to 4.1 s; browsing fine (slowest 500 ms) at today's load | held | repeat at peak load: slow payments could use up the shop's 8 threads per pod |
| 4 | not run: every pod is on the one node | a node loss is a full outage | add a second node before promising more than one node can give |

# Worksheet: observing AI services

**Task:** find the model server's capacity from its own signals, and alert before users wait.

1. Under capacity: note answers per second, p95 time to answer, busy slots. Estimate the capacity.
2. Over capacity: which signal moved first? Which ones stayed flat, and why?
3. Check that the metrics themselves survived: were any scrapes missed?
4. From the logs, count tokens per team. Who would pay what?
5. Write the alert: what threshold, for how long, and who gets it?
6. What can't these metrics tell you about the answers themselves? How would you check that?
